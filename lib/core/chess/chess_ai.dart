/// A compact alpha-beta chess engine used for the AI opponent, hints and
/// game analysis. Pure Dart so it can run on a background isolate.
library;

import 'dart:math' as math;

import 'chess_engine.dart';

/// Search strength. Lower levels search shallower and add random noise.
class AiStrength {
  const AiStrength({
    required this.depth,
    required this.timeLimitMs,
    this.noiseCp = 0,
    this.randomMoveChance = 0,
  });

  final int depth;
  final int timeLimitMs;
  final int noiseCp;
  final double randomMoveChance;

  static const AiStrength beginner = AiStrength(
    depth: 1,
    timeLimitMs: 300,
    noiseCp: 250,
    randomMoveChance: 0.25,
  );
  static const AiStrength easy = AiStrength(
    depth: 2,
    timeLimitMs: 500,
    noiseCp: 120,
    randomMoveChance: 0.08,
  );
  static const AiStrength medium = AiStrength(
    depth: 3,
    timeLimitMs: 900,
    noiseCp: 40,
  );
  static const AiStrength hard = AiStrength(
    depth: 4,
    timeLimitMs: 1500,
    noiseCp: 12,
  );
  static const AiStrength expert = AiStrength(depth: 5, timeLimitMs: 2000);
  static const AiStrength grandmaster = AiStrength(depth: 7, timeLimitMs: 3000);

  /// Used for hints and analysis.
  static const AiStrength analysis = AiStrength(depth: 4, timeLimitMs: 1500);
}

/// Result of a search: best move and score in centipawns from the side
/// to move's point of view.
class SearchResult {
  const SearchResult(this.move, this.score, this.depth);

  final ChessMove? move;
  final int score;
  final int depth;

  bool get isMate => score.abs() > ChessAi.mateThreshold;
}

class _Timeout implements Exception {}

class ChessAi {
  ChessAi._(this._deadline);

  static const int mateScore = 100000;
  static const int mateThreshold = mateScore - 1000;

  /// Longest stretch the web search runs before letting the UI draw a frame.
  static const int webSliceMs = 60;

  final DateTime? _deadline;

  /// End of the current time slice (web only); the search of one root move
  /// stops here so the page never freezes for long.
  DateTime? _sliceEnd;
  int _nodes = 0;

  bool get _outOfTime {
    final DateTime now = DateTime.now();
    final DateTime? d = _deadline;
    final DateTime? s = _sliceEnd;
    return (d != null && now.isAfter(d)) || (s != null && now.isAfter(s));
  }

  /// Best move for the side to move, or null if there are no legal moves.
  static SearchResult search(
    ChessPosition position,
    AiStrength strength, {
    math.Random? random,
  }) {
    final _SearchState state = _SearchState();
    for (final _ in _searchSteps(position, strength, random, state)) {}
    return state.best!;
  }

  /// Same as [search], but returns to the event loop between root moves so a
  /// single-threaded platform (the web) keeps animating while the AI thinks.
  static Future<SearchResult> searchAsync(
    ChessPosition position,
    AiStrength strength, {
    math.Random? random,
  }) async {
    final _SearchState state = _SearchState();
    final Stopwatch sinceYield = Stopwatch()..start();
    for (final _ in _searchSteps(
      position,
      strength,
      random,
      state,
      sliceMs: webSliceMs,
    )) {
      if (sinceYield.elapsedMilliseconds >= 12) {
        await Future<void>.delayed(Duration.zero);
        sinceYield.reset();
      }
    }
    return state.best!;
  }

