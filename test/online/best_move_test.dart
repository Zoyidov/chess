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

Widget host(OnlineService svc, Widget child) => OnlineScope(
  service: svc,
  child: AppSettingsScope(
    controller: AppSettingsController(),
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

  for (final bool rated in <bool>[false, true]) {
    testWidgets('online: ${rated ? 'never in rated' : 'in unrated'} games', (
      tester,
    ) async {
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
      expect(_secret, rated ? findsNothing : findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
