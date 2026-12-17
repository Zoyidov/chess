import 'package:chess/core/online/memory_online_service.dart';
import 'package:chess/core/online/online_game_logic.dart';
import 'package:chess/core/online/online_models.dart';
import 'package:chess/core/online/online_service.dart';
import 'package:chess/core/state/app_settings.dart';
import 'package:chess/core/theme/app_theme.dart';
import 'package:chess/core/localization/app_strings.dart';
import 'package:chess/features/home/home_hub_screens.dart';
import 'package:chess/features/profile/profile_screens.dart';
import 'package:chess/features/online/online_match_screen.dart';
import 'package:chess/features/online/play_friend_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(OnlineService svc, Widget child) => OnlineScope(
  service: svc,
  child: AppSettingsScope(
    controller: AppSettingsController(),
    child: MaterialApp(theme: AppTheme.light(), home: child),
  ),
);

void main() {
  test('game codes are 4 easy letters and typed codes are cleaned up', () {
    for (int i = 0; i < 200; i++) {
      final String c = newRoomCode();
      expect(c, matches(RegExp(r'^[A-HJ-NP-Z2-9]{4}$')));
    }
    expect(normalizeRoomCode(' k7-qd '), 'K7QD');
    expect(normalizeRoomCode('o1i0'), '');
  });

  test('a friend joins by code once, and never their own game', () async {
    final MemoryOnlineBackend backend = MemoryOnlineBackend();
    final MemoryOnlineService bob = MemoryOnlineService(
      backend,
      signedInAs: 'bob',
    );
    final MemoryOnlineService alice = MemoryOnlineService(
      backend,
      signedInAs: 'alice',
    );
    final MemoryOnlineService carol = MemoryOnlineService(
      backend,
      signedInAs: 'carol',
    );
    final String code = await bob.createRoom(const TimeControl(5));
    expect(code.length, kRoomCodeLength);
    await expectLater(
      bob.joinRoom(code),
      throwsA(isA<OnlineException>().having((e) => e.code, 'code', 'self')),
    );
    await expectLater(
      alice.joinRoom('ZZZZ'),
      throwsA(
        isA<OnlineException>().having((e) => e.code, 'code', 'not-found'),
      ),
    );
    final String id = await alice.joinRoom(code.toLowerCase());
    final g = backend.game(id)!;
    expect(g.isActive, isTrue);
    expect(g.rated, isTrue);
    expect({g.white, g.black}, {'alice', 'bob'});
    expect(await bob.watchRoom(code).first, id);
    await expectLater(
      carol.joinRoom(code),
      throwsA(
        isA<OnlineException>().having((e) => e.code, 'code', 'room-closed'),
      ),
    );
  });

  testWidgets('host shares a code; the friend types it and both play', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    final MemoryOnlineBackend backend = MemoryOnlineBackend();
    final MemoryOnlineService bob = MemoryOnlineService(
      backend,
      signedInAs: 'bob',
    );
    final MemoryOnlineService alice = MemoryOnlineService(
      backend,
      signedInAs: 'alice',
    );

    await tester.pumpWidget(host(bob, const PlayFriendScreen()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('create-room')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('create-room')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final String code =
        (tester.widget(find.byKey(const ValueKey('room-code'))) as Text).data!;
    expect(code.length, 4);
    expect(find.byKey(const ValueKey('copy-room-code')), findsOneWidget);

    // Alice joins from her phone (the service call stands in for it).
    await alice.joinRoom(code);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(OnlineMatchScreen), findsOneWidget);
    expect(backend.rooms[code], isNull);
  });

  testWidgets('typing the 4 letters joins the game', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    final MemoryOnlineBackend backend = MemoryOnlineBackend();
    final MemoryOnlineService bob = MemoryOnlineService(
      backend,
      signedInAs: 'bob',
    );
    final MemoryOnlineService alice = MemoryOnlineService(
      backend,
      signedInAs: 'alice',
    );
    final String code = await bob.createRoom(const TimeControl(10));

    await tester.pumpWidget(host(alice, const PlayFriendScreen()));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('join-code-field')),
      'ZZZ',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('join-room')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('join-room')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('join-error')), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('join-code-field')),
      code.toLowerCase(),
    );
    await tester.pumpAndSettle();
    expect(find.byType(OnlineMatchScreen), findsOneWidget);
  });

  testWidgets('a friend code typed there follows that player', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    final MemoryOnlineBackend backend = MemoryOnlineBackend();
    MemoryOnlineService(backend, signedInAs: 'bob');
    final MemoryOnlineService alice = MemoryOnlineService(
      backend,
      signedInAs: 'alice',
    );
    await tester.pumpWidget(host(alice, const PlayFriendScreen()));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('join-code-field')),
      backend.profile('bob')!.friendCode,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('join-room')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('join-room')));
    await tester.pumpAndSettle();
    expect(backend.friends['alice']!.keys, <String>['bob']);
    expect(backend.requests, isEmpty);
  });

  test('a code game changes the rating unless it was opened casual', () async {
    for (final bool rated in <bool>[true, false]) {
      final MemoryOnlineBackend backend = MemoryOnlineBackend();
      final MemoryOnlineService bob = MemoryOnlineService(
        backend,
        signedInAs: 'bob',
      );
      final MemoryOnlineService alice = MemoryOnlineService(
        backend,
        signedInAs: 'alice',
      );
      final String code = await bob.createRoom(
        const TimeControl(5),
        rated: rated,
      );
      final String id = await alice.joinRoom(code);
      expect(backend.game(id)!.rated, rated);
      await alice.resign(backend.game(id)!);
      await alice.applyRating(backend.game(id)!);
      await bob.applyRating(backend.game(id)!);
      expect(backend.profile('bob')!.rating, rated ? 1216 : 1200);
      expect(backend.profile('alice')!.rating, rated ? 1184 : 1200);
    }
  });

  testWidgets('leaving the waiting screen takes the code down', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    final MemoryOnlineBackend backend = MemoryOnlineBackend();
    final MemoryOnlineService bob = MemoryOnlineService(
      backend,
      signedInAs: 'bob',
    );
    await tester.pumpWidget(host(bob, const PlayFriendScreen()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('create-room')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('create-room')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(backend.rooms, hasLength(1));
    await tester.tap(find.byKey(const ValueKey('cancel-room')));
    await tester.pumpAndSettle();
    expect(backend.rooms, isEmpty);
    expect(find.byKey(const ValueKey('create-room')), findsOneWidget);
  });

  testWidgets('guests still get the one-phone game', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    final MemoryOnlineService guest = MemoryOnlineService(
      MemoryOnlineBackend(),
    );
    await tester.pumpWidget(host(guest, const PlayFriendScreen()));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sign-in-prompt')), findsOneWidget);
    expect(find.byKey(const ValueKey('one-phone-way')), findsOneWidget);
  });

  testWidgets('the home page opens playing a friend', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    final MemoryOnlineService bob = MemoryOnlineService(
      MemoryOnlineBackend(),
      signedInAs: 'bob',
    );
    await tester.pumpWidget(host(bob, const Scaffold(body: DashboardScreen())));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('dashboard-profile')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('dashboard-play-friend')));
    await tester.pumpAndSettle();
    expect(find.byType(PlayFriendScreen), findsOneWidget);
  });

  testWidgets('new screens fit a small phone in every language', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(340, 700));
    for (final AppLocale loc in AppLocale.values) {
      for (final bool dark in <bool>[false, true]) {
        final AppSettingsController settings = AppSettingsController()
          ..setLocale(loc)
          ..setDarkMode(dark);
        final MemoryOnlineService bob = MemoryOnlineService(
          MemoryOnlineBackend(),
          signedInAs: 'bob',
        );
        for (final Widget screen in <Widget>[
          const PlayFriendScreen(),
          const Scaffold(body: DashboardScreen()),
          const Scaffold(body: ProfileScreen()),
        ]) {
          await tester.pumpWidget(
            OnlineScope(
              service: bob,
              child: AppSettingsScope(
                controller: settings,
                child: MaterialApp(
                  theme: dark ? AppTheme.dark() : AppTheme.light(),
                  home: screen,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$loc $screen');
        }
        await tester.pumpWidget(
          OnlineScope(
            service: bob,
            child: AppSettingsScope(
              controller: settings,
              child: MaterialApp(home: const PlayFriendScreen()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const ValueKey('create-room')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('create-room')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull, reason: '$loc waiting');
        await tester.tap(find.byKey(const ValueKey('cancel-room')));
        await tester.pump();
      }
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}