  static Iterable<void> _searchSteps(
    ChessPosition position,
    AiStrength strength,
    math.Random? random,
    _SearchState state, {
    int? sliceMs,
  }) sync* {
    final List<ChessMove> legal = position.legalMoves;
    if (legal.isEmpty) {
      state.best = SearchResult(null, position.isInCheck() ? -mateScore : 0, 0);
      return;
    }
    final math.Random rng = random ?? math.Random();
    if (legal.length == 1) {
      state.best = SearchResult(legal.first, evaluate(position), 0);
      return;
    }
    if (strength.randomMoveChance > 0 &&
        rng.nextDouble() < strength.randomMoveChance) {
      state.best = SearchResult(legal[rng.nextInt(legal.length)], 0, 0);
      return;
    }

    final ChessAi ai = ChessAi._(
      DateTime.now().add(Duration(milliseconds: strength.timeLimitMs)),
    );
    List<ChessMove> order = ai._ordered(position, legal, null);
    state.best = SearchResult(order.first, 0, 0);

    for (int depth = 1; depth <= strength.depth; depth++) {
      final List<(ChessMove, int)> scored = <(ChessMove, int)>[];
      final List<(ChessMove, int)> noisy = <(ChessMove, int)>[];
      final int noise = strength.noiseCp;
      int alpha = -mateScore - 1;
      bool timedOut = false;
      for (final ChessMove m in order) {
        final int alphaBefore = alpha;
        final int s;
        if (sliceMs != null) {
          ai._sliceEnd = DateTime.now().add(Duration(milliseconds: sliceMs));
        }
        try {
          s = -ai._negamax(
            position.makeMove(m),
            depth - 1,
            -mateScore - 1,
            -alpha + noise,
            1,
          );
        } on _Timeout {
          timedOut = true;
          break;
        }
        scored.add((m, s));
        if (s > alpha) alpha = s;
        // Scores at or below the window are only upper bounds: keep them
        // out of reach of the noise so they never beat a real best move.
        final bool exact = alphaBefore <= -mateScore || s > alphaBefore - noise;
        final int jitter = noise > 0 && s.abs() < mateThreshold
            ? rng.nextInt(noise * 2 + 1) - noise
            : 0;
        noisy.add((m, exact ? s + jitter : s - 2 * noise - 1));
        yield null;
      }
      if (timedOut) return;
      noisy.sort((a, b) => b.$2.compareTo(a.$2));
      final ChessMove chosen = noisy.first.$1;
      final int realScore = scored.firstWhere((e) => e.$1 == chosen).$2;
      state.best = SearchResult(chosen, realScore, depth);
      order = <ChessMove>[for (final e in noisy) e.$1];
      if (realScore.abs() > mateThreshold) return;
    }
  }

  /// Convenience for background isolates: takes and returns plain values.
  static String? bestMoveUci((String fen, int level) args) {
    final ChessPosition pos = ChessPosition.fromFen(args.$1);
    return search(pos, strengthFor(args.$2)).move?.uci;
  }

  /// Strength for an `AiDifficultyLevel` index (beginner .. grandmaster).
  static AiStrength strengthFor(int level) => const [
    AiStrength.beginner,
    AiStrength.easy,
    AiStrength.medium,
    AiStrength.hard,
    AiStrength.expert,
    AiStrength.grandmaster,
  ][level.clamp(0, 5)];

  /// [bestMoveUci] for the web, where `compute` runs on the UI thread.
  static Future<String?> bestMoveUciAsync(String fen, int level) async {
    final ChessPosition pos = ChessPosition.fromFen(fen);
    return (await searchAsync(pos, strengthFor(level))).move?.uci;
  }

  /// [analyse] for the web.
  static Future<(String?, int)> analyseAsync(String fen) async {
    final ChessPosition pos = ChessPosition.fromFen(fen);
    final SearchResult r = await searchAsync(pos, AiStrength.analysis);
    final int white = pos.sideToMove == PieceSide.white ? r.score : -r.score;
    return (r.move?.uci, white);
  }

  /// Background-isolate analysis: best move (UCI) and score in centipawns
  /// from white's point of view.
  static (String?, int) analyse(String fen) {
    final ChessPosition pos = ChessPosition.fromFen(fen);
    final SearchResult r = search(pos, AiStrength.analysis);
    final int white = pos.sideToMove == PieceSide.white ? r.score : -r.score;
    return (r.move?.uci, white);
  }

  /// Whether the side to move can force checkmate within [moves] moves.
  static bool canForceMate(ChessPosition pos, int moves) {
    if (moves <= 0) return false;
    final List<ChessMove> legal = List<ChessMove>.of(pos.legalMoves)
      ..sort((a, b) {
        int k(ChessMove m) => pos.makeMove(m).isInCheck() ? 0 : 1;
        return k(a).compareTo(k(b));
      });
    for (final ChessMove m in legal) {
      if (matesWithin(pos, m, moves)) return true;
    }
    return false;
  }

  /// Whether playing [move] leads to a forced mate within [moves] moves
  /// (counting [move] itself).
  static bool matesWithin(ChessPosition pos, ChessMove move, int moves) {
    final ChessPosition next = pos.makeMove(move);
    if (next.isCheckmate) return true;
    if (moves <= 1 || next.legalMoves.isEmpty) return false;
    for (final ChessMove reply in next.legalMoves) {
      if (!canForceMate(next.makeMove(reply), moves - 1)) return false;
    }
    return true;
  }

