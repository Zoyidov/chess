/// Mate puzzles and the rules for solving them.
library;

import 'chess_ai.dart';
import 'chess_game.dart';

enum PuzzleDifficulty { easy, medium, hard }

class ChessPuzzle {
  const ChessPuzzle({
    required this.id,
    required this.fen,
    required this.mateIn,
    required this.rating,
  });

  final int id;
  final String fen;

  /// Number of moves the solver must play (the last one mates).
  final int mateIn;
  final int rating;

  PieceSide get sideToMove => ChessPosition.fromFen(fen).sideToMove;

  PuzzleDifficulty get difficulty => switch (mateIn) {
        1 => PuzzleDifficulty.easy,
        2 => PuzzleDifficulty.medium,
        _ => PuzzleDifficulty.hard,
      };
}

/// Built-in puzzle set. Every entry is verified by `test/puzzles_test.dart`.
const List<ChessPuzzle> kPuzzles = <ChessPuzzle>[
  ChessPuzzle(
    id: 1,
    fen: '6k1/5ppp/8/8/8/8/5PPP/3R2K1 w - - 0 1',
    mateIn: 1,
    rating: 800,
  ),
  ChessPuzzle(
    id: 2,
    fen: 'r1bqkb1r/pppp1ppp/2n2n2/4p2Q/2B1P3/8/PPPP1PPP/RNB1K1NR w KQkq - 4 4',
    mateIn: 1,
    rating: 850,
  ),
  ChessPuzzle(
    id: 3,
    fen: '6rk/6pp/8/6N1/8/8/1Q6/6K1 w - - 0 1',
    mateIn: 1,
    rating: 950,
  ),
  ChessPuzzle(
    id: 4,
    fen: '5r1k/6pp/7N/8/2Q5/8/6PP/6K1 w - - 0 1',
    mateIn: 2,
    rating: 1150,
  ),
  ChessPuzzle(
    id: 5,
    fen: 'r2qkb1r/pp2nppp/3p4/2pNN1B1/2BnP3/3P4/PPP2PPP/R2bK2R w KQkq - 1 1',
    mateIn: 2,
    rating: 1250,
  ),
  ChessPuzzle(
    id: 6,
    fen: '6k1/pp4p1/2p5/2bp4/8/P5Pb/1P3rrP/2BRRN1K b - - 0 1',
    mateIn: 2,
    rating: 1300,
  ),
  ChessPuzzle(
    id: 7,
    fen: 'r1b1kb1r/pppp1ppp/5q2/4n3/3KP3/2N3PN/PPP4P/R1BQ1B1R b kq - 0 1',
    mateIn: 3,
    rating: 1500,
  ),
];

/// Rating points earned for a solve.
int puzzleRatingGain(ChessPuzzle puzzle, {required int mistakes, required int hints}) {
  final int base = 6 + puzzle.mateIn * 4;
  return (base - mistakes * 4 - hints * 3).clamp(0, base);
}

/// Pure solving logic. Heavy calls are static so the UI can run them on a
/// background isolate with `compute`.
class PuzzleSession {
  PuzzleSession(this.puzzle) : game = ChessGame(fen: puzzle.fen);

  final ChessPuzzle puzzle;
  ChessGame game;
  int movesMade = 0;
  int mistakes = 0;
  int hintsUsed = 0;
  bool get solved => game.result?.reason == GameEndReason.checkmate &&
      game.result?.winner == puzzle.sideToMove;

  int get movesRemaining => puzzle.mateIn - movesMade;
  PieceSide get solverSide => puzzle.sideToMove;

  /// SAN of the solver's moves played so far.
  List<String> get solverMoves => [
        for (final PlayedMove m in game.moves)
          if (m.side == solverSide) m.san,
      ];

  /// Applies an already-judged move and the opponent's reply.
  void applyCorrect(ChessMove move, ChessMove? reply) {
    game.play(move);
    movesMade++;
    if (reply != null && !game.isOver) game.play(reply);
  }

  void undo() {
    if (movesMade == 0) return;
    // Take back the opponent's reply (if any) and the solver's move.
    if (game.lastMove?.side != solverSide) game.undo();
    game.undo();
    movesMade--;
  }

  void reset() {
    game = ChessGame(fen: puzzle.fen);
    movesMade = 0;
  }

  /// Judges [uci] in [fen] with [remaining] solver moves left.
  /// Returns whether it keeps a forced mate, and the defender's reply (UCI)
  /// when the puzzle continues.
  static (bool, String?) judge((String fen, String uci, int remaining) args) {
    final ChessPosition pos = ChessPosition.fromFen(args.$1);
    final ChessMove? move = pos.parseMove(args.$2);
    if (move == null) return (false, null);
    final int remaining = args.$3;
    if (!ChessAi.matesWithin(pos, move, remaining)) return (false, null);
    final ChessPosition next = pos.makeMove(move);
    if (next.isCheckmate) return (true, null);
    return (true, bestDefence(next, remaining - 1)?.uci);
  }

  /// The defender's most stubborn reply: one that avoids the quickest mate,
  /// preferring captures and checks as the natural-looking choice.
  static ChessMove? bestDefence(ChessPosition pos, int solverMovesLeft) {
    final List<ChessMove> replies = pos.legalMoves;
    if (replies.isEmpty) return null;
    final List<ChessMove> stubborn = solverMovesLeft > 1
        ? replies
            .where((r) =>
                !ChessAi.canForceMate(pos.makeMove(r), solverMovesLeft - 1))
            .toList()
        : replies;
    final List<ChessMove> pool = stubborn.isEmpty ? replies : stubborn;
    int natural(ChessMove m) =>
        (m.isCapture ? 2 : 0) + (pos.makeMove(m).isInCheck() ? 1 : 0);
    return (List<ChessMove>.of(pool)
          ..sort((a, b) => natural(b).compareTo(natural(a))))
        .first;
  }

  /// A move that keeps the forced mate (checks first), as UCI.
  static String? hint((String fen, int remaining) args) {
    final ChessPosition pos = ChessPosition.fromFen(args.$1);
    final List<ChessMove> moves = List<ChessMove>.of(pos.legalMoves)
      ..sort((a, b) {
        int k(ChessMove m) {
          final ChessPosition n = pos.makeMove(m);
          if (n.isCheckmate) return 0;
          return n.isInCheck() ? 1 : 2;
        }

        return k(a).compareTo(k(b));
      });
    for (final ChessMove m in moves) {
      if (ChessAi.matesWithin(pos, m, args.$2)) return m.uci;
    }
    return null;
  }
}
