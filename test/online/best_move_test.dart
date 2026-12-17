import 'package:chess/core/chess/chess_game.dart';
import 'package:chess/core/online/memory_online_service.dart';
import 'package:chess/core/online/online_models.dart';
import 'package:chess/core/online/online_service.dart';
import 'package:chess/core/online/phone_number.dart';
import 'package:chess/core/state/app_settings.dart';
import 'package:chess/core/theme/app_theme.dart';
import 'package:chess/core/widgets/chess_artwork.dart';
import 'package:chess/features/match/live_match_screens.dart';
import 'package:chess/features/match/match_controller.dart';
import 'package:chess/features/online/online_match_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

final Finder _secret = find.byKey(const ValueKey('secret-best-move'));

Set<int> _hints(WidgetTester tester) =>
    tester.widget<ChessBoardWidget>(find.byType(ChessBoardWidget)).hintSquares;

void main() {
  test('Uzbek numbers are read and written as +998 ## ### ## ##', () {
    expect(uzPhoneDigits('912719555'), '998912719555');
    expect(uzPhoneDigits('+998 91 271-95-55'), '998912719555');
    expect(uzPhoneDigits('91271955'), isNull);
    expect(uzPhoneDigits('012719555'), isNull);
    expect(formatUzPhone('998912719555'), '+998 91 271 95 55');
  });

  test('only the marked number may see the best move', () async {
    final MemoryOnlineBackend backend = MemoryOnlineBackend();
    final MemoryOnlineService google = MemoryOnlineService(backend);
    await google.signInWithGoogle();
    expect(google.canSeeBestMove, isFalse);
    final MemoryOnlineService other = MemoryOnlineService(backend);
    await other.signInWithPhoneNumber('901234567');
    expect(other.canSeeBestMove, isFalse);
    final MemoryOnlineService me = MemoryOnlineService(backend);
    await me.signInWithPhoneNumber('912719555');
    expect(me.canSeeBestMove, isTrue);
    // Nobody else can take the number while it is held.
    await expectLater(
      MemoryOnlineService(backend).signInWithPhoneNumber('+998912719555'),
      throwsA(isA<OnlineException>()),
    );
  });

  testWidgets('a long press under the board lights up the best move', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    final MemoryOnlineService me = MemoryOnlineService(MemoryOnlineBackend());
    await me.signInWithPhoneNumber('912719555');
    final MatchController c = MatchController(mode: GameModeType.friend);
    addTearDown(c.dispose);
    await tester.pumpWidget(host(me, LiveMatchScreen(controller: c)));
    await tester.pumpAndSettle();
    expect(_secret, findsOneWidget);
    expect(_hints(tester), isEmpty);
    await tester.longPress(_secret);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 3)),
    );
    await tester.pump();
    await tester.pump();
    expect(_hints(tester), hasLength(2));
    // It goes away by itself.
    await tester.pump(const Duration(seconds: 6));
    expect(_hints(tester), isEmpty);
  });

  testWidgets('other players get the plain line', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    final MemoryOnlineService google = MemoryOnlineService(
      MemoryOnlineBackend(),
    );
    await google.signInWithGoogle();
    final MatchController c = MatchController(mode: GameModeType.friend);
    addTearDown(c.dispose);
    await tester.pumpWidget(host(google, LiveMatchScreen(controller: c)));
    await tester.pumpAndSettle();
    expect(_secret, findsNothing);
    expect(find.byKey(const ValueKey('match-status')), findsOneWidget);
  });

  testWidgets('online, unrated: only the marked account', (tester) async {
    const bool rated = false;
    await tester.binding.setSurfaceSize(const Size(390, 900));
    final MemoryOnlineBackend backend = MemoryOnlineBackend();
    final MemoryOnlineService me = MemoryOnlineService(backend);
    await me.signInWithPhoneNumber('912719555');
    final MemoryOnlineService bob = MemoryOnlineService(
      backend,
      signedInAs: 'bob',
    );
    final String id = await me.challenge(
      'bob',
      const TimeControl(10, 0),
      rated: rated,
    );
    await bob.acceptChallenge(backend.game(id)!);
    if (backend.game(id)!.sideOf('bob') == PieceSide.white) {
      await bob.sendMove(backend.game(id)!, 'e2e4');
    }
    await tester.pumpWidget(host(me, OnlineMatchScreen(gameId: id)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('online-status')), findsOneWidget);
    expect(_secret, findsOneWidget);
    expect(find.byKey(const ValueKey('help-note')), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  for (final bool bobReady in <bool>[true, false]) {
    testWidgets(
      'online, rated: ${bobReady ? 'both players, after 5 seconds' : 'nobody when one has an old version'}',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 900));
        final MemoryOnlineBackend backend = MemoryOnlineBackend()
          ..addPlayer('bob', 'bob', helpReady: bobReady);
        // The marked account gets nothing its opponent doesn't have.
        final MemoryOnlineService me = MemoryOnlineService(backend);
        await me.signInWithPhoneNumber('912719555');
        final MemoryOnlineService bob = MemoryOnlineService(
          backend,
          signedInAs: 'bob',
        );
        final String id = await me.challenge(
          'bob',
          const TimeControl(10, 0),
          rated: true,
        );
        await bob.acceptChallenge(backend.game(id)!);
        final bool bobWhite =
            backend.game(id)!.sideOf('bob') == PieceSide.white;
        final List<MemoryOnlineService> order = bobWhite
            ? <MemoryOnlineService>[bob, me]
            : <MemoryOnlineService>[me, bob];
        for (final MemoryOnlineService player in order) {
          await tester.pumpWidget(host(player, OnlineMatchScreen(gameId: id)));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          expect(
            find.byKey(const ValueKey('help-note')),
            bobReady ? findsOneWidget : findsNothing,
          );
          expect(_secret, bobReady ? findsOneWidget : findsNothing);
          if (bobReady) {
            final TestGesture g = await tester.startGesture(
              tester.getCenter(_secret),
            );
            await tester.pump(const Duration(seconds: 2));
            await g.up();
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(seconds: 2)),
            );
            await tester.pump();
            expect(_hints(tester), isEmpty);
            final TestGesture h = await tester.startGesture(
              tester.getCenter(_secret),
            );
            // A finger never rests quite still for that long.
            await tester.pump(const Duration(seconds: 2));
            await h.moveBy(const Offset(14, 10));
            await tester.pump(const Duration(seconds: 2));
            await h.moveBy(const Offset(10, 8));
            await tester.pump(const Duration(milliseconds: 1100));
            await h.up();
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(seconds: 3)),
            );
            await tester.pump();
            await tester.pump();
            expect(_hints(tester), hasLength(2));
          }
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 6));
          if (player == order.first) {
            await player.sendMove(backend.game(id)!, 'e2e4');
          }
        }
      },
    );
  }

  testWidgets('each account is told about the help once, and it is kept', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final MemoryOnlineBackend backend = MemoryOnlineBackend();
    final MemoryOnlineService alice = MemoryOnlineService(
      backend,
      signedInAs: 'alice',
    );
    final MemoryOnlineService bob = MemoryOnlineService(
      backend,
      signedInAs: 'bob',
    );
    Future<bool> told(MemoryOnlineService player) async {
      // A fresh controller, as after restarting the app.
      final AppSettingsController settings = AppSettingsController();
      await settings.attachStorage(prefs);
      final String id = await alice.challenge(
        'bob',
        const TimeControl(10, 0),
        rated: true,
      );
      await bob.acceptChallenge(backend.game(id)!);
      await tester.pumpWidget(
        host(player, OnlineMatchScreen(gameId: id), settings),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(seconds: 5));
      final bool note = find
          .byKey(const ValueKey('help-note'))
          .evaluate()
          .isNotEmpty;
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      return note;
    }

    expect(await told(alice), isTrue);
    expect(await told(alice), isFalse);
    expect(await told(bob), isTrue);
    expect(await told(bob), isFalse);
  });
}