  int _negamax(ChessPosition pos, int depth, int alpha, int beta, int ply) {
    if ((++_nodes & 255) == 0 && _outOfTime) throw _Timeout();
    if (pos.halfmoveClock >= 100 || pos.isInsufficientMaterial) return 0;

    final List<ChessMove> legal = pos.legalMoves;
    if (legal.isEmpty) {
      return pos.isInCheck() ? -mateScore + ply : 0;
    }
    if (depth <= 0) return _quiesce(pos, alpha, beta, ply, 0);

    int best = -mateScore - 1;
    for (final ChessMove m in _ordered(pos, legal, null)) {
      final ChessPosition next = pos.makeMove(m);
      // Check extension keeps tactical lines honest at low depth.
      final int ext = next.isInCheck() && ply < 12 ? 1 : 0;
      final int s = -_negamax(next, depth - 1 + ext, -beta, -alpha, ply + 1);
      if (s > best) best = s;
      if (s > alpha) alpha = s;
      if (alpha >= beta) break;
    }
    return best;
  }

  int _quiesce(ChessPosition pos, int alpha, int beta, int ply, int qDepth) {
    if ((++_nodes & 255) == 0 && _outOfTime) throw _Timeout();
    final List<ChessMove> legal = pos.legalMoves;
    if (legal.isEmpty) {
      return pos.isInCheck() ? -mateScore + ply : 0;
    }
    final int standPat = evaluate(pos);
    if (standPat >= beta) return standPat;
    if (standPat > alpha) alpha = standPat;
    if (qDepth > 6) return standPat;

    final List<ChessMove> tactical = legal
        .where((m) => m.isCapture || m.promotion != null)
        .toList();
    for (final ChessMove m in _ordered(pos, tactical, null)) {
      final int s = -_quiesce(
        pos.makeMove(m),
        -beta,
        -alpha,
        ply + 1,
        qDepth + 1,
      );
      if (s >= beta) return s;
      if (s > alpha) alpha = s;
    }
    return alpha;
  }

  List<ChessMove> _ordered(
    ChessPosition pos,
    List<ChessMove> moves,
    ChessMove? first,
  ) {
    int key(ChessMove m) {
      int k = 0;
      if (m == first) k += 1000000;
      if (m.captured != null) {
        k +=
            10000 +
            pieceValue(m.captured!.type) * 10 -
            pieceValue(m.piece.type) ~/ 10;
      }
      if (m.promotion != null) k += 9000 + pieceValue(m.promotion!);
      if (m.isCastle) k += 50;
      return k;
    }

    return List<ChessMove>.of(moves)..sort((a, b) => key(b).compareTo(key(a)));
  }

  /// Static evaluation in centipawns from the side to move's view.
  static int evaluate(ChessPosition pos) {
    int score = 0;
    int nonPawnMaterial = 0;
    for (int i = 0; i < 64; i++) {
      final BoardPiece? p = pos[i];
      if (p == null ||
          p.type == ChessPieceType.king ||
          p.type == ChessPieceType.pawn) {
        continue;
      }
      nonPawnMaterial += pieceValue(p.type);
    }
    final bool endgame = nonPawnMaterial <= 2600;
    int whiteBishops = 0;
    int blackBishops = 0;

    for (int i = 0; i < 64; i++) {
      final BoardPiece? p = pos[i];
      if (p == null) continue;
      // Tables are written from white's view with index 0 = a8.
      final int idx = p.isWhite ? i : (7 - squareRow(i)) * 8 + squareCol(i);
      final int pst = switch (p.type) {
        ChessPieceType.pawn => _pawnTable[idx],
        ChessPieceType.knight => _knightTable[idx],
        ChessPieceType.bishop => _bishopTable[idx],
        ChessPieceType.rook => _rookTable[idx],
        ChessPieceType.queen => _queenTable[idx],
        ChessPieceType.king =>
          endgame ? _kingEndTable[idx] : _kingMidTable[idx],
      };
      final int v = pieceValue(p.type) + pst;
      score += p.isWhite ? v : -v;
      if (p.type == ChessPieceType.bishop) {
        p.isWhite ? whiteBishops++ : blackBishops++;
      }
    }
    if (whiteBishops >= 2) score += 30;
    if (blackBishops >= 2) score -= 30;
    return pos.sideToMove == PieceSide.white ? score : -score;
  }
}

