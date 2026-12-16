import 'package:flutter/material.dart';

import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chart_widgets.dart';
import '../../core/widgets/chess_artwork.dart';
import '../match/live_match_screens.dart';

/// Slide 8 — Screens 22, 23, 24: Analytics Overview, Game History, and Performance Analysis.
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _sectionIndex = 0; // 0: Overview, 1: History, 2: Performance
  int _historyFilter = 0; // 0: All, 1: Wins, 2: Losses, 3: Draws

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;

    final List<String> topTabs = [s.overview, s.gameHistory, s.performanceCaps];

    return SafeArea(
      child: Column(
        children: [
          BrutalistTopBar(
            title: _sectionIndex == 1
                ? s.gameHistory
                : (_sectionIndex == 2 ? s.performanceTitle : s.analyticsTitle),
            showBack: false,
            leftWidget: const SizedBox(width: 24),
          ),
          // Sub-tabs matching Dribbble Slide 8
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: p.border, width: 1)),
            ),
            child: Row(
              children: List.generate(topTabs.length, (i) {
                final bool active = _sectionIndex == i;
                return Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _sectionIndex = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: active ? p.strongBorder : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Text(
                        topTabs[i],
                        textAlign: TextAlign.center,
                        style: AppTypography.body(
                          size: 10.5,
                          weight: active ? 700 : 500,
                          letterSpacing: 0.6,
                          color: active ? p.textPrimary : p.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          Expanded(
            child: switch (_sectionIndex) {
              0 => const _AnalyticsOverviewBody(),
              1 => _GameHistoryBody(
                filter: _historyFilter,
                onFilterChanged: (v) => setState(() => _historyFilter = v),
              ),
              _ => const _PerformanceBody(),
            },
          ),
        ],
      ),
    );
  }
}

class _AnalyticsOverviewBody extends StatelessWidget {
  const _AnalyticsOverviewBody();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;

