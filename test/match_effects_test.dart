import 'package:chess/core/chess/chess_game.dart';
import 'package:chess/core/chess/premove.dart';
import 'package:chess/core/feedback/game_feedback.dart';
import 'package:chess/core/online/memory_online_service.dart';
import 'package:chess/core/online/online_match_controller.dart';
import 'package:chess/core/online/online_models.dart';
import 'package:chess/core/online/online_service.dart';
import 'package:chess/core/state/app_settings.dart';
import 'package:chess/core/theme/app_theme.dart';
import 'package:chess/core/widgets/chess_artwork.dart';
import 'package:chess/features/match/live_match_screens.dart';
import 'package:chess/features/match/match_controller.dart';
import 'package:chess/features/online/online_match_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

int sq(String name) =>
    (8 - int.parse(name[1])) * 8 + 'abcdefgh'.indexOf(name[0]);

class FakePlayer implements SoundPlayer {
  final List<GameSound> played = <GameSound>[];
  @override
  void play(GameSound sound) => played.add(sound);
}

Widget host(
  OnlineService svc,
  Widget child, [
  AppSettingsController? settings,
]) => OnlineScope(
  service: svc,
  child: AppSettingsScope(
    controller: settings ?? AppSettingsController(),
    child: MaterialApp(theme: AppTheme.light(), home: child),
  ),
);

ChessBoardWidget board(WidgetTester t) =>
    t.widget<ChessBoardWidget>(find.byType(ChessBoardWidget));

