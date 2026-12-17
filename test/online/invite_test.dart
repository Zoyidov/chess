import 'package:chess/core/app_runtime.dart';
import 'package:chess/core/online/memory_online_service.dart';
import 'package:chess/core/online/online_models.dart';
import 'package:chess/core/online/online_service.dart';
import 'package:chess/core/state/app_settings.dart';
import 'package:chess/core/theme/app_theme.dart';
import 'package:chess/features/auth/auth_screens.dart';
import 'package:chess/features/online/account_watcher.dart';
import 'package:chess/features/online/online_match_screen.dart';
import 'package:chess/features/online/play_friend_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The app's own frame: navigator key and watcher, as in main.dart.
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

void main() {
  setUp(AppRuntime.seenInvites.clear);

  testWidgets('a friend’s invite pops up anywhere and opens the game', (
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
    await tester.pumpWidget(app(bob, const Scaffold(body: Text('home'))));
    await tester.pumpAndSettle();
    final String id = await alice.challenge(
      'bob',
      const TimeControl(5),
      rated: true,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('invite-dialog-$id')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('invite-accept')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(backend.game(id)!.status, OnlineGameStatus.active);
    expect(find.byType(OnlineMatchScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('declining from the pop-up tells the sender', (tester) async {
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
    await tester.pumpWidget(app(bob, const Scaffold(body: Text('home'))));
    await tester.pumpAndSettle();
    final String id = await alice.challenge('bob', const TimeControl(10));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('invite-decline')));
    await tester.pumpAndSettle();
    expect(backend.game(id)!.status, OnlineGameStatus.declined);
    expect(find.byType(OnlineMatchScreen), findsNothing);
  });

  testWidgets('the invite opened from a notification has Accept on the board', (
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
    final String id = await alice.challenge('bob', const TimeControl(10));
    // What tapping the notification does: no pop-up on top of the game.
    AppRuntime.seenInvites.add(id);
    await tester.pumpWidget(app(bob, OnlineMatchScreen(gameId: id)));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(ValueKey('invite-dialog-$id')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('match-invite-accept')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(backend.game(id)!.status, OnlineGameStatus.active);
    expect(find.byKey(const ValueKey('match-invite-accept')), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('friends are challenged from Play a friend, without a code', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1400));
    final MemoryOnlineBackend backend = MemoryOnlineBackend();
    final MemoryOnlineService alice = MemoryOnlineService(
      backend,
      signedInAs: 'alice',
    );
    final MemoryOnlineService bob = MemoryOnlineService(
      backend,
      signedInAs: 'bob',
    );
    await alice.sendFriendRequest(backend.profile('bob')!);
    await bob.answerFriendRequest(
      (await bob.watchFriendRequests().first).single,
      true,
    );
    await tester.pumpWidget(app(alice, const PlayFriendScreen()));
    await tester.pumpAndSettle();
    // The card no longer lists every friend: the list is in a sheet.
    expect(find.byKey(const ValueKey('call-friend-bob')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('choose-friend')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('friend-picker')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('call-friend-bob')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('send-challenge')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(OnlineMatchScreen), findsOneWidget);
    final OnlineGameData game = backend.game(backend.games.keys.single)!;
    expect(game.invitee, 'bob');
    expect(game.status, OnlineGameStatus.pending);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('another device signing in sends this one to sign-in', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    final MemoryOnlineBackend backend = MemoryOnlineBackend();
    final MemoryOnlineService phone = MemoryOnlineService(
      backend,
      deviceId: 'phone',
    );
    await phone.signUpWithPhone('Ali', '901234567', 'secret1');
    await tester.pumpWidget(app(phone, const Scaffold(body: Text('home'))));
    await tester.pumpAndSettle();
    await MemoryOnlineService(
      backend,
      deviceId: 'tablet',
    ).signInWithPhone('901234567', 'secret1');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('signed-out-elsewhere')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('signed-out-elsewhere-ok')));
    await tester.pumpAndSettle();
    expect(find.byType(SignInScreen), findsOneWidget);
    expect(phone.signedOutElsewhere, isFalse);
  });
}
