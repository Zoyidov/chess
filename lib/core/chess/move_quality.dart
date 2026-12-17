import 'package:flutter/foundation.dart';

import 'chess_ai.dart';
import 'chess_engine.dart';
import 'chess_game.dart';
import 'openings.dart';

/// How good a played move was, shown as an icon on the moved piece.
enum MoveQuality { brilliant, best, good, book, inaccuracy, mistake, blunder }

/// Search used to judge moves: light, so it keeps up with play.
const AiStrength kReviewStrength = AiStrength(depth: 3, timeLimitMs: 600);

const int _clampCp = 1500;

int _pieceValue(ChessPieceType t) => switch (t) {
  ChessPieceType.pawn => 1,
  ChessPieceType.knight => 3,
  ChessPieceType.bishop => 3,
  ChessPieceType.rook => 5,
  ChessPieceType.queen => 9,
  ChessPieceType.king => 0,
};

/// Whether [move] leaves a piece en prise for less than it is worth.
bool isSacrifice(ChessPosition before, ChessMove move, ChessPosition after) {
  if (move.piece.type == ChessPieceType.king ||
      move.piece.type == ChessPieceType.pawn) {
    return false;
  }
  final int given = _pieceValue(move.promotion ?? move.piece.type);
  final int taken = move.captured == null
      ? 0
      : _pieceValue(move.captured!.type);
  // Giving a piece for a mate on the spot is just the best move, and a
  // piece its own side guards is not really left to be taken.
  return given - taken >= 2 &&
      !after.isCheckmate &&
      after.isSquareAttacked(move.to, move.piece.side.opposite) &&
      !after.isSquareAttacked(move.to, move.piece.side);
}

/// Book moves of the built-in openings, as `fen|uci`.
final Set<String> _bookMoves = () {
  final Set<String> out = <String>{};
  for (final ChessOpening o in kOpenings) {
    ChessPosition pos = ChessPosition.fromFen(kStartFen);
    for (final String uci in o.moves) {
      out.add('${pos.fen}|$uci');
      pos = pos.makeMove(pos.parseMove(uci)!);
    }
  }
  return out;
}();

bool isBookMove(String fenBefore, String uci) =>
    _bookMoves.contains('$fenBefore|$uci');

/// Grades a move from the mover's best score and the score after the
/// played move, both in centipawns from the mover's side.
MoveQuality gradeMove({
  required int bestScore,
  required int playedScore,
  required bool playedBest,
  bool sacrifice = false,
}) {
  final int best = bestScore.clamp(-_clampCp, _clampCp);
  final int played = playedScore.clamp(-_clampCp, _clampCp);
  final int loss = (best - played).clamp(0, 2 * _clampCp);
  if (playedBest || loss <= 10) {
    return sacrifice && played >= -50
        ? MoveQuality.brilliant
        : MoveQuality.best;
  }
  if (loss <= 40) return MoveQuality.good;
  if (loss <= 100) return MoveQuality.inaccuracy;
  if (loss <= 250) return MoveQuality.mistake;
  return MoveQuality.blunder;
}

MoveQuality _grade(
  ChessPosition pos,
  ChessMove move,
  SearchResult best,
  int Function(ChessPosition after) scoreAfter,
) {
  final ChessPosition after = pos.makeMove(move);
  final bool playedBest = best.move?.uci == move.uci;
  final int played;
  if (playedBest) {
    played = best.score;
  } else if (after.legalMoves.isEmpty) {
    played = after.isCheckmate ? ChessAi.mateScore : 0;
  } else {
    played = scoreAfter(after);
  }
  return gradeMove(
    bestScore: best.score,
    playedScore: played,
    playedBest: playedBest,
    sacrifice: isSacrifice(pos, move, after),
  );
}

/// Grades the move [args].$2 (UCI) played in the position [args].$1.
/// Runs on a background isolate; returns a [MoveQuality] index or null.
int? classifyMoveSync((String, String) args) {
  final ChessPosition pos = ChessPosition.fromFen(args.$1);
  final ChessMove? move = pos.parseMove(args.$2);
  if (move == null || pos.legalMoves.isEmpty) return null;
  if (isBookMove(pos.fen, move.uci)) return MoveQuality.book.index;
  final SearchResult best = ChessAi.search(pos, kReviewStrength);
  return _grade(
    pos,
    move,
    best,
    (after) => -ChessAi.search(after, kReviewStrength).score,
  ).index;
}

/// [classifyMoveSync] for the web, where `compute` runs on the UI thread.
Future<int?> classifyMoveAsync(String fen, String uci) async {
  final ChessPosition pos = ChessPosition.fromFen(fen);
  final ChessMove? move = pos.parseMove(uci);
  if (move == null || pos.legalMoves.isEmpty) return null;
  if (isBookMove(pos.fen, move.uci)) return MoveQuality.book.index;
  final SearchResult best = await ChessAi.searchAsync(pos, kReviewStrength);
  final ChessPosition after = pos.makeMove(move);
  final int afterScore = best.move?.uci == move.uci || after.legalMoves.isEmpty
      ? 0
      : -(await ChessAi.searchAsync(after, kReviewStrength)).score;
  return _grade(pos, move, best, (_) => afterScore).index;
}

Future<MoveQuality?> classifyMoveInBackground(String fen, String uci) async {
  final int? i = kIsWeb
      ? await classifyMoveAsync(fen, uci)
      : await compute(classifyMoveSync, (fen, uci));
  return i == null ? null : MoveQuality.values[i];
}

/// Grades moves as they are played and remembers the results, so the
/// board can show an icon on the last moved piece.
class MoveQualityTracker extends ChangeNotifier {
  MoveQualityTracker({
    Future<MoveQuality?> Function(String fen, String uci)? classifier,
  }) : _classifier = classifier ?? classifyMoveInBackground;

  final Future<MoveQuality?> Function(String fen, String uci) _classifier;
  final Map<String, MoveQuality> _done = <String, MoveQuality>{};
  final Set<String> _pending = <String>{};
  bool _disposed = false;

  /// The grade of [uci] played in [fen], or null while it is worked out.
  MoveQuality? qualityOf(String fen, String uci) => _done['$fen|$uci'];

  /// The grade of [move], starting the work when it is new.
  MoveQuality? forMove(PlayedMove? move) {
    if (move == null) return null;
    request(move.before.fen, move.move.uci);
    return qualityOf(move.before.fen, move.move.uci);
  }

  /// Starts grading [uci] played in [fen] unless that is done or under way.
  /// Safe to call from `build`: listeners hear about it later.
  void request(String fen, String uci) {
    final String key = '$fen|$uci';
    if (_done.containsKey(key) || !_pending.add(key)) return;
    _classifier(fen, uci)
        .then((q) {
          _pending.remove(key);
          if (_disposed || q == null) return;
          _done[key] = q;
          notifyListeners();
        })
        .catchError((Object _) {
          _pending.remove(key);
        });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