void main() {
  late FakePlayer player;
  setUp(() => GameFeedback.player = player = FakePlayer());
  tearDown(() => GameFeedback.player = null);

  GameFeedback feedback({bool sound = true}) =>
      GameFeedback(soundOn: () => sound, vibrationOn: () => false);

  test('every kind of move has its own sound, opening a game has none', () {
    final ChessGame g = ChessGame.fromMoves(<String>['e2e4']);
    final GameFeedback f = feedback()..onGame(g, result: g.result);
    expect(player.played, isEmpty);
    for (final String m in <String>['d7d5', 'e4d5', 'd8d5', 'b1c3', 'd5e5']) {
      g.playText(m);
      f.onGame(g, result: g.result);
      f.onGame(g, result: g.result); // a redraw is not a move
    }
    expect(player.played, <GameSound>[
      GameSound.move,
      GameSound.capture,
      GameSound.capture,
      GameSound.move,
      GameSound.check,
    ]);
  });

  test('low time warns once, then ticks every second of the last ten', () {
    final GameFeedback f = feedback();
    void at(int ms) => f.onClock(PieceSide.white, Duration(milliseconds: ms));
    at(31000);
    expect(player.played, isEmpty);
    at(29900);
    at(29700);
    at(15000);
    expect(player.played, <GameSound>[GameSound.lowTime]);
    for (final int ms in <int>[9900, 9700, 9500, 8900, 8700]) {
      at(ms);
    }
    expect(player.played.where((s) => s == GameSound.tick), hasLength(2));
  });

  test('the audio settings are valid on both phones', () {
    // Invalid combinations assert while building.
    expect(AssetSoundPlayer.audioContext.toJson, returnsNormally);
  });

  test('sounds stay off when the setting is off', () {
    final ChessGame g = ChessGame();
    final GameFeedback f = feedback(sound: false)..onGame(g, result: null);
    g.playText('e2e4');
    f.onGame(g, result: null);
    expect(player.played, isEmpty);
  });

  test('a premove resolves only when it became legal', () {
    final ChessGame g = ChessGame.fromMoves(<String>['e2e4']);
    // White may aim at d5 although nothing stands there yet.
    expect(premoveTargets(g.position, sq('e4')), contains(sq('d5')));
    final Premove pre = Premove(sq('e4'), sq('d5'));
    g.playText('a7a6');
    expect(pre.resolve(g.position), isNull);
    final ChessGame h = ChessGame.fromMoves(<String>['e2e4', 'd7d5']);
    expect(pre.resolve(h.position)?.uci, 'e4d5');
  });

  test('a premoved pawn takes a queen', () {
    final ChessGame g = ChessGame(fen: '8/P6k/8/8/8/8/8/K7 w - - 0 1');
    expect(
      Premove(sq('a7'), sq('a8')).resolve(g.position)?.promotion,
      ChessPieceType.queen,
    );
  });

  testWidgets('against the AI a premove follows its reply', (tester) async {
    final MatchController c = MatchController(
      mode: GameModeType.ai,
      aiMoveFinder: (fen, level) async => 'd7d5',
    );
    c
      ..tapSquare(sq('e2'))
      ..tapSquare(sq('e4'))
      ..tapSquare(sq('e4'))
      ..tapSquare(sq('d5'));
    expect(c.premove, Premove(sq('e4'), sq('d5')));
    expect(c.game.moves, hasLength(1));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 250));
    expect(c.game.moves.map((m) => m.san), <String>['e4', 'd5', 'exd5']);
    expect(c.premove, isNull);
    c.dispose();
  });

  testWidgets('online: a premove is sent, a tap cancels it, an impossible one '
      'is dropped', (tester) async {
    final MemoryOnlineBackend backend = MemoryOnlineBackend();
    final MemoryOnlineService alice = MemoryOnlineService(
      backend,
      signedInAs: 'alice',
    );
    final MemoryOnlineService bob = MemoryOnlineService(
      backend,
      signedInAs: 'bob',
    );
    final String id = await bob.joinRoom(
      await alice.createRoom(const TimeControl(10)),
    );
    final bool aliceWhite =
        backend.game(id)!.sideOf('alice') == PieceSide.white;
    final MemoryOnlineService white = aliceWhite ? alice : bob;
    final OnlineMatchController c = OnlineMatchController(
      service: aliceWhite ? bob : alice,
      gameId: id,
      myUid: aliceWhite ? 'bob' : 'alice',
    );
    await tester.pump();
    void pre(String a, String b) => c
      ..tapSquare(sq(a))
      ..tapSquare(sq(b));
    pre('d7', 'd5');
    expect(c.premove, isNotNull);
    c.tapSquare(sq('e4'));
    expect(c.premove, isNull);
    pre('d7', 'd5');
    await white.sendMove(backend.game(id)!, 'e2e4');
    await tester.pump(const Duration(milliseconds: 300));
    expect(backend.game(id)!.moves, <String>['e2e4', 'd7d5']);
    // The pawn can take on e4 only if it still stands there.
    pre('d5', 'e4');
    await white.sendMove(backend.game(id)!, 'e4e5');
    await tester.pump(const Duration(milliseconds: 300));
    expect(c.premove, isNull);
    expect(c.isMyTurn, isTrue);
    expect(backend.game(id)!.moves, hasLength(3));
    c.dispose();
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('checkmate: the king falls first, then the result opens', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    final List<Object?> haptics = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments);
        }
        return null;
      },
    );
    final MatchController c = MatchController(mode: GameModeType.friend);
    addTearDown(c.dispose);
    await tester.pumpWidget(
      host(
        MemoryOnlineService(MemoryOnlineBackend()),
        LiveMatchScreen(controller: c),
      ),
    );
    await tester.pumpAndSettle();
    for (final String m in <String>['f2f3', 'e7e5', 'g2g4', 'd8h4']) {
      c.playMove(c.position.parseMove(m)!);
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(player.played.last, GameSound.checkmate);
    expect(board(tester).fallenKing, sq('e1'));
    await tester.pump(const Duration(milliseconds: 1700));
    expect(find.byKey(const ValueKey('end-stamp')), findsOneWidget);
    expect(find.byType(MatchFinishedScreen), findsNothing);
    expect(haptics.length, greaterThanOrEqualTo(6));
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(MatchFinishedScreen), findsOneWidget);
  });

  testWidgets('online games show the pieces taken and lost', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    final MemoryOnlineBackend backend = MemoryOnlineBackend();
    final MemoryOnlineService alice = MemoryOnlineService(
      backend,
      signedInAs: 'alice',
    );
    final MemoryOnlineService bob = MemoryOnlineService(
      backend,
      signedInAs: 'bob',
    );
    final String id = await bob.joinRoom(
      await alice.createRoom(const TimeControl(10)),
    );
    final bool aliceWhite =
        backend.game(id)!.sideOf('alice') == PieceSide.white;
    final List<MemoryOnlineService> turn = aliceWhite
        ? <MemoryOnlineService>[alice, bob]
        : <MemoryOnlineService>[bob, alice];
    await tester.pumpWidget(host(turn[0], OnlineMatchScreen(gameId: id)));
    await tester.pump(const Duration(milliseconds: 300));
    final List<String> moves = <String>[
      'e2e4',
      'd7d5',
      'e4d5',
      'd8d5',
      'b1c3',
      'a7a6',
      'c3d5',
    ];
    for (int i = 0; i < moves.length; i++) {
      await turn[i % 2].sendMove(backend.game(id)!, moves[i]);
      await tester.pump(const Duration(milliseconds: 300));
    }
    await tester.pump(const Duration(milliseconds: 500));
    final Finder card = find.byKey(const ValueKey('captured-card'));
    expect(
      find.descendant(of: card, matching: find.byType(ChessPieceIcon)),
      findsNWidgets(3),
    );
    expect(
      find.descendant(of: card, matching: find.text('+9')),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
