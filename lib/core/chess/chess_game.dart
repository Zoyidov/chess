/// A full game of chess: move history, undo, and every way a game can end.
library;

import 'chess_engine.dart';

export 'chess_engine.dart';

enum GameOutcome { whiteWins, blackWins, draw }

enum GameEndReason {
  checkmate,
  stalemate,
  fiftyMoveRule,
  threefoldRepetition,
  insufficientMaterial,
  timeout,
  resignation,
  agreement,
}

class GameResult {
  const GameResult(this.outcome, this.reason);

  final GameOutcome outcome;
  final GameEndReason reason;

  PieceSide? get winner => switch (outcome) {
        GameOutcome.whiteWins => PieceSide.white,
        GameOutcome.blackWins => PieceSide.black,
        GameOutcome.draw => null,
      };

  bool get isDraw => outcome == GameOutcome.draw;

  /// `1-0`, `0-1` or `1/2-1/2`.
  String get score => switch (outcome) {
        GameOutcome.whiteWins => '1-0',
        GameOutcome.blackWins => '0-1',
        GameOutcome.draw => '1/2-1/2',
      };

  static GameResult winFor(PieceSide side, GameEndReason reason) => GameResult(
        side == PieceSide.white ? GameOutcome.whiteWins : GameOutcome.blackWins,
        reason,
      );
}

/// A move that was played, with its notation and the position it led to.
class PlayedMove {
  const PlayedMove({
    required this.move,
    required this.san,
    required this.before,
    required this.after,
  });

  final ChessMove move;
  final String san;
  final ChessPosition before;
  final ChessPosition after;

  PieceSide get side => move.piece.side;
}

class ChessGame {
  ChessGame({String fen = kStartFen})
      : _positions = <ChessPosition>[ChessPosition.fromFen(fen)],
        startFen = fen;

  /// Builds a game by replaying moves in SAN or UCI from [fen].
  /// Throws [ArgumentError] if a move is illegal.
  factory ChessGame.fromMoves(List<String> moves, {String fen = kStartFen}) {
    final ChessGame game = ChessGame(fen: fen);
    for (final String text in moves) {
      final ChessMove? m = game.position.parseMove(text);
      if (m == null || game.play(m) == null) {
        throw ArgumentError('Illegal move "$text" in ${game.position.fen}');
      }
    }
    return game;
  }

  final String startFen;
  final List<ChessPosition> _positions;
  final List<PlayedMove> _moves = <PlayedMove>[];
  GameResult? _manualResult;
  GameResult? _autoResult;

  ChessPosition get position => _positions.last;
  List<PlayedMove> get moves => List<PlayedMove>.unmodifiable(_moves);
  List<ChessPosition> get positions =>
      List<ChessPosition>.unmodifiable(_positions);
  PieceSide get turn => position.sideToMove;
  PlayedMove? get lastMove => _moves.isEmpty ? null : _moves.last;

  GameResult? get result => _manualResult ?? _autoResult;
  bool get isOver => result != null;

  /// Number of times the current position has occurred.
  int get repetitionCount {
    final String key = position.repetitionKey;
    return _positions.where((p) => p.repetitionKey == key).length;
  }

  /// Plays a legal move. Returns null if the move is illegal or the game
  /// is already over.
  PlayedMove? play(ChessMove move) {
    if (isOver) return null;
    final ChessPosition before = position;
    final int idx = before.legalMoves.indexOf(move);
    if (idx < 0) return null;
    final ChessMove legal = before.legalMoves[idx];
    final ChessPosition after = before.makeMove(legal);
    final PlayedMove played = PlayedMove(
      move: legal,
      san: before.toSan(legal),
      before: before,
      after: after,
    );
    _positions.add(after);
    _moves.add(played);
    _autoResult = _detectResult();
    return played;
  }

  /// Plays a move given in SAN or UCI.
  PlayedMove? playText(String text) {
    final ChessMove? m = position.parseMove(text);
    return m == null ? null : play(m);
  }

  /// Takes back the last half-move. Also clears a resignation/timeout.
  bool undo() {
    if (_moves.isEmpty) return false;
    _moves.removeLast();
    _positions.removeLast();
    _manualResult = null;
    _autoResult = _detectResult();
    return true;
  }

  void resign(PieceSide side) {
    if (isOver) return;
    _manualResult = GameResult.winFor(side.opposite, GameEndReason.resignation);
  }

  void agreeDraw() {
    if (isOver) return;
    _manualResult = const GameResult(GameOutcome.draw, GameEndReason.agreement);
  }

  /// [side] ran out of time. It is a draw if the opponent has only a king.
  void flagFall(PieceSide side) {
    if (isOver) return;
    _manualResult = position.hasOnlyKing(side.opposite)
        ? const GameResult(GameOutcome.draw, GameEndReason.timeout)
        : GameResult.winFor(side.opposite, GameEndReason.timeout);
  }

  GameResult? _detectResult() {
    final ChessPosition p = position;
    if (p.legalMoves.isEmpty) {
      return p.isInCheck()
          ? GameResult.winFor(p.sideToMove.opposite, GameEndReason.checkmate)
          : const GameResult(GameOutcome.draw, GameEndReason.stalemate);
    }
    if (p.isInsufficientMaterial) {
      return const GameResult(
        GameOutcome.draw,
        GameEndReason.insufficientMaterial,
      );
    }
    if (repetitionCount >= 3) {
      return const GameResult(
        GameOutcome.draw,
        GameEndReason.threefoldRepetition,
      );
    }
    if (p.halfmoveClock >= 100) {
      return const GameResult(GameOutcome.draw, GameEndReason.fiftyMoveRule);
    }
    return null;
  }

  /// Pieces captured *by* [side] (i.e. the opponent's lost pieces).
  List<BoardPiece> capturedBy(PieceSide side) {
    final List<BoardPiece> out = <BoardPiece>[
      for (final PlayedMove m in _moves)
        if (m.side == side && m.move.captured != null) m.move.captured!,
    ];
    out.sort((a, b) => pieceValue(b.type).compareTo(pieceValue(a.type)));
    return out;
  }

  /// Material difference in pawns (positive = white ahead).
  int get materialBalance {
    int score = 0;
    for (int i = 0; i < 64; i++) {
      final BoardPiece? p = position[i];
      if (p == null) continue;
      final int v = pieceValue(p.type) ~/ 100;
      score += p.isWhite ? v : -v;
    }
    return score;
  }

  /// Move list as numbered pairs: `[(1, 'e4', 'e5'), (2, 'Nf3', null)]`.
  List<({int number, String? white, String? black})> get movePairs {
    final List<({int number, String? white, String? black})> out = [];
    for (final PlayedMove m in _moves) {
      final int number = m.before.fullmoveNumber;
      if (m.side == PieceSide.white) {
        out.add((number: number, white: m.san, black: null));
      } else if (out.isNotEmpty &&
          out.last.number == number &&
          out.last.black == null) {
        final last = out.removeLast();
        out.add((number: number, white: last.white, black: m.san));
      } else {
        out.add((number: number, white: null, black: m.san));
      }
    }
    return out;
  }

  /// Portable Game Notation of the moves (no headers).
  String get pgn {
    final StringBuffer b = StringBuffer();
    for (final pair in movePairs) {
      if (b.isNotEmpty) b.write(' ');
      b.write('${pair.number}.');
      b.write(pair.white == null ? '..' : ' ${pair.white}');
      if (pair.black != null) b.write(' ${pair.black}');
    }
    if (result != null) {
      if (b.isNotEmpty) b.write(' ');
      b.write(result!.score);
    }
    return b.toString();
  }
}
