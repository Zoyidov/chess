import 'dart:async';

import 'package:chess/core/chess/chess_game.dart';
import 'package:chess/core/chess/piece.dart';
import 'package:chess/core/online/elo.dart';
import 'package:chess/core/online/memory_online_service.dart';
import 'package:chess/core/online/online_game_logic.dart';
import 'package:chess/core/online/online_match_controller.dart';
import 'package:chess/core/online/online_models.dart';
import 'package:chess/core/online/online_service.dart';
import 'package:chess/core/online/progress_sync.dart';
import 'package:chess/core/state/app_settings.dart';
import 'package:chess/core/update/app_update.dart';
import 'package:flutter_test/flutter_test.dart';

ChessMove moveFor(OnlineMatchController c, String uci) =>
    c.position.legalMoves.firstWhere((m) => m.uci == uci);

/// Lets stream events and async gaps settle.
Future<void> settle() async {
  for (int i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  group('Elo', () {
    test('equal players win and lose the same amount', () {
      final EloDeltas d = EloDeltas.of(1500, 1500);
      expect(d.win, 16);
      expect(d.draw, 0);
      expect(d.loss, -16);
    });

    test('beating a stronger player is worth more', () {
      expect(EloDeltas.of(1200, 1600).win, greaterThan(25));
      expect(EloDeltas.of(1600, 1200).win, lessThan(7));
    });
  });

  group('App update', () {
    test('compares versions part by part', () {
      expect(compareVersions('1.2.10', '1.2.9'), greaterThan(0));
      expect(compareVersions('1.2', '1.2.0'), 0);
      expect(compareVersions('0.9.0', '1.0.0'), lessThan(0));
      expect(compareVersions('1.0.0+5', '1.0.0'), 0);
    });

    test('decides between required, optional and none', () {
      expect(
        UpdateInfo.decide(
          current: '1.0.0',
          minVersion: '1.1.0',
          latestVersion: '1.2.0',
        ),
        UpdateKind.required,
      );
      expect(
        UpdateInfo.decide(
          current: '1.1.0',
          minVersion: '1.0.0',
          latestVersion: '1.2.0',
        ),
        UpdateKind.optional,
      );
      expect(
        UpdateInfo.decide(
          current: '1.2.0',
          minVersion: '',
          latestVersion: '1.2.0',
        ),
        UpdateKind.none,
      );
      expect(
        UpdateInfo.decide(current: '1.2.0', minVersion: '', latestVersion: ''),
        UpdateKind.none,
      );
    });
  });

  group('Progress sync', () {
    test('merging keeps the furthest progress of both devices', () {
      final SyncedProgress a = SyncedProgress(
        lessonXp: 50,
        completedLessons: {'l1'},
        puzzleRating: 1300,
        puzzlesSolved: 4,
        puzzleIndex: 4,
      );
      final SyncedProgress b = SyncedProgress(
        lessonXp: 20,
        completedLessons: {'l2'},
        puzzleRating: 1250,
        puzzlesSolved: 9,
        puzzleIndex: 9,
      );
      final SyncedProgress m = a.merge(b);
      expect(m.lessonXp, 50);
      expect(m.completedLessons, {'l1', 'l2'});
      expect(m.puzzlesSolved, 9);
      expect(m.puzzleRating, 1250);
    });

    test('settings round-trip the synced progress', () {
      final AppSettingsController s = AppSettingsController();
      final SyncedProgress p = SyncedProgress(
        lessonXp: 30,
        completedLessons: {'l1'},
        puzzleRating: 1220,
        puzzlesSolved: 2,
        puzzleIndex: 2,
      );
      s.applyProgress(p);
      expect(s.progress, p);
    });

    test('a save never lowers what is already stored', () async {
      final MemoryOnlineBackend backend = MemoryOnlineBackend();
      final MemoryOnlineService svc = MemoryOnlineService(
        backend,
        signedInAs: 'alice',
      );
      final String uid = svc.user!.uid;
      backend.progress[uid] = SyncedProgress(
        lessonXp: 300,
        completedLessons: {'old'},
        puzzlesSolved: 12,
        puzzleIndex: 12,
      );
      final SyncedProgress stored = await svc.saveProgress(
        SyncedProgress(lessonXp: 40, completedLessons: {'new'}),
      );
      expect(stored.lessonXp, 300);
      expect(stored.completedLessons, {'old', 'new'});
      expect(backend.progress[uid], stored);
      svc.dispose();
    });

    test('progress the server moves in after sign-in shows up', () async {
      final MemoryOnlineBackend backend = MemoryOnlineBackend();
      final MemoryOnlineService svc = MemoryOnlineService(
        backend,
        signedInAs: 'alice',
      );
      final AppSettingsController settings = AppSettingsController();
      settings.applyProgress(SyncedProgress(lessonXp: 10));
      final ProgressSync sync = ProgressSync(
        settings: settings,
        service: svc,
        debounce: const Duration(milliseconds: 10),
        recheck: const Duration(milliseconds: 50),
      );
      await settle();
      expect(settings.progress.lessonXp, 10);
      // The old phone account's progress arrives a moment later.
      backend.progress[svc.user!.uid] = SyncedProgress(
        lessonXp: 500,
        completedLessons: {'l1', 'l2'},
        puzzlesSolved: 7,
        puzzleIndex: 7,
      );
      await Future<void>.delayed(const Duration(milliseconds: 120));
      await settle();
      expect(settings.progress.lessonXp, 500);
      expect(settings.progress.completedLessons, {'l1', 'l2'});
      expect(settings.progress.puzzlesSolved, 7);
      // A later save on this device keeps it.
      settings.applyProgress(
        settings.progress.merge(SyncedProgress(completedLessons: {'l3'})),
      );
      await Future<void>.delayed(const Duration(milliseconds: 60));
      await settle();
      expect(backend.progress[svc.user!.uid]!.lessonXp, 500);
      expect(backend.progress[svc.user!.uid]!.completedLessons, {
        'l1',
        'l2',
        'l3',
      });
      sync.dispose();
      svc.dispose();
    });
  });

  group('Friend codes', () {
    test('are 6 easy-to-read characters', () {
      for (int i = 0; i < 50; i++) {
        expect(newFriendCode(), matches(RegExp(r'^[A-HJ-NP-Z2-9]{6}$')));
      }
      expect(normalizeFriendCode(' ab-cd 23 '), 'ABCD23');
    });
  });

  group('Online games (in-memory backend)', () {
    late DateTime clock;
    late MemoryOnlineBackend backend;
    late MemoryOnlineService alice;
    late MemoryOnlineService bob;

    setUp(() {
      clock = DateTime(2026, 1, 1, 12);
      backend = MemoryOnlineBackend(clock: () => clock);
      alice = MemoryOnlineService(backend, signedInAs: 'alice');
      bob = MemoryOnlineService(backend, signedInAs: 'bob');
    });

    Future<(String, OnlineMatchController, OnlineMatchController)>
    startGame() async {
      const TimeControl tc = TimeControl(5, 0);
      final Future<String?> waiting = alice.findMatch(tc);
      final String? id = await bob.findMatch(tc);
      expect(id, isNotNull);
      expect(await waiting, id);
      final OnlineMatchController a = OnlineMatchController(
        service: alice,
        gameId: id!,
        myUid: 'alice',
        tickInterval: const Duration(hours: 1),
      );
      final OnlineMatchController b = OnlineMatchController(
        service: bob,
        gameId: id,
        myUid: 'bob',
        tickInterval: const Duration(hours: 1),
      );
      await settle();
      return (id, a, b);
    }

    OnlineMatchController whiteOf(
      OnlineMatchController a,
      OnlineMatchController b,
    ) => a.mySide == PieceSide.white ? a : b;

    test('matchmaking pairs two players with opposite colours', () async {
      final (_, a, b) = await startGame();
      expect(a.mySide, b.mySide.opposite);
      expect(a.isActive, isTrue);
      a.dispose();
      b.dispose();
    });

    test('moves reach the opponent; only the side to move can move', () async {
      final (String id, a, b) = await startGame();
      final OnlineMatchController w = whiteOf(a, b);
      final OnlineMatchController k = identical(w, a) ? b : a;
      expect(w.isMyTurn, isTrue);
      expect(k.isMyTurn, isFalse);

      clock = clock.add(const Duration(seconds: 7));
      expect(w.playMove(moveFor(w, 'e2e4')), isTrue);
      await settle();
      expect(backend.game(id)!.moves, ['e2e4']);
      expect(k.isMyTurn, isTrue);
      expect(k.game.moves.length, 1);
      // White used 7 seconds of its 5 minutes.
      expect(backend.game(id)!.whiteMs, 300000 - 7000);

      // White can't move again on black's turn.
      expect(w.isMyTurn, isFalse);
      await expectLater(
        (w.myUid == 'alice' ? alice : bob).sendMove(backend.game(id)!, 'd2d4'),
        throwsA(anything),
      );
      w.dispose();
      k.dispose();
    });

    test('checkmate ends the game and both ratings change once', () async {
      final (String id, a, b) = await startGame();
      final OnlineMatchController w = whiteOf(a, b);
      final OnlineMatchController k = identical(w, a) ? b : a;
      final int wBefore = backend.profile(w.myUid)!.rating;
      final int kBefore = backend.profile(k.myUid)!.rating;
      final EloDeltas kd = backend.game(id)!.deltasOf(k.mySide);

      // Fool's mate: black wins.
      for (final (OnlineMatchController c, String uci) in [
        (w, 'f2f3'),
        (k, 'e7e5'),
        (w, 'g2g4'),
        (k, 'd8h4'),
      ]) {
        c.playMove(moveFor(c, uci));
        await settle();
      }
      final OnlineGameData g = backend.game(id)!;
      expect(g.status, OnlineGameStatus.finished);
      expect(g.winner, k.myUid);
      expect(g.reason, 'checkmate');
      await settle();
      expect(backend.profile(k.myUid)!.rating, kBefore + kd.win);
      expect(backend.profile(w.myUid)!.rating, lessThan(wBefore));
      expect(backend.profile(k.myUid)!.wins, 1);
      expect(backend.profile(w.myUid)!.losses, 1);
      expect(k.myRatingChange, kd.win);

      // Applying again changes nothing.
      await alice.applyRating(backend.game(id)!);
      await bob.applyRating(backend.game(id)!);
      expect(backend.profile(k.myUid)!.rating, kBefore + kd.win);
      w.dispose();
      k.dispose();
    });

    test('resigning gives the opponent the win', () async {
      final (String id, a, b) = await startGame();
      final OnlineMatchController w = whiteOf(a, b);
      final OnlineMatchController k = identical(w, a) ? b : a;
      w.playMove(moveFor(w, 'e2e4'));
      await settle();
      k.playMove(moveFor(k, 'e7e5'));
      await settle();
      await w.resign();
      await settle();
      expect(backend.game(id)!.winner, k.myUid);
      expect(backend.game(id)!.reason, 'resignation');
      expect(k.isOver, isTrue);
      w.dispose();
      k.dispose();
    });

    test('leaving before both sides moved aborts without rating', () async {
      final (String id, a, b) = await startGame();
      expect(a.canAbort, isTrue);
      await a.resign();
      await settle();
      expect(backend.game(id)!.status, OnlineGameStatus.aborted);
      expect(backend.profile('alice')!.gamesPlayed, 0);
      a.dispose();
      b.dispose();
    });

    test('a draw offer can be declined and accepted', () async {
      final (String id, a, b) = await startGame();
      final OnlineMatchController w = whiteOf(a, b);
      final OnlineMatchController k = identical(w, a) ? b : a;
      w.playMove(moveFor(w, 'e2e4'));
      await settle();
      k.playMove(moveFor(k, 'e7e5'));
      await settle();
      await w.offerDraw();
      await settle();
      expect(k.drawOffered, isTrue);
      expect(w.myDrawOfferPending, isTrue);
      await k.answerDraw(false);
      await settle();
      expect(backend.game(id)!.drawOffer, isNull);
      await w.offerDraw();
      await settle();
      await k.answerDraw(true);
      await settle();
      expect(backend.game(id)!.result, '1/2-1/2');
      expect(backend.game(id)!.reason, 'agreement');
      w.dispose();
      k.dispose();
    });

    test(
      'running out of time loses; it can only be claimed after the flag',
      () async {
        final (String id, a, b) = await startGame();
        final OnlineMatchController w = whiteOf(a, b);
        final OnlineMatchController k = identical(w, a) ? b : a;
        w.playMove(moveFor(w, 'e2e4'));
        await settle();
        k.playMove(moveFor(k, 'e7e5'));
        await settle();
        final OnlineGameData before = backend.game(id)!;
        await expectLater(
          (k.myUid == 'alice' ? alice : bob).claimTimeout(before),
          throwsA(anything),
        );
        clock = clock.add(const Duration(minutes: 6));
        expect(isFlagged(backend.game(id)!, clock), isTrue);
        await (k.myUid == 'alice' ? alice : bob).claimTimeout(
          backend.game(id)!,
        );
        await settle();
        expect(backend.game(id)!.winner, k.myUid);
        expect(backend.game(id)!.reason, 'timeout');
        w.dispose();
        k.dispose();
      },
    );

    test('friends: request, accept, challenge, accept the challenge', () async {
      final PlayerProfile? found = await alice.findPlayerByCode(
        backend.profile('bob')!.friendCode,
      );
      expect(found?.uid, 'bob');
      await alice.sendFriendRequest(found!);
      final List<FriendRequest> reqs = await bob.watchFriendRequests().first;
      expect(reqs.single.from, 'alice');
      await bob.answerFriendRequest(reqs.single, true);
      expect((await alice.watchFriends().first).single.uid, 'bob');
      expect((await bob.watchFriends().first).single.uid, 'alice');

      final String id = await alice.challenge('bob', const TimeControl(10, 0));
      expect(backend.game(id)!.status, OnlineGameStatus.pending);
      final List<OnlineGameData> bobsGames = await bob.watchMyGames().first;
      expect(bobsGames.single.invitee, 'bob');
      await bob.acceptChallenge(bobsGames.single);
      expect(backend.game(id)!.status, OnlineGameStatus.active);
    });

    test(
      'follow: one tap, either side can challenge, unfollow is one-sided',
      () async {
        expect((await alice.findPlayer('BOB'))?.uid, 'bob');
        expect(
          (await alice.findPlayer(backend.profile('bob')!.friendCode))?.uid,
          'bob',
        );
        expect(await alice.findPlayer('nobody'), isNull);
        await expectLater(
          alice.follow(backend.profile('alice')!),
          throwsA(isA<OnlineException>()),
        );

        await alice.follow(backend.profile('bob')!);
        expect((await alice.watchFriends().first).single.uid, 'bob');
        expect(await bob.watchFriends().first, isEmpty);
        expect(await bob.watchFriendRequests().first, isEmpty);

        final String id = await bob.challenge('alice', const TimeControl(5));
        expect(backend.game(id)!.invitee, 'alice');

        await bob.follow(backend.profile('alice')!);
        await alice.removeFriend('bob');
        expect(await alice.watchFriends().first, isEmpty);
        expect((await bob.watchFriends().first).single.uid, 'alice');
      },
    );

    test('a game result replays the same position', () {
      final OnlineGameData g = OnlineGameData.fromMap('x', <String, dynamic>{
        'white': 'a',
        'black': 'b',
        'moves': <String>['e2e4', 'e7e5', 'g1f3'],
        'status': 'active',
        'baseMs': 60000,
        'incMs': 0,
      });
      final (ChessGame game, int ok) = g.replay();
      expect(ok, 3);
      expect(game.turn, PieceSide.black);
    });
  });
}
