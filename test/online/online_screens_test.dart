import 'package:chess/core/online/memory_online_service.dart';
import 'package:chess/core/online/online_models.dart';
import 'package:chess/core/online/online_service.dart';
import 'package:chess/core/state/app_settings.dart';
import 'package:chess/core/theme/app_theme.dart';
import 'package:chess/features/auth/auth_screens.dart';
import 'package:chess/features/online/friends_screen.dart';
import 'package:chess/features/online/incoming_inbox.dart';
import 'package:chess/features/online/online_history_screen.dart';
import 'package:chess/features/online/online_lobby_screen.dart';
import 'package:chess/features/online/online_match_screen.dart';
import 'package:chess/features/profile/profile_screens.dart';
import 'package:chess/features/social/social_screens.dart';
import 'package:chess/core/widgets/brutalist_dialogs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(OnlineService svc, Widget child, {AppSettingsController? s}) {
  final AppSettingsController settings = s ?? AppSettingsController();
  return OnlineScope(
    service: svc,
    child: AppSettingsScope(
      controller: settings,
      child: MaterialApp(theme: AppTheme.light(), home: child),
    ),
  );
}

void main() {
  testWidgets('sign-in offers Google and phone, Apple is coming soon', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    final MemoryOnlineService svc = MemoryOnlineService(MemoryOnlineBackend());
    await tester.pumpWidget(
      host(svc, const SignInScreen(returnAfterSignIn: true)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(find.byKey(const ValueKey('apple-coming-soon')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('apple-coming-soon')));
    await tester.pumpAndSettle();
    expect(svc.isSignedIn, isFalse);
    await tester.tap(find.byKey(const ValueKey('google-sign-in')));
    await tester.pumpAndSettle();
    expect(svc.isSignedIn, isTrue);
  });

  Finder field(String key) => find.descendant(
    of: find.byKey(ValueKey(key)),
    matching: find.byType(TextField),
  );

  testWidgets('a phone number and password sign up, then log in again', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    final MemoryOnlineBackend backend = MemoryOnlineBackend();
    final MemoryOnlineService svc = MemoryOnlineService(backend);
    await tester.pumpWidget(
      host(
        svc,
        const PhoneSignInScreen(returnAfterSignIn: true, startWithSignUp: true),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('+998'), findsOneWidget);
    expect(find.byKey(const ValueKey('one-device-note')), findsOneWidget);
    await tester.enterText(field('name-field'), 'Nurmuxammad');
    await tester.enterText(
      find.byKey(const ValueKey('phone-field')),
      '+998 (91) 271-95-55 0',
    );
    await tester.pump();
    expect(find.text('91 271 95 55'), findsOneWidget);
    await tester.enterText(field('password-field'), 'secret1');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('phone-continue')));
    await tester.pumpAndSettle();
    expect(svc.isSignedIn, isTrue);
    expect(svc.user?.phone, '+998 91 271 95 55');
    expect(svc.profile?.displayName, 'Nurmuxammad');

    // Signing out keeps the account: the same number and password log in.
    await svc.signOut();
    expect(svc.isSignedIn, isFalse);
    final MemoryOnlineService again = MemoryOnlineService(backend);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      host(again, const PhoneSignInScreen(returnAfterSignIn: true)),
    );
    await tester.pumpAndSettle();
    expect(field('name-field'), findsNothing);
    await tester.enterText(
      find.byKey(const ValueKey('phone-field')),
      '912719555',
    );
    await tester.enterText(field('password-field'), 'secret1');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('phone-continue')));
    await tester.pumpAndSettle();
    expect(again.isSignedIn, isTrue);
    expect(again.user?.uid, 'p:998912719555');
  });

  testWidgets('a wrong password is refused', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    final MemoryOnlineBackend backend = MemoryOnlineBackend();
    final MemoryOnlineService first = MemoryOnlineService(backend);
    await first.signUpWithPhone('Ali', '901234567', 'secret1');
    await first.signOut();
    final MemoryOnlineService svc = MemoryOnlineService(backend);
    await tester.pumpWidget(
      host(svc, const PhoneSignInScreen(returnAfterSignIn: true)),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('phone-field')),
      '901234567',
    );
    await tester.enterText(field('password-field'), 'wrong12');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('phone-continue')));
    await tester.pumpAndSettle();
    expect(svc.isSignedIn, isFalse);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('a short number waits for all nine digits', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    final MemoryOnlineService svc = MemoryOnlineService(MemoryOnlineBackend());
    await tester.pumpWidget(
      host(svc, const PhoneSignInScreen(returnAfterSignIn: true)),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('phone-field')), '91271');
    await tester.enterText(field('password-field'), 'secret1');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('phone-continue')));
    await tester.pumpAndSettle();
    expect(svc.isSignedIn, isFalse);
  });

  test('signing in on a second device signs the first one out', () async {
    final MemoryOnlineBackend backend = MemoryOnlineBackend();
    final MemoryOnlineService phone = MemoryOnlineService(
      backend,
      deviceId: 'phone',
    );
    await phone.signUpWithPhone('Ali', '901234567', 'secret1');
    final MemoryOnlineService tablet = MemoryOnlineService(
      backend,
      deviceId: 'tablet',
    );
    await tablet.signInWithPhone('+998901234567', 'secret1');
    await Future<void>.delayed(Duration.zero);
    expect(tablet.isSignedIn, isTrue);
    expect(phone.isSignedIn, isFalse);
    expect(phone.signedOutElsewhere, isTrue);
    phone.acknowledgeSignedOutElsewhere();
    expect(phone.signedOutElsewhere, isFalse);
  });

  testWidgets('lobby asks guests to sign in', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    final MemoryOnlineService svc = MemoryOnlineService(MemoryOnlineBackend());
    await tester.pumpWidget(host(svc, const OnlineLobbyScreen()));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sign-in-prompt')), findsOneWidget);
  });

  testWidgets('offline builds show the offline message', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    final OfflineOnlineService svc = OfflineOnlineService();
    for (final Widget w in const [
      OnlineLobbyScreen(),
      FriendsScreen(),
      LeaderboardScreen(),
      OnlineHistoryScreen(),
    ]) {
      await tester.pumpWidget(host(svc, w));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('an invite appears in the lobby and opens the game', (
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
    await alice.sendFriendRequest(backend.profile('bob')!);
    await bob.answerFriendRequest(
      (await bob.watchFriendRequests().first).single,
      true,
    );
    final String id = await alice.challenge('bob', const TimeControl(10, 0));

    await tester.pumpWidget(host(bob, const OnlineLobbyScreen()));
    await tester.pumpAndSettle();
    final Finder accept = find.byKey(ValueKey('accept-$id'));
    await tester.ensureVisible(accept);
    await tester.tap(accept);
    await tester.pumpAndSettle();
    expect(backend.game(id)!.status, OnlineGameStatus.active);
    expect(find.byType(OnlineMatchScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('online-status')), findsOneWidget);
  });

  testWidgets('friends screen adds a player by their code', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    final MemoryOnlineBackend backend = MemoryOnlineBackend();
    final MemoryOnlineService alice = MemoryOnlineService(
      backend,
      signedInAs: 'alice',
    );
    MemoryOnlineService(backend, signedInAs: 'bob');
    await tester.pumpWidget(host(alice, const FriendsScreen()));
    await tester.pumpAndSettle();
    expect(find.text(backend.profile('alice')!.friendCode), findsWidgets);
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('friend-code-field')),
        matching: find.byType(TextField),
      ),
      backend.profile('bob')!.friendCode.toLowerCase(),
    );
    await tester.tap(find.byKey(const ValueKey('add-friend')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('found-bob')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('follow-bob')));
    await tester.pumpAndSettle();
    expect(backend.friends['alice']!.keys, <String>['bob']);
    expect(backend.follows.single, (from: 'alice', to: 'bob'));
    expect(backend.requests, isEmpty);
    expect(find.byKey(const ValueKey('challenge-bob')), findsOneWidget);
  });

  testWidgets('friends screen finds a player by name and follows them', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    final MemoryOnlineBackend backend = MemoryOnlineBackend();
    final MemoryOnlineService alice = MemoryOnlineService(
      backend,
      signedInAs: 'alice',
    );
    await MemoryOnlineService(backend)
        .signUpWithPhone('Botir', '901234567', 'secret1');
    final String botir = backend.usernames['botir']!;
    await tester.pumpWidget(host(alice, const FriendsScreen()));
    await tester.pumpAndSettle();
    final Finder field = find.descendant(
      of: find.byKey(const ValueKey('friend-code-field')),
      matching: find.byType(TextField),
    );

    await tester.enterText(field, 'nobody here');
    await tester.tap(find.byKey(const ValueKey('add-friend')));
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('found-$botir')), findsNothing);

    await tester.enterText(field, '  BOTIR ');
    await tester.tap(find.byKey(const ValueKey('add-friend')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('follow-$botir')));
    await tester.pumpAndSettle();
    expect(backend.friends['alice']!.keys, <String>[botir]);
    // Botir is told, but doesn't follow Alice back by himself.
    expect(backend.follows.single.to, botir);
    expect(backend.friends[botir], isNull);
  });

  testWidgets('profile, leaderboard and settings show the real account', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    final MemoryOnlineBackend backend = MemoryOnlineBackend();
    backend.addPlayer('carol', 'Carol', rating: 1500);
    final MemoryOnlineService alice = MemoryOnlineService(
      backend,
      signedInAs: 'alice',
    );

    await tester.pumpWidget(host(alice, const Scaffold(body: ProfileScreen())));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('profile-name')), findsOneWidget);
    expect(find.text('1200'), findsWidgets);

    await tester.pumpWidget(host(alice, const LeaderboardScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Carol'), findsOneWidget);

    // The account lives on the profile itself, not inside settings.
    await tester.pumpWidget(host(alice, const SettingsScreen()));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sign-out')), findsNothing);
    await tester.pumpWidget(host(alice, const Scaffold(body: ProfileScreen())));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('account-card')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('sign-out')));
    await tester.tap(find.byKey(const ValueKey('sign-out')));
    await tester.pumpAndSettle();
    // Logging out asks first; Cancel keeps the player signed in.
    expect(find.byKey(const ValueKey('confirm-sign-out')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('dialog-cancel')));
    await tester.pumpAndSettle();
    expect(alice.isSignedIn, isTrue);
    await tester.tap(find.byKey(const ValueKey('sign-out')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('dialog-confirm')));
    await tester.pumpAndSettle();
    expect(alice.isSignedIn, isFalse);
  });

  testWidgets('signing out of a phone account keeps it', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    final MemoryOnlineBackend backend = MemoryOnlineBackend();
    final MemoryOnlineService svc = MemoryOnlineService(backend);
    await svc.signUpWithPhone('Ali', '901234567', 'secret1');
    await tester.pumpWidget(host(svc, const Scaffold(body: ProfileScreen())));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('sign-out')));
    await tester.tap(find.byKey(const ValueKey('sign-out')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('dialog-confirm')));
    await tester.pumpAndSettle();
    expect(svc.isSignedIn, isFalse);
    expect(backend.users, contains('p:998901234567'));
  });

  testWidgets('leaving a running game goes back after one question', (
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
    final String code = await alice.createRoom(const TimeControl(10));
    final String id = await bob.joinRoom(code);
    await tester.pumpWidget(
      host(
        alice,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => OnlineMatchScreen(gameId: id),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(OnlineMatchScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(BrutalistDialog), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('dialog-confirm')));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.byType(BrutalistDialog), findsNothing);
    expect(find.byType(OnlineMatchScreen), findsNothing);
    expect(backend.game(id)!.status, OnlineGameStatus.active);
  });

  testWidgets('requests and invites show on the main tabs', (tester) async {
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
    await tester.pumpWidget(host(bob, const Scaffold(body: IncomingInbox())));
    await tester.pumpAndSettle();
    expect(find.byType(TextButton), findsNothing);
    await alice.sendFriendRequest(backend.profile('bob')!);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('accept-friend-alice')));
    await tester.pumpAndSettle();
    expect(backend.friends['bob'], contains('alice'));
    final String id = await alice.challenge('bob', const TimeControl(10));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('accept-$id')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(OnlineMatchScreen), findsOneWidget);
  });
}
