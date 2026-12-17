import 'package:chess/core/chess/chess_game.dart';
import 'package:chess/core/online/elo.dart';
import 'package:chess/core/online/memory_online_service.dart';
import 'package:chess/core/online/online_models.dart';
import 'package:chess/core/online/online_service.dart';
import 'package:chess/core/state/app_settings.dart';
import 'package:chess/core/stats/game_history.dart';
import 'package:chess/core/stats/game_record.dart';
import 'package:chess/core/stats/player_stats.dart';
import 'package:chess/core/theme/app_theme.dart';
import 'package:chess/features/analytics/analytics_screens.dart';
import 'package:chess/features/home/home_hub_screens.dart';
import 'package:chess/features/match/live_match_screens.dart';
import 'package:chess/features/match/match_controller.dart';
import 'package:chess/features/match/match_setup_screens.dart';
import 'package:chess/features/online/online_history_screen.dart';
import 'package:chess/features/profile/profile_screens.dart';
import 'package:chess/features/puzzles/puzzle_screens.dart';
import 'package:chess/features/social/social_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

GameRecord aiGame(
  String id,
  PlayerOutcome me, {
  DateTime? at,
  List<String> moves = const ['e2e4', 'e7e5', 'g1f3', 'b8c6'],
  GameEndReason reason = GameEndReason.checkmate,
  String level = 'medium',
}) => GameRecord(
  id: id,
  kind: GameKind.ai,
  playedAt: at ?? DateTime(2026, 12, 1),
  moves: moves,
  outcome: switch (me) {
    PlayerOutcome.win => GameOutcome.whiteWins,
    PlayerOutcome.loss => GameOutcome.blackWins,
    PlayerOutcome.draw => GameOutcome.draw,
  },
  reason: reason,
  opponentName: 'AI',
  mySide: PieceSide.white,
  myOutcome: me,
  aiLevel: level,
);

GameRecord onlineGame(
  String id,
  PlayerOutcome me,
  int before,
  int delta,
  DateTime at,
) => GameRecord(
  id: id,
  kind: GameKind.online,
  playedAt: at,
  moves: const ['d2d4', 'd7d5'],
  outcome: GameOutcome.draw,
  reason: GameEndReason.resignation,
  opponentName: 'Bob',
  opponentRating: 1250,
  mySide: PieceSide.black,
  myOutcome: me,
  ratingBefore: before,
  ratingChange: delta,
);

Widget host(
  Widget child, {
  GameHistory? history,
  OnlineService? online,
  AppSettingsController? settings,
}) {
  return OnlineScope(
    service: online ?? OfflineOnlineService(),
    child: AppSettingsScope(
      controller: settings ?? AppSettingsController(),
      child: GameHistoryScope(
        history: history ?? GameHistory(),
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(body: child),
        ),
      ),
    ),
  );
}

