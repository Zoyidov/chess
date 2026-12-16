import 'package:chess/core/chess/chess_game.dart';
import 'package:chess/core/chess/puzzles.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final ChessPuzzle puzzle in kPuzzles) {
    test('puzzle #${puzzle.id} is a forced mate in ${puzzle.mateIn}', () {
      final PuzzleSession session = PuzzleSession(puzzle);
      while (!session.solved) {
        expect(session.movesRemaining, greaterThan(0));
        final String? uci = PuzzleSession.hint((
          session.game.position.fen,
          session.movesRemaining,
        ));
        expect(uci, isNotNull);
        final (bool ok, String? reply) = PuzzleSession.judge((
          session.game.position.fen,
          uci!,
          session.movesRemaining,
        ));
        expect(ok, isTrue);
        final ChessPosition pos = session.game.position;
        final ChessMove move = pos.parseMove(uci)!;
        final ChessMove? replyMove = reply == null
            ? null
            : pos.makeMove(move).parseMove(reply);
        session.applyCorrect(move, replyMove);
      }
      expect(session.movesMade, puzzle.mateIn);
      expect(session.game.result!.winner, puzzle.sideToMove);
    });
  }

  test('a move that misses the mate is rejected', () {
    final ChessPuzzle p = kPuzzles.first; // Rd8# is the only mate.
    expect(PuzzleSession.judge((p.fen, 'd1d8', 1)).$1, isTrue);
    expect(PuzzleSession.judge((p.fen, 'd1d2', 1)).$1, isFalse);
  });

  test('undo and reset restore the start', () {
    final PuzzleSession s = PuzzleSession(kPuzzles[3]);
    final String start = s.game.position.fen;
    final String hint = PuzzleSession.hint((start, s.movesRemaining))!;
    final (bool ok, String? reply) = PuzzleSession.judge((
      start,
      hint,
      s.movesRemaining,
    ));
    expect(ok, isTrue);
    final ChessMove m = s.game.position.parseMove(hint)!;
    s.applyCorrect(m, s.game.position.makeMove(m).parseMove(reply!));
    expect(s.movesMade, 1);
    s.undo();
    expect(s.movesMade, 0);
    expect(s.game.position.fen, start);
    s.applyCorrect(m, null);
    s.reset();
    expect(s.game.position.fen, start);
  });

  test('rating gain drops with mistakes and hints', () {
    final ChessPuzzle p = kPuzzles[4];
    final int clean = puzzleRatingGain(p, mistakes: 0, hints: 0);
    expect(puzzleRatingGain(p, mistakes: 2, hints: 1), lessThan(clean));
    expect(puzzleRatingGain(p, mistakes: 20, hints: 3), 0);
  });
}