    const List<double> monthlyBars = [18, 28, 22, 38, 30, 50, 42, 46];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Dark CURRENT RATING Card (`1460 ELO +24`)
          BrutalistCard(
            inverted: true,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      s.currentRating,
                      style: AppTypography.body(
                        size: 10,
                        weight: 600,
                        letterSpacing: 0.8,
                        color: p.heroTextSecondary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white24, width: 1),
                      ),
                      child: Text(
                        '${s.days30} ⌄',
                        style: AppTypography.body(
                          size: 10,
                          color: p.heroTextPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  '1460',
                                  style: AppTypography.display(
                                    size: 46,
                                    height: 0.9,
                                    color: p.heroTextPrimary,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'ELO',
                                  style: AppTypography.body(
                                    size: 11,
                                    color: p.heroTextSecondary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '↑ 24',
                                  style: AppTypography.body(
                                    size: 11.5,
                                    weight: 700,
                                    color: p.positive,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            s.bestRating,
                            style: AppTypography.body(
                              size: 11,
                              color: p.heroTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SculptedChessPiece(
                      type: ChessPieceType.king,
                      side: PieceSide.white,
                      size: 56,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SparklineChart(
                  values: const [1150, 1240, 1280, 1340, 1390, 1460],
                  lineColor: p.heroTextPrimary,
                  showGrid: true,
                  height: 68,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // WIN RATE & GAMES PLAYED 2-column row
          Row(
            children: [
              Expanded(
                child: BrutalistCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.winRate,
                        style: AppTypography.body(
                          size: 9.5,
                          weight: 700,
                          color: p.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            '68%',
                            style: AppTypography.display(
                              size: 30,
                              color: p.textPrimary,
                            ),
                          ),
                          const Spacer(),
                          const BrutalistRingGauge(
                            percent: 0.68,
                            centerText: '68%',
                            size: 52,
                            strokeWidth: 5,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _StatMiniRow(label: s.winsTab, value: '34'),
                      _StatMiniRow(label: s.lossesTab, value: '12'),
                      _StatMiniRow(label: s.drawsTab, value: '4'),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BrutalistCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.gamesPlayed,
                        style: AppTypography.body(
                          size: 9.5,
                          weight: 700,
                          color: p.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '50',
                        style: AppTypography.display(
                          size: 30,
                          color: p.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 62,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: monthlyBars
                              .map(
                                (v) => Container(
                                  width: 8,
                                  height: v,
                                  color: v == 50 ? p.invertedFill : p.border,
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        s.thisMonth,
                        style: AppTypography.body(
                          size: 10,
                          color: p.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // ELO GROWTH Card
          BrutalistCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.eloGrowth,
                      style: AppTypography.body(
                        size: 9.5,
                        weight: 700,
                        color: p.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '+124',
                      style: AppTypography.display(size: 32, color: p.positive),
                    ),
                    Text(
                      s.ratingPoints,
                      style: AppTypography.body(
                        size: 10.5,
                        color: p.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SparklineChart(
                    values: const [1336, 1352, 1344, 1380, 1412, 1460],
                    lineColor: p.textPrimary,
                    height: 48,
                  ),
                ),
                const SizedBox(width: 8),
                const SculptedChessPiece(
                  type: ChessPieceType.pawn,
                  side: PieceSide.black,
                  size: 56,
                  withPlinth: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatMiniRow extends StatelessWidget {
  const _StatMiniRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.body(size: 10, color: p.textSecondary),
          ),
          Text(
            value,
            style: AppTypography.body(
              size: 10.5,
              weight: 700,
              tabular: true,
              color: p.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _GameHistoryBody extends StatelessWidget {
  const _GameHistoryBody({required this.filter, required this.onFilterChanged});

  final int filter;
  final ValueChanged<int> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;

    final List<
      ({String name, String elo, String date, int outcome, String init})
    >
    games = [
      (
        name: 'Daniel Kim',
        elo: '1450',
        date: 'Jun 03, 2025',
        outcome: 1,
        init: 'DK',
      ),
      (
        name: 'Lucas Smith',
        elo: '1380',
        date: 'Jun 02, 2025',
        outcome: 2,
        init: 'LS',
      ),
      (
        name: 'Arjun Patel',
        elo: '1422',
        date: 'Jun 01, 2025',
        outcome: 3,
        init: 'AP',
      ),
      (
        name: 'Mateo Garcia',
        elo: '1500',
        date: 'May 30, 2025',
        outcome: 1,
        init: 'MG',
      ),
      (
        name: 'Noah Williams',
        elo: '1340',
        date: 'May 28, 2025',
        outcome: 2,
        init: 'NW',
      ),
      (
        name: 'Ethan Brown',
        elo: '1410',
        date: 'May 27, 2025',
        outcome: 1,
        init: 'EB',
      ),
      (
        name: 'James Anderson',
        elo: '1280',
        date: 'May 25, 2025',
        outcome: 3,
        init: 'JA',
      ),
      (
        name: 'Benjamin Lee',
        elo: '1395',
        date: 'May 24, 2025',
        outcome: 1,
        init: 'BL',
      ),
    ];

    final filtered = filter == 0
        ? games
        : games.where((g) => g.outcome == filter).toList();

    final List<String> chips = [s.allGames, s.winsTab, s.lossesTab, s.drawsTab];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: List.generate(chips.length, (i) {
              final bool active = filter == i;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i == 3 ? 0 : 6),
                  child: InkWell(
                    onTap: () => onFilterChanged(i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: active ? p.invertedFill : p.surface,
                        border: Border.all(
                          color: active ? p.invertedFill : p.border,
                        ),
                      ),
                      child: Text(
                        chips[i],
                        textAlign: TextAlign.center,
                        style: AppTypography.body(
                          size: 9.5,
                          weight: 600,
                          color: active ? p.invertedText : p.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),

          // Dark Summary Bar
          BrutalistCard(
            inverted: true,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        s.winsTab,
                        style: AppTypography.body(
                          size: 9,
                          color: p.heroTextSecondary,
                        ),
                      ),
                      Text(
                        '34',
                        style: AppTypography.display(
                          size: 30,
                          color: p.positive,
                        ),
                      ),
                      Text(
                        '68%',
                        style: AppTypography.body(
                          size: 10,
                          color: p.heroTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        s.lossesTab,
                        style: AppTypography.body(
                          size: 9,
                          color: p.heroTextSecondary,
                        ),
                      ),
                      Text(
                        '12',
                        style: AppTypography.display(
                          size: 30,
                          color: p.negative,
                        ),
                      ),
                      Text(
                        '24%',
                        style: AppTypography.body(
                          size: 10,
                          color: p.heroTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        s.drawsTab,
                        style: AppTypography.body(
                          size: 9,
                          color: p.heroTextSecondary,
                        ),
                      ),
                      Text(
                        '4',
                        style: AppTypography.display(
                          size: 30,
                          color: p.heroTextPrimary,
                        ),
                      ),
                      Text(
                        '8%',
                        style: AppTypography.body(
                          size: 10,
                          color: p.heroTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          ...filtered.map((g) {
            final (String badge, Color badgeColor) = switch (g.outcome) {
              1 => (s.win, p.positive),
              2 => (s.loss, p.negative),
              _ => (s.draw, p.textSecondary),
            };
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: BrutalistCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const GameAnalysisScreen(),
                  ),
                ),
                child: Row(
                  children: [
                    PlayerAvatar(initials: g.init, size: 34),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            g.name,
                            style: AppTypography.body(
                              size: 12.5,
                              weight: 600,
                              color: p.textPrimary,
                            ),
                          ),
                          Text(
                            g.elo,
                            style: AppTypography.body(
                              size: 10.5,
                              tabular: true,
                              color: p.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      g.date,
                      style: AppTypography.body(
                        size: 10,
                        color: p.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      badge,
                      style: AppTypography.body(
                        size: 10.5,
                        weight: 700,
                        color: badgeColor,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.chevron_right, size: 16, color: p.textSecondary),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _PerformanceBody extends StatelessWidget {
  const _PerformanceBody();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;

    final List<({String label, String val, String mark, Color color})> quality =
        [
          (label: s.brilliant, val: '12', mark: '!!', color: p.positive),
          (label: s.great, val: '28', mark: '!', color: p.info),
          (label: s.good, val: '102', mark: '✓', color: p.textPrimary),
          (label: s.inaccuracy, val: '15', mark: '?!', color: p.warning),
          (
            label: s.blunders.toUpperCase(),
            val: '6',
            mark: '??',
            color: p.negative,
          ),
          (label: s.mistakes, val: '18', mark: '?', color: AppColors.orange),
        ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BrutalistCard(
            inverted: true,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.overallAccuracy,
                        style: AppTypography.body(
                          size: 10,
                          weight: 600,
                          letterSpacing: 0.8,
                          color: p.heroTextSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '87.6%',
                        style: AppTypography.display(
                          size: 46,
                          color: p.heroTextPrimary,
                        ),
                      ),
                      Text(
                        s.greatPerformance,
                        style: AppTypography.body(
                          size: 11.5,
                          color: p.heroTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const BrutalistRingGauge(
                  percent: 0.876,
                  centerText: '87.6%',
                  size: 80,
                  strokeWidth: 7,
                  activeColor: Colors.white,
                  trackColor: Colors.white24,
                  textColor: Colors.white,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          BrutalistCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.moveQuality,
                  style: AppTypography.body(
                    size: 10,
                    weight: 700,
                    letterSpacing: 0.8,
                    color: p.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.5,
                  ),
                  itemCount: quality.length,
                  itemBuilder: (context, idx) {
                    final q = quality[idx];
                    return Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        border: Border.all(color: p.border, width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            q.label,
                            style: AppTypography.body(
                              size: 8,
                              weight: 600,
                              color: p.textSecondary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                q.val,
                                style: AppTypography.display(
                                  size: 22,
                                  color: p.textPrimary,
                                ),
                              ),
                              Text(
                                q.mark,
                                style: AppTypography.body(
                                  size: 14,
                                  weight: 800,
                                  color: q.color,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          BrutalistCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.accuracyOverTime,
                  style: AppTypography.body(
                    size: 10,
                    weight: 700,
                    letterSpacing: 0.8,
                    color: p.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                SparklineChart(
                  values: const [62, 70, 68, 76, 81, 88],
                  lineColor: p.textPrimary,
                  showGrid: true,
                  height: 76,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