void main() {
  group('PlayerStats', () {
    test('counts results, streaks, openings and achievements', () {
      final PlayerStats st = PlayerStats.from(
        games: [
          aiGame('5', PlayerOutcome.win, at: DateTime(2026, 12, 5)),
          aiGame('4', PlayerOutcome.win, at: DateTime(2026, 12, 4)),
          aiGame('3', PlayerOutcome.loss, at: DateTime(2026, 12, 3)),
          aiGame(
            '2',
            PlayerOutcome.win,
            at: DateTime(2026, 12, 2),
            level: 'grandmaster',
          ),
          aiGame('1', PlayerOutcome.draw, at: DateTime(2026, 12, 1)),
        ],
      );
      expect(st.gamesPlayed, 5);
      expect((st.wins, st.losses, st.draws), (3, 1, 1));
      expect(st.winRate, 60);
      expect(st.currentStreak, 2);
      expect(st.bestStreak, 2);
      expect(st.favoriteOpening?.games, 5);
      expect(st.asSide(PieceSide.white), (5, 3, 1, 1));
      expect(st.averageMoves, 2);
      final Set<String> earned = {
        for (final a in st.achievements)
          if (a.earned) a.id,
      };
      expect(earned, containsAll(['first_game', 'first_win', 'beat_hard']));
      expect(earned, isNot(contains('games_10')));
      expect(st.rating, isNull);
      expect(st.ratingSeries(), isEmpty);
    });

    test('builds the rating line from rated online games', () {
      final PlayerStats st = PlayerStats.from(
        games: [
          onlineGame('b', PlayerOutcome.win, 1210, 12, DateTime(2026, 12, 10)),
          onlineGame('a', PlayerOutcome.win, 1200, 10, DateTime(2026, 12, 9)),
        ],
        profile: PlayerProfile(uid: 'me', displayName: 'Me', rating: 1222),
      );
      expect(st.ratingSeries(), [1200, 1210, 1222]);
      expect(st.bestRating, 1222);
      expect(st.ratingChangeSince(DateTime(2026, 12, 10)), 12);
    });

    test('an empty history has no numbers to show', () {
      final PlayerStats st = PlayerStats.from(games: const []);
      expect(st.gamesPlayed, 0);
      expect(st.winRate, 0);
      expect(st.favoriteOpening, isNull);
      expect(st.achievements.where((a) => a.earned), isEmpty);
    });
  });

  group('GameHistory', () {
    test('keeps local games across restarts', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final GameHistory h = GameHistory();
      await h.attachStorage(prefs);
      h.recordLocal(aiGame('x', PlayerOutcome.win));
      h.recordLocal(aiGame('x', PlayerOutcome.win)); // same id ignored
      expect(h.games, hasLength(1));

      final GameHistory again = GameHistory();
      await again.attachStorage(prefs);
      expect(again.games.single.id, 'x');
      expect(again.games.single.myOutcome, PlayerOutcome.win);
      expect(again.games.single.replay().moves, hasLength(4));
    });

    test('loads finished online games for the signed-in player', () async {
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
      await bob.acceptChallenge(backend.game(id)!);
      await alice.resign(backend.game(id)!);

      final GameHistory h = GameHistory(online: alice);
      await h.refreshOnline();
      final GameRecord g = h.games.single;
      expect(g.kind, GameKind.online);
      expect(g.myOutcome, PlayerOutcome.loss);
      expect(g.reason, GameEndReason.resignation);
      h.dispose();
    });
  });

  group('Screens use real data', () {
    testWidgets('AI buttons start a game against the AI', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 900));
      final AppSettingsController settings = AppSettingsController()
        ..setGameMode(GameModeType.friend);
      await tester.pumpWidget(
        host(const LiveMatchScreen(), settings: settings),
      );
      await tester.pump();
      final LiveMatchScreen screen = tester.widget(
        find.byType(LiveMatchScreen),
      );
      expect(screen.mode, isNull);
      // The screen picks the AI even though "play a friend" was chosen last.
      final dynamic state = tester.state(find.byType(LiveMatchScreen));
      expect((state.c as MatchController).vsAi, isTrue);
      await tester.pumpWidget(const SizedBox());

      await tester.pumpWidget(
        host(const AiDifficultyScreen(), settings: settings),
      );
      await tester.pumpAndSettle();
      final Finder start = find.byKey(const ValueKey('start-ai-game'));
      await tester.ensureVisible(start);
      await tester.tap(start);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(settings.gameMode, GameModeType.ai);
      expect(
        tester.widget<LiveMatchScreen>(find.byType(LiveMatchScreen)).mode,
        GameModeType.ai,
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a finished AI game is saved to the history', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 900));
      final GameHistory history = GameHistory();
      final MatchController c = MatchController(
        mode: GameModeType.ai,
        fen: 'r1bqkb1r/pppp1ppp/2n2n2/4p2Q/2B1P3/8/PPPP1PPP/RNB1K1NR w KQkq - 4 4',
        aiMoveFinder: (fen, level) async => null,
      );
      await tester.pumpWidget(
        host(LiveMatchScreen(controller: c), history: history),
      );
      await tester.pump();
      final ChessMove mate = c.position.parseMove('h5f7')!;
      c.tapSquare(mate.from);
      c.tapSquare(mate.to);
      await tester.pump();
      expect(c.isOver, isTrue);
      final GameRecord g = history.games.single;
      expect(g.kind, GameKind.ai);
      expect(g.myOutcome, PlayerOutcome.win);
      expect(g.reason, GameEndReason.checkmate);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpWidget(const SizedBox());
      c.dispose();
    });

    testWidgets('empty history shows empty states, not sample players', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 900));
      for (final Widget w in const [
        AnalyticsScreen(),
        DashboardScreen(),
        HighlightsScreen(),
        ProfileScreen(),
        AchievementsScreen(),
        CommunityScreen(),
        PuzzleOfTheDayScreen(),
        OnlineHistoryScreen(),
      ]) {
        await tester.pumpWidget(host(w));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull, reason: '$w');
        for (final String fake in const [
          'Daniel Kim',
          'Arjun Patel',
          'Lucas Smith',
          '1460',
          '68%',
          '24 / 60',
        ]) {
          expect(find.text(fake), findsNothing, reason: '$w shows $fake');
        }
      }
      await tester.pumpWidget(host(const AnalyticsScreen()));
      await tester.pump();
      expect(find.byKey(const ValueKey('analytics-empty')), findsOneWidget);
      await tester.pumpWidget(host(const OnlineHistoryScreen()));
      await tester.pump();
      expect(find.byKey(const ValueKey('history-empty')), findsOneWidget);
    });

    testWidgets('the home screen top bar stays put while it scrolls', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 700));
      await tester.pumpWidget(host(const DashboardScreen()));
      await tester.pump(const Duration(milliseconds: 300));
      final Finder bar = find.byKey(const ValueKey('dashboard-top-bar'));
      final Finder greeting = find.byKey(const ValueKey('dashboard-greeting'));
      final double barY = tester.getTopLeft(bar).dy;
      final double greetingY = tester.getTopLeft(greeting).dy;
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -200),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.getTopLeft(bar).dy, barY);
      expect(tester.getTopLeft(greeting).dy, lessThan(greetingY));
      expect(find.byKey(const ValueKey('dashboard-profile')), findsOneWidget);
    });

    testWidgets('played games show up in analytics and history', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 900));
      final GameHistory history = GameHistory()
        ..recordLocal(aiGame('a', PlayerOutcome.win, at: DateTime.now()))
        ..recordLocal(aiGame('b', PlayerOutcome.loss, at: DateTime.now()));
      await tester.pumpWidget(host(const AnalyticsScreen(), history: history));
      await tester.pump();
      expect(find.byKey(const ValueKey('analytics-empty')), findsNothing);
      expect(find.text('50%'), findsWidgets);

      await tester.pumpWidget(
        host(const OnlineHistoryScreen(), history: history),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('game-a')), findsOneWidget);
      expect(find.byKey(const ValueKey('game-b')), findsOneWidget);
    });
  });
}
