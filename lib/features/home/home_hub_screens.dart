import 'package:flutter/material.dart';

import '../../core/chess/chess_engine.dart';
import '../../core/chess/puzzles.dart';
import '../../core/localization/online_strings.dart';
import '../../core/localization/stats_strings.dart';
import '../../core/online/online_models.dart';
import '../../core/online/online_service.dart';
import '../../core/state/app_settings.dart';
import '../../core/stats/game_history.dart';
import '../../core/stats/game_record.dart';
import '../../core/stats/player_stats.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chart_widgets.dart';
import '../../core/widgets/chess_artwork.dart';
import '../academy/academy_screens.dart';
import '../auth/auth_screens.dart';
import '../match/match_setup_screens.dart';
import '../puzzles/puzzle_screens.dart';
import '../online/online_history_screen.dart';
import '../online/online_lobby_screen.dart';
import '../online/play_friend_screen.dart';
import '../social/social_screens.dart';
import '../stats/stats_widgets.dart';

/// Slide 3 — Screen 7: Dashboard with the player's real rating, rank and
/// today's puzzle.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;
    final OnlineService online = context.online;
    final PlayerStats stats = PlayerStats.of(context);
    final DateTime now = DateTime.now();
    final int? rating = stats.rating;
    final int today = stats.ratingChangeSince(
      DateTime(now.year, now.month, now.day),
    );
    final List<int> series = stats.ratingSeries(
      since: now.subtract(const Duration(days: 30)),
    );
    final int puzzleIdx = dailyPuzzleIndex(now);
    final ChessPuzzle puzzle = kPuzzles[puzzleIdx];

    void openSignIn() => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const SignInScreen(returnAfterSignIn: true),
      ),
    );

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Stays put while the dashboard scrolls under it.
          Padding(
            key: const ValueKey('dashboard-top-bar'),
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                BrandHeaderLogo(line1: s.brandLine1, line2: s.brandLine2),
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const HighlightsScreen(),
                          ),
                        );
                      },
                      icon: Icon(
                        Icons.notifications_none,
                        size: 22,
                        color: p.textPrimary,
                      ),
                    ),
                    InkWell(
                      onTap: () => showQuickSystemMenu(context),
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: BrutalistGridIcon(),
                      ),
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      key: const ValueKey('dashboard-profile'),
                      onTap: () => settings.setMainTabIndex(4),
                      child: PlayerAvatar(
                        initials: online.profile?.initials ?? '?',
                        size: 34,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.dashboardTitle,
                              style: AppTypography.display(
                                size: 40,
                                color: p.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              s.stats.greeting(
                                now,
                                online.profile?.displayName,
                              ),
                              key: const ValueKey('dashboard-greeting'),
                              style: AppTypography.body(
                                size: 13,
                                color: p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 72,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: p.surface,
                          border: Border.all(color: p.border, width: 1),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${now.day}',
                              style: AppTypography.display(
                                size: 24,
                                height: 1.0,
                                color: p.textPrimary,
                              ),
                            ),
                            Text(
                              s.stats.monthShort(now),
                              style: AppTypography.body(
                                size: 9,
                                weight: 700,
                                color: p.textPrimary,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  s.stats.weekday(now),
                                  style: AppTypography.body(
                                    size: 7.5,
                                    color: p.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Playing a friend is the first thing on the page.
                  _PlayCard(),
                  const SizedBox(height: 12),

                  // Rating card: the online rating, today's change and the last
                  // 30 days. Guests are asked to sign in.
                  BrutalistCard(
                    inverted: true,
                    padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
                    onTap: rating == null
                        ? openSignIn
                        : () => settings.setMainTabIndex(2),
                    child: SizedBox(
                      height: 148,
                      child: Stack(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.dailyRating,
                                style: AppTypography.body(
                                  size: 10,
                                  weight: 600,
                                  letterSpacing: 1.0,
                                  color: p.heroTextSecondary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    rating == null ? '—' : '$rating',
                                    key: const ValueKey('dashboard-rating'),
                                    style: AppTypography.display(
                                      size: 46,
                                      height: 0.9,
                                      color: p.heroTextPrimary,
                                    ),
                                  ),
                                  if (rating != null) ...[
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        '${today > 0 ? '+' : ''}$today ${s.stats.ratingToday}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.body(
                                          size: 12,
                                          weight: 700,
                                          color: today > 0
                                              ? p.positive
                                              : today < 0
                                              ? p.negative
                                              : p.heroTextSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 4),
                              SizedBox(
                                width: 190,
                                child: Text(
                                  rating == null
                                      ? s.stats.noRatingYet
                                      : s.yourRating,
                                  maxLines: 2,
                                  style: AppTypography.body(
                                    size: 10.5,
                                    color: p.heroTextSecondary,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              if (series.length >= 2)
                                SizedBox(
                                  width: 170,
                                  child: SparklineChart(
                                    values: <double>[
                                      for (final int v in series) v.toDouble(),
                                    ],
                                    lineColor: p.heroTextPrimary,
                                    height: 30,
                                  ),
                                )
                              else if (rating == null)
                                Text(
                                  s.stats.signInForRating,
                                  style: AppTypography.body(
                                    size: 11,
                                    weight: 700,
                                    letterSpacing: 0.8,
                                    color: p.heroTextPrimary,
                                  ),
                                ),
                            ],
                          ),
                          const Positioned(
                            right: 26,
                            bottom: -6,
                            child: SculptedChessPiece(
                              type: ChessPieceType.king,
                              side: PieceSide.black,
                              size: 98,
                              rimColor: Colors.white54,
                            ),
                          ),
                          Positioned(
                            right: 0,
                            top: 0,
                            child: InkWell(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const QuickActionsScreen(),
                                  ),
                                );
                              },
                              child: Container(
                                width: 30,
                                height: 30,
                                color: AppColors.pureWhite,
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.north_east,
                                  size: 16,
                                  color: AppColors.jetBlack,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (rating != null)
                    _RankCard(rating: rating)
                  else
                    _RecordCard(stats: stats),
                  const SizedBox(height: 12),

                  // Today's puzzle, picked by date from the built-in set.
                  BrutalistCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.todaysChallenge,
                                style: AppTypography.body(
                                  size: 10,
                                  weight: 600,
                                  letterSpacing: 0.8,
                                  color: p.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                s.stats.mateIn(puzzle.mateIn),
                                style: AppTypography.display(
                                  size: 23,
                                  color: p.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                s.stats.mateInDesc(
                                  puzzle.sideToMove == PieceSide.white,
                                  puzzle.rating,
                                ),
                                style: AppTypography.body(
                                  size: 11,
                                  color: p.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              BrutalistButton(
                                key: const ValueKey('daily-puzzle'),
                                label: s.startChallenge,
                                height: 40,
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => ActivePuzzleScreen(
                                        puzzleIndex: puzzleIdx,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        MiniChessBoard(
                          size: 98,
                          boardTheme: settings.boardTheme,
                          board: ChessPosition.fromFen(puzzle.fen).board,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: BrutalistButton(
                          label: s.quickActionsTitle,
                          outlined: true,
                          height: 44,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const QuickActionsScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: BrutalistButton(
                          label: s.highlightsTitle,
                          outlined: true,
                          height: 44,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const HighlightsScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The quickest ways into a game: a friend by code, the AI, or online.
class _PlayCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final o = context.strings.online;
    void open(Widget screen) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => screen));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrutalistCard(
          key: const ValueKey('dashboard-play-friend'),
          strongBorder: true,
          padding: const EdgeInsets.all(14),
          onTap: () => open(const PlayFriendScreen()),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                color: p.invertedFill,
                alignment: Alignment.center,
                child: Icon(Icons.people_alt, color: p.invertedText, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      o.playFriendHome,
                      style: AppTypography.display(
                        size: 19,
                        color: p.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      o.playFriendHomeDesc,
                      style: AppTypography.body(
                        size: 11,
                        color: p.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward, size: 20, color: p.textPrimary),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: BrutalistButton(
                key: const ValueKey('dashboard-play-ai'),
                label: o.playAi,
                outlined: true,
                height: 42,
                showArrow: false,
                trailingIcon: Icons.smart_toy_outlined,
                onPressed: () => open(const AiDifficultyScreen()),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: BrutalistButton(
                key: const ValueKey('dashboard-play-online'),
                label: o.playOnline,
                outlined: true,
                height: 42,
                showArrow: false,
                trailingIcon: Icons.language,
                onPressed: () => open(const OnlineLobbyScreen()),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The rank that goes with the online rating and the way to the next one.
class _RankCard extends StatelessWidget {
  const _RankCard({required this.rating});

  final int rating;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final int tier = rankTier(rating);
    final int start = rankStart(rating);
    final int? next = nextRankAt(rating);
    final double progress = next == null
        ? 1
        : ((rating - start) / (next - start)).clamp(0.0, 1.0);
    return BrutalistCard(
      padding: const EdgeInsets.all(14),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const LeaderboardScreen()),
        );
      },
      child: Row(
        children: [
          SculptedChessPiece(
            type: rankPiece(tier),
            side: PieceSide.black,
            size: 58,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.currentRank,
                            style: AppTypography.body(
                              size: 10,
                              weight: 600,
                              letterSpacing: 0.8,
                              color: p.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            s.stats.rankName(tier),
                            key: const ValueKey('dashboard-rank'),
                            style: AppTypography.display(
                              size: 28,
                              color: p.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 32,
                      height: 32,
                      color: p.invertedFill,
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.military_tech_outlined,
                        size: 18,
                        color: p.invertedText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 5,
                        color: p.border,
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: progress,
                          child: Container(color: p.invertedFill),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      next == null ? s.stats.maxRank : '$rating / $next',
                      style: AppTypography.body(
                        size: 10,
                        weight: 600,
                        tabular: true,
                        color: p.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Wins, draws and losses on this device, for players without an account.
class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.stats});

  final PlayerStats stats;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    Widget cell(String label, int value) => Expanded(
      child: Column(
        children: [
          Text(
            '$value',
            style: AppTypography.display(size: 26, color: p.textPrimary),
          ),
          Text(
            label,
            style: AppTypography.body(size: 9.5, color: p.textSecondary),
          ),
        ],
      ),
    );
    return BrutalistCard(
      key: const ValueKey('dashboard-record'),
      padding: const EdgeInsets.all(14),
      onTap: () => context.settings.setMainTabIndex(2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.gamesPlayed.toUpperCase(),
            style: AppTypography.body(
              size: 10,
              weight: 600,
              letterSpacing: 0.8,
              color: p.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              cell(s.gamesCaps, stats.gamesPlayed),
              cell(s.winsTab, stats.wins),
              cell(s.drawsTab, stats.draws),
              cell(s.lossesTab, stats.losses),
            ],
          ),
        ],
      ),
    );
  }
}

/// Slide 3 — Screen 8: Quick Actions (`PLAY ONLINE`, `PLAY AI`, `DAILY PUZZLE`, `LEARN`, Motivation Banner).
class QuickActionsScreen extends StatelessWidget {
  const QuickActionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;

    final List<({IconData icon, String title, String desc, VoidCallback onTap})>
    actions = [
      (
        icon: Icons.language,
        title: s.playOnline,
        desc: s.playOnlineDesc,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ChooseGameModeScreen()),
        ),
      ),
      (
        icon: Icons.smart_toy_outlined,
        title: s.playAi,
        desc: s.playAiDesc,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const AiDifficultyScreen()),
        ),
      ),
      (
        icon: Icons.extension_outlined,
        title: s.dailyPuzzle,
        desc: s.dailyPuzzleDesc,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ActivePuzzleScreen()),
        ),
      ),
      (
        icon: Icons.menu_book_outlined,
        title: s.learnTitle,
        desc: s.learnDesc,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const AcademyHomeScreen()),
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            BrutalistTopBar(title: s.quickActionsTitle, showBack: true),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ...actions.map(
                      (a) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: BrutalistCard(
                          padding: const EdgeInsets.all(14),
                          onTap: a.onTap,
                          child: Row(
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                color: p.invertedFill,
                                alignment: Alignment.center,
                                child: Icon(
                                  a.icon,
                                  size: 30,
                                  color: p.invertedText,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      a.title,
                                      style: AppTypography.display(
                                        size: 24,
                                        color: p.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      a.desc,
                                      style: AppTypography.body(
                                        size: 11.5,
                                        height: 1.3,
                                        color: p.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward,
                                size: 18,
                                color: p.textPrimary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Dark bottom motivation banner (`KEEP LEARNING. KEEP GROWING. KEEP WINNING.`)
                    BrutalistCard(
                      inverted: true,
                      padding: const EdgeInsets.all(16),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const AcademyHomeScreen(),
                        ),
                      ),
                      child: SizedBox(
                        height: 130,
                        child: Stack(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  s.motivationBanner,
                                  style: AppTypography.body(
                                    size: 12,
                                    weight: 600,
                                    height: 1.45,
                                    letterSpacing: 0.6,
                                    color: p.heroTextPrimary,
                                  ),
                                ),
                                Container(
                                  width: 30,
                                  height: 30,
                                  color: AppColors.pureWhite,
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.north_east,
                                    size: 16,
                                    color: AppColors.jetBlack,
                                  ),
                                ),
                              ],
                            ),
                            const Positioned(
                              right: 52,
                              bottom: -10,
                              child: SculptedChessPiece(
                                type: ChessPieceType.king,
                                side: PieceSide.white,
                                size: 84,
                              ),
                            ),
                            const Positioned(
                              right: 0,
                              bottom: -12,
                              child: SculptedChessPiece(
                                type: ChessPieceType.knight,
                                side: PieceSide.black,
                                size: 70,
                                rimColor: Colors.white54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Slide 3 — Screen 9: online games in progress and the latest finished
/// games.
class HighlightsScreen extends StatelessWidget {
  const HighlightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final GameHistory history = context.history;
    final String? uid = history.uid;
    final List<GameRecord> recent = history.games.take(5).toList();
    final List<OnlineGameData> active = uid == null
        ? const <OnlineGameData>[]
        : history.activeOnline
              .where((g) => g.isActive && g.sideOf(uid) != null)
              .toList();

    Widget header(String text, {VoidCallback? onMore}) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            text,
            style: AppTypography.body(
              size: 11,
              weight: 700,
              letterSpacing: 1.0,
              color: p.textPrimary,
            ),
          ),
          if (onMore != null)
            InkWell(
              onTap: onMore,
              child: Text(
                s.viewAll,
                style: AppTypography.body(
                  size: 10,
                  weight: 600,
                  color: p.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            BrutalistTopBar(title: s.highlightsTitle, showBack: true),
            Expanded(
              child: RefreshIndicator(
                onRefresh: history.refreshOnline,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
                  children: [
                    if (active.isNotEmpty) ...[
                      header(s.stats.activeGames),
                      for (final OnlineGameData g in active)
                        ActiveGameTile(game: g, myUid: uid!),
                      const SizedBox(height: 10),
                    ],
                    header(
                      s.recentGames,
                      onMore: recent.isEmpty
                          ? null
                          : () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const OnlineHistoryScreen(),
                              ),
                            ),
                    ),
                    if (recent.isEmpty)
                      EmptyStateCard(
                        message: s.stats.noGamesYet,
                        icon: Icons.sports_esports_outlined,
                        actionLabel: s.stats.playNow,
                        onAction: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ChooseGameModeScreen(),
                          ),
                        ),
                      )
                    else
                      for (final GameRecord g in recent)
                        GameRecordTile(game: g),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
