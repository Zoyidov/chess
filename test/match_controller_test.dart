import 'dart:async';

import 'package:chess/core/chess/chess_game.dart';
import 'package:chess/core/state/app_settings.dart';
import 'package:chess/features/match/match_controller.dart';
import 'package:flutter_test/flutter_test.dart';

int sq(String name) => squareFromName(name);

void tap(MatchController c, String from, String to) {
  c.tapSquare(sq(from));
  c.tapSquare(sq(to));
}

void main() {
  test('local game: select, move, turn, undo and flip', () {
    final MatchController c = MatchController(mode: GameModeType.localPassPlay);
    c.tapSquare(sq('e2'));
    expect(c.selected, sq('e2'));
    expect(c.legalTargets, {sq('e3'), sq('e4')});
    c.tapSquare(sq('e4'));
    expect(
      c.board[sq('e4')],
      const BoardPiece(ChessPieceType.pawn, PieceSide.white),
    );
    expect(c.turn, PieceSide.black);
    expect(c.lastFrom, sq('e2'));
    // An illegal target only clears the selection.
    tap(c, 'e7', 'e4');
    expect(c.turn, PieceSide.black);
    c.undo();
    expect(c.game.moves, isEmpty);
    expect(c.turn, PieceSide.white);
    c.flipBoard();
    expect(c.flipped, isTrue);
    c.dispose();
  });

  test('checkmate ends the game', () {
    final MatchController c = MatchController(mode: GameModeType.localPassPlay);
    tap(c, 'f2', 'f3');
    tap(c, 'e7', 'e5');
    tap(c, 'g2', 'g4');
    tap(c, 'd8', 'h4');
    expect(c.isOver, isTrue);
    expect(c.result!.reason, GameEndReason.checkmate);
    expect(c.result!.winner, PieceSide.black);
    expect(c.checkSquare, sq('e1'));
    // No moves after the end.
    tap(c, 'a2', 'a3');
    expect(c.game.moves.length, 4);
    c.dispose();
  });

  test('promotion waits for the chosen piece', () {
    final MatchController c = MatchController(
      mode: GameModeType.localPassPlay,
      fen: '7k/P7/8/8/8/8/8/K7 w - - 0 1',
    );
    tap(c, 'a7', 'a8');
    expect(c.pendingPromotion, isNotNull);
    expect(c.game.moves, isEmpty);
    c.choosePromotion(ChessPieceType.knight);
    expect(c.pendingPromotion, isNull);
    expect(
      c.board[sq('a8')],
      const BoardPiece(ChessPieceType.knight, PieceSide.white),
    );
    expect(c.game.moves.single.san, 'a8=N');
    c.dispose();
  });

  testWidgets('AI replies, and undo takes back both moves', (tester) async {
    final MatchController c = MatchController(
      mode: GameModeType.ai,
      aiMoveFinder: (fen, level) async => 'e7e5',
    );
    tap(c, 'e2', 'e4');
    expect(c.aiThinking, isTrue);
    expect(c.isHumanTurn, isFalse);
    // The player can't move for the AI.
    tap(c, 'd7', 'd5');
    expect(c.game.moves.length, 1);
    await tester.pump(const Duration(milliseconds: 400));
    expect(c.aiThinking, isFalse);
    expect(c.game.moves.map((m) => m.san), ['e4', 'e5']);
    c.undo();
    expect(c.game.moves, isEmpty);
    expect(c.turn, PieceSide.white);
    c.dispose();
  });

  testWidgets('AI plays first when the player takes black', (tester) async {
    final MatchController c = MatchController(
      mode: GameModeType.ai,
      humanSide: PieceSide.black,
      aiMoveFinder: (fen, level) async => 'd2d4',
    );
    expect(c.flipped, isTrue);
    await tester.pump(const Duration(milliseconds: 400));
    expect(c.game.moves.single.san, 'd4');
    expect(c.isHumanTurn, isTrue);
    c.dispose();
  });

  testWidgets('a stuck AI search does not lock the board', (tester) async {
    final MatchController c = MatchController(
      mode: GameModeType.ai,
      aiMoveFinder: (fen, level) => Completer<String?>().future,
      aiMoveTimeout: const Duration(seconds: 2),
    );
    tap(c, 'e2', 'e4');
    expect(c.aiThinking, isTrue);
    await tester.pump(const Duration(seconds: 3));
    expect(c.aiThinking, isFalse);
    expect(c.game.moves.length, 2);
    expect(c.isHumanTurn, isTrue);
    c.dispose();
  });
  test('running out of time loses, resign and draw agreement end games', () {
    final MatchController c = MatchController(
      mode: GameModeType.localPassPlay,
      timeControl: const Duration(minutes: 1),
    );
    tap(c, 'e2', 'e4');
    c.debugSpendTime(const Duration(minutes: 2));
    expect(c.result!.reason, GameEndReason.timeout);
    expect(c.result!.winner, PieceSide.white);
    expect(c.timeLeft(PieceSide.black), Duration.zero);
    c.newGame();
    expect(c.isOver, isFalse);
    expect(c.game.moves, isEmpty);
    expect(c.timeLeft(PieceSide.black), const Duration(minutes: 1));
    c.resign(PieceSide.white);
    expect(c.result!.reason, GameEndReason.resignation);
    expect(c.result!.winner, PieceSide.black);
    c.newGame();
    c.agreeDraw();
    expect(c.result!.isDraw, isTrue);
    c.dispose();
  });
}
