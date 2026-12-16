import 'package:flutter/material.dart';

import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chart_widgets.dart';
import '../../core/widgets/chess_artwork.dart';
import '../academy/academy_screens.dart';
import '../match/match_setup_screens.dart';
import '../match/live_match_screens.dart';
import '../puzzles/puzzle_screens.dart';
import '../social/social_screens.dart';

/// Slide 3 — Screen 7: Dashboard (`DASHBOARD`, `DAILY RATING`, `CURRENT RANK`, `TODAY'S CHALLENGE`).
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top bar: STRATEGIC CHESS + Bell + 3x3 Grid
            Row(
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
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Title row + square Date card (`12 MAY MONDAY`)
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
                        s.goodMorningAlex,
                        style: AppTypography.body(
                          size: 13,
                          color: p.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 62,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: p.surface,
                    border: Border.all(color: p.border, width: 1),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '12',
                        style: AppTypography.display(
                          size: 24,
                          height: 1.0,
                          color: p.textPrimary,
                        ),
                      ),
                      Text(
                        s.may,
                        style: AppTypography.body(
                          size: 9,
                          weight: 700,
                          color: p.textPrimary,
                        ),
                      ),
                      Text(
                        s.monday,
                        style: AppTypography.body(
                          size: 7.5,
                          color: p.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Hero Dark Card: DAILY RATING `1426 +18` + Sparkline + Sculpted Black King + `↗`
            BrutalistCard(
              inverted: true,
              padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
              onTap: () => settings.setMainTabIndex(2),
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
                              '1426',
                              style: AppTypography.display(
                                size: 46,
                                height: 0.9,
                                color: p.heroTextPrimary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '+18',
                              style: AppTypography.body(
                                size: 13,
                                weight: 700,
                                color: p.positive,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.yourRating,
                          style: AppTypography.body(
                            size: 10.5,
                            color: p.heroTextSecondary,
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: 170,
                          child: SparklineChart(
                            values: const [1360, 1385, 1372, 1405, 1396, 1426],
                            lineColor: p.heroTextPrimary,
                            height: 30,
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

            // CURRENT RANK Card (`KNIGHT` + progress bar `1460 / 1600`)
            BrutalistCard(
              padding: const EdgeInsets.all(14),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const LeaderboardScreen(),
                  ),
                );
              },
              child: Row(
                children: [
                  const SculptedChessPiece(
                    type: ChessPieceType.knight,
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
                                    s.knightRank,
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
                                  widthFactor: 1460 / 1600,
                                  child: Container(color: p.invertedFill),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '1460 / 1600',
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
            ),
            const SizedBox(height: 12),

            // TODAY'S CHALLENGE Card (`CHECKMATE IN 2 MOVES`)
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
                          s.mateIn2,
                          style: AppTypography.display(
                            size: 23,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.mateIn2Desc,
                          style: AppTypography.body(
                            size: 11,
                            color: p.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        BrutalistButton(
                          label: s.startChallenge,
                          height: 40,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const ActivePuzzleScreen(),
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
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Quick Hub Shortcuts to Quick Actions & Highlights (Slides 3.8 & 3.9)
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
            BrutalistTopBar(
              title: s.quickActionsTitle,
              showBack: true,
            ),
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

/// Slide 3 — Screen 9: Highlights (`FEATURED TOURNAMENT`, `RECENT GAMES`, `CONTINUE LAST MATCH`).
class HighlightsScreen extends StatelessWidget {
  const HighlightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;

    final List<({String name, String elo, String result, Color resultColor, String time, String init})>
        recent = [
      (
        name: 'Daniel Kim',
        elo: '1450',
        result: s.win,
        resultColor: p.positive,
        time: '2 min ago',
        init: 'DK',
      ),
      (
        name: 'Lucas Smith',
        elo: '1380',
        result: s.loss,
        resultColor: p.negative,
        time: '1 day ago',
        init: 'LS',
      ),
      (
        name: 'Arjun Patel',
        elo: '1422',
        result: s.draw,
        resultColor: p.textSecondary,
        time: '2 days ago',
        init: 'AP',
      ),
    ];

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            BrutalistTopBar(title: s.highlightsTitle, showBack: true),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // FEATURED TOURNAMENT Card
                    BrutalistCard(
                      padding: const EdgeInsets.all(14),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.featuredTournament,
                                      style: AppTypography.body(
                                        size: 9.5,
                                        weight: 600,
                                        letterSpacing: 0.8,
                                        color: p.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      s.globalChampionship,
                                      style: AppTypography.display(
                                        size: 26,
                                        height: 0.96,
                                        color: p.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                s.prizePool,
                                                style: AppTypography.body(
                                                  size: 9,
                                                  color: p.textSecondary,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              Text(
                                                '\$25,000',
                                                style: AppTypography.body(
                                                  size: 13,
                                                  weight: 700,
                                                  tabular: true,
                                                  color: p.textPrimary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                s.players,
                                                style: AppTypography.body(
                                                  size: 9,
                                                  color: p.textSecondary,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              Text(
                                                '1,248',
                                                style: AppTypography.body(
                                                  size: 13,
                                                  weight: 700,
                                                  tabular: true,
                                                  color: p.textPrimary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    BrutalistButton(
                                      label: s.viewTournament,
                                      height: 38,
                                      onPressed: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) =>
                                                const TournamentDetailScreen(),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                flex: 2,
                                child: Align(
                                  alignment: Alignment.bottomRight,
                                  child: SculptedChessPiece(
                                    type: ChessPieceType.king,
                                    side: PieceSide.black,
                                    size: 108,
                                    withPlinth: true,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Positioned(
                            right: -4,
                            top: -14,
                            child: Container(
                              width: 24,
                              height: 28,
                              color: p.invertedFill,
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.star,
                                size: 13,
                                color: p.invertedText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // RECENT GAMES Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          s.recentGames,
                          style: AppTypography.body(
                            size: 11,
                            weight: 700,
                            letterSpacing: 1.0,
                            color: p.textPrimary,
                          ),
                        ),
                        Text(
                          s.viewAll,
                          style: AppTypography.body(
                            size: 10,
                            weight: 600,
                            color: p.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...recent.map(
                      (g) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: BrutalistCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const GameAnalysisScreen(),
                              ),
                            );
                          },
                          child: Row(
                            children: [
                              PlayerAvatar(initials: g.init, size: 36),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      g.name,
                                      style: AppTypography.body(
                                        size: 13,
                                        weight: 600,
                                        color: p.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      g.elo,
                                      style: AppTypography.body(
                                        size: 11,
                                        tabular: true,
                                        color: p.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    g.result,
                                    style: AppTypography.body(
                                      size: 11,
                                      weight: 700,
                                      color: g.resultColor,
                                    ),
                                  ),
                                  Text(
                                    g.time,
                                    style: AppTypography.body(
                                      size: 9.5,
                                      color: p.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.chevron_right,
                                size: 18,
                                color: p.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Dark CONTINUE LAST MATCH Card
                    BrutalistCard(
                      inverted: true,
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.continueLastMatch,
                                  style: AppTypography.body(
                                    size: 10,
                                    weight: 600,
                                    letterSpacing: 0.8,
                                    color: p.heroTextSecondary,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    const PlayerAvatar(
                                      initials: 'DK',
                                      size: 32,
                                      inverted: true,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Vs. Daniel Kim',
                                            style: AppTypography.body(
                                              size: 12.5,
                                              weight: 600,
                                              color: p.heroTextPrimary,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          Text(
                                            s.onlineMatchLabel,
                                            style: AppTypography.body(
                                              size: 10.5,
                                              color: p.heroTextSecondary,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                BrutalistButton(
                                  label: s.continueBtn,
                                  invertedOnDark: true,
                                  height: 38,
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => const LiveMatchScreen(),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            flex: 2,
                            child: PerspectiveChessboardStrip(
                              height: 92,
                              fadeTop: true,
                            ),
                          ),
                        ],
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
