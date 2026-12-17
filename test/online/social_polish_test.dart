import 'package:chess/core/app_runtime.dart';
import 'package:chess/core/online/deep_links.dart';
import 'package:chess/core/online/memory_online_service.dart';
import 'package:chess/core/online/online_models.dart';
import 'package:chess/core/online/online_service.dart';
import 'package:chess/core/state/app_settings.dart';
import 'package:chess/core/theme/app_theme.dart';
import 'package:chess/core/widgets/brutalist_widgets.dart';
import 'package:chess/features/online/account_watcher.dart';
import 'package:chess/features/online/friends_screen.dart';
import 'package:chess/features/online/notifications_screen.dart';
import 'package:chess/features/online/online_match_screen.dart';
import 'package:chess/features/online/play_friend_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget app(OnlineService svc, Widget home) => OnlineScope(
  service: svc,
  child: AppSettingsScope(
    controller: AppSettingsController(),
    child: MaterialApp(
      navigatorKey: AppRuntime.navigatorKey,
      theme: AppTheme.light(),
      builder: (context, child) =>
          AccountWatcher(child: child ?? const SizedBox.shrink()),
      home: home,
    ),
  ),
);

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}

void main() {
  setUp(AppRuntime.seenInvites.clear);

  group('links', () {
    test('game and player links carry their code', () {
      expect(DeepLinks.game('ABCD'), 'https://chess-2157e.web.app/join/ABCD');
      expect(DeepLinks.codeIn('/join/abcd'), 'ABCD');
      expect(DeepLinks.codeIn('jschess://open/join/ABCD'), 'ABCD');
      expect(DeepLinks.codeIn(DeepLinks.player('ABC234')), 'ABC234');
      expect(DeepLinks.codeIn('/u/ABC234/'), 'ABC234');
    });

    test('anything else is not a link to open', () {
      expect(DeepLinks.codeIn('/'), isNull);
      expect(DeepLinks.codeIn('/join/AB'), isNull);
      expect(DeepLinks.codeIn('/u/ABCD'), isNull);
      expect(DeepLinks.codeIn('/settings/ABCD'), isNull);
      expect(DeepLinks.codeIn(null), isNull);
    });
  });

  testWidgets('a game link opens Play a friend and joins the game', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1200));
    final MemoryOnlineBackend backend = MemoryOnlineBackend();
    final MemoryOnlineService alice = MemoryOnlineService(
      backend,
      signedInAs: 'alice',
    );
    final MemoryOnlineService bob = MemoryOnlineService(
      backend,
      signedInAs: 'bob',
    );
    final String code = await alice.createRoom(const TimeControl(5));
    await tester.pumpWidget(app(bob, PlayFriendScreen(joinCode: code)));
    await settle(tester);
    expect(find.byType(OnlineMatchScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a new follower shows in Notifications and Followers', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1200));
    final MemoryOnlineBackend backend = MemoryOnlineBackend();
    final MemoryOnlineService alice = MemoryOnlineService(
      backend,
      signedInAs: 'alice',
    );
    final MemoryOnlineService bob = MemoryOnlineService(
      backend,
      signedInAs: 'bob',
    );
    await tester.pumpWidget(
      app(bob, const Scaffold(body: Center(child: NotificationsBell()))),
    );
    await settle(tester);
    expect(find.byKey(const ValueKey('notifications-badge')), findsNothing);

    await alice.follow(backend.profile('bob')!);
    await settle(tester);
    expect(find.byKey(const ValueKey('notifications-badge')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('notifications-bell')));
    await settle(tester);
    expect(find.byType(NotificationsScreen), findsOneWidget);
    final List<AppNotice> notes = await bob.watchNotifications().first;
    expect(notes.single.type, 'follow');
    expect(notes.single.read, isTrue);

    // Tapping it opens the followers list, where bob can follow back.
    await tester.tap(find.byKey(ValueKey('notice-${notes.single.id}')));
    await settle(tester);
    expect(find.byType(FriendsScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('follower-alice')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('follow-back-alice')));
    await settle(tester);
    expect(
      (await bob.watchFriends().first).map((f) => f.uid),
      contains('alice'),
    );
    expect(find.byKey(const ValueKey('follow-back-alice')), findsNothing);
    expect(find.byKey(const ValueKey('challenge-alice')), findsOneWidget);
  });

  testWidgets('notifications can be cleared after one question', (
    tester,
  ) async {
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
    await alice.follow(backend.profile('bob')!);
    await tester.pumpWidget(app(bob, const NotificationsScreen()));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('clear-notifications')));
    await settle(tester);
    expect(
      find.byKey(const ValueKey('confirm-clear-notifications')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('dialog-confirm')));
    await settle(tester);
    expect(find.byKey(const ValueKey('no-notifications')), findsOneWidget);
    expect(await bob.watchNotifications().first, isEmpty);
  });

  testWidgets('an invite closed without an answer comes back on reopening', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    DateTime now = DateTime(2026, 12, 17, 9);
    final MemoryOnlineBackend backend = MemoryOnlineBackend(clock: () => now);
    final MemoryOnlineService alice = MemoryOnlineService(
      backend,
      signedInAs: 'alice',
    );
    final MemoryOnlineService bob = MemoryOnlineService(
      backend,
      signedInAs: 'bob',
    );
    final String id = await alice.challenge('bob', const TimeControl(10));
    // Bob opens the app 30 minutes later: the invite is still on screen.
    now = now.add(const Duration(minutes: 30));
    await tester.pumpWidget(app(bob, const Scaffold(body: Text('home'))));
    await settle(tester);
    expect(find.byKey(ValueKey('invite-dialog-$id')), findsOneWidget);

    // Closed by tapping outside: not shown again while he stays.
    await tester.tapAt(const Offset(5, 5));
    await settle(tester);
    expect(find.byKey(ValueKey('invite-dialog-$id')), findsNothing);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(tester);
    expect(find.byKey(ValueKey('invite-dialog-$id')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('invite-decline')));
    await settle(tester);
    expect(backend.game(id)!.status, OnlineGameStatus.declined);
  });

  testWidgets('a busy button shows a spinner and ignores taps', (tester) async {
    int taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: BrutalistButton(
            label: 'GO',
            loading: true,
            onPressed: () => taps++,
          ),
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.text('GO'));
    expect(taps, 0);
  });
}
