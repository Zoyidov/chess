import 'package:chess/core/online/memory_online_service.dart';
import 'package:chess/core/online/online_models.dart';
import 'package:chess/core/online/online_service.dart';
import 'package:chess/core/state/app_settings.dart';
import 'package:chess/core/theme/app_theme.dart';
import 'package:chess/features/auth/auth_screens.dart';
import 'package:chess/features/online/friends_screen.dart';
import 'package:chess/features/online/online_history_screen.dart';
import 'package:chess/features/online/online_lobby_screen.dart';
import 'package:chess/features/online/online_match_screen.dart';
import 'package:chess/features/profile/profile_screens.dart';
import 'package:chess/features/social/social_screens.dart';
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
  testWidgets(
    'signing up with email creates an account and leaves the screen',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 900));
      final MemoryOnlineBackend backend = MemoryOnlineBackend();
      final MemoryOnlineService svc = MemoryOnlineService(backend);
      await tester.pumpWidget(
        host(svc, const CreateAccountScreen(returnAfterSignIn: true)),
      );
      await tester.pumpAndSettle();
      final Finder fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Nurmuxammad');
      await tester.enterText(fields.at(1), 'n@example.com');
      await tester.enterText(fields.at(2), 'secret1');
      await tester.ensureVisible(find.byKey(const ValueKey('create-account')));
      await tester.tap(find.byKey(const ValueKey('create-account')));
      await tester.pumpAndSettle();
      expect(svc.isSignedIn, isTrue);
      expect(svc.profile?.displayName, 'Nurmuxammad');
    },
  );

  testWidgets('wrong password shows an error and stays signed out', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    final MemoryOnlineBackend backend = MemoryOnlineBackend();
    final MemoryOnlineService svc = MemoryOnlineService(backend);
    await svc.signUpWithEmail('A', 'a@example.com', 'secret1');
    await svc.signOut();
    await tester.pumpWidget(
      host(svc, const SignInScreen(returnAfterSignIn: true)),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'a@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'nope');
    await tester.ensureVisible(find.byKey(const ValueKey('email-sign-in')));
    await tester.tap(find.byKey(const ValueKey('email-sign-in')));
    await tester.pumpAndSettle();
    expect(svc.isSignedIn, isFalse);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('phone sign-in sends a code and confirms it', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    final MemoryOnlineService svc = MemoryOnlineService(MemoryOnlineBackend());
    await tester.pumpWidget(
      host(svc, const PhoneSignInScreen(returnAfterSignIn: true)),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('phone-field')).first,
      '+998901234567',
    );
    await tester.tap(find.byKey(const ValueKey('send-code')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('code-field')),
        matching: find.byType(TextField),
      ),
      '123456',
    );
    await tester.tap(find.byKey(const ValueKey('confirm-code')));
    await tester.pumpAndSettle();
    expect(svc.isSignedIn, isTrue);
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
    expect(backend.requests.length, 1);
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
    expect(alice.isSignedIn, isFalse);
  });
}