// Piece-square tables (simplified evaluation function), white's view,
// index 0 = a8 ... 63 = h1.
const List<int> _pawnTable = [
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  50,
  50,
  50,
  50,
  50,
  50,
  50,
  50,
  10,
  10,
  20,
  30,
  30,
  20,
  10,
  10,
  5,
  5,
  10,
  25,
  25,
  10,
  5,
  5,
  0,
  0,
  0,
  20,
  20,
  0,
  0,
  0,
  5,
  -5,
  -10,
  0,
  0,
  -10,
  -5,
  5,
  5,
  10,
  10,
  -20,
  -20,
  10,
  10,
  5,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
];
const List<int> _knightTable = [
  -50,
  -40,
  -30,
  -30,
  -30,
  -30,
  -40,
  -50,
  -40,
  -20,
  0,
  0,
  0,
  0,
  -20,
  -40,
  -30,
  0,
  10,
  15,
  15,
  10,
  0,
  -30,
  -30,
  5,
  15,
  20,
  20,
  15,
  5,
  -30,
  -30,
  0,
  15,
  20,
  20,
  15,
  0,
  -30,
  -30,
  5,
  10,
  15,
  15,
  10,
  5,
  -30,
  -40,
  -20,
  0,
  5,
  5,
  0,
  -20,
  -40,
  -50,
  -40,
  -30,
  -30,
  -30,
  -30,
  -40,
  -50,
];
const List<int> _bishopTable = [
  -20,
  -10,
  -10,
  -10,
  -10,
  -10,
  -10,
  -20,
  -10,
  0,
  0,
  0,
  0,
  0,
  0,
  -10,
  -10,
  0,
  5,
  10,
  10,
  5,
  0,
  -10,
  -10,
  5,
  5,
  10,
  10,
  5,
  5,
  -10,
  -10,
  0,
  10,
  10,
  10,
  10,
  0,
  -10,
  -10,
  10,
  10,
  10,
  10,
  10,
  10,
  -10,
  -10,
  5,
  0,
  0,
  0,
  0,
  5,
  -10,
  -20,
  -10,
  -10,
  -10,
  -10,
  -10,
  -10,
  -20,
];
const List<int> _rookTable = [
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  5,
  10,
  10,
  10,
  10,
  10,
  10,
  5,
  -5,
  0,
  0,
  0,
  0,
  0,
  0,
  -5,
  -5,
  0,
  0,
  0,
  0,
  0,
  0,
  -5,
  -5,
  0,
  0,
  0,
  0,
  0,
  0,
  -5,
  -5,
  0,
  0,
  0,
  0,
  0,
  0,
  -5,
  -5,
  0,
  0,
  0,
  0,
  0,
  0,
  -5,
  0,
  0,
  0,
  5,
  5,
  0,
  0,
  0,
];
const List<int> _queenTable = [
  -20,
  -10,
  -10,
  -5,
  -5,
  -10,
  -10,
  -20,
  -10,
  0,
  0,
  0,
  0,
  0,
  0,
  -10,
  -10,
  0,
  5,
  5,
  5,
  5,
  0,
  -10,
  -5,
  0,
  5,
  5,
  5,
  5,
  0,
  -5,
  0,
  0,
  5,
  5,
  5,
  5,
  0,
  -5,
  -10,
  5,
  5,
  5,
  5,
  5,
  0,
  -10,
  -10,
  0,
  5,
  0,
  0,
  0,
  0,
  -10,
  -20,
  -10,
  -10,
  -5,
  -5,
  -10,
  -10,
  -20,
];
const List<int> _kingMidTable = [
  -30,
  -40,
  -40,
  -50,
  -50,
  -40,
  -40,
  -30,
  -30,
  -40,
  -40,
  -50,
  -50,
  -40,
  -40,
  -30,
  -30,
  -40,
  -40,
  -50,
  -50,
  -40,
  -40,
  -30,
  -30,
  -40,
  -40,
  -50,
  -50,
  -40,
  -40,
  -30,
  -20,
  -30,
  -30,
  -40,
  -40,
  -30,
  -30,
  -20,
  -10,
  -20,
  -20,
  -20,
  -20,
  -20,
  -20,
  -10,
  20,
  20,
  0,
  0,
  0,
  0,
  20,
  20,
  20,
  30,
  10,
  0,
  0,
  10,
  30,
  20,
];
const List<int> _kingEndTable = [
  -50,
  -40,
  -30,
  -20,
  -20,
  -30,
  -40,
  -50,
  -30,
  -20,
  -10,
  0,
  0,
  -10,
  -20,
  -30,
  -30,
  -10,
  20,
  30,
  30,
  20,
  -10,
  -30,
  -30,
  -10,
  30,
  40,
  40,
  30,
  -10,
  -30,
  -30,
  -10,
  30,
  40,
  40,
  30,
  -10,
  -30,
  -30,
  -10,
  20,
  30,
  30,
  20,
  -10,
  -30,
  -30,
  -30,
  0,
  0,
  0,
  0,
  -30,
  -30,
  -50,
  -30,
  -30,
  -30,
  -30,
  -30,
  -30,
  -50,
];

class _SearchState {
  SearchResult? best;
}
