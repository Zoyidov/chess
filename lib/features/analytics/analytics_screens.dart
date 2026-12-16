import 'package:flutter/material.dart';

import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chart_widgets.dart';
import '../../core/chess/chess_game.dart';
import '../../core/online/elo.dart';
import '../../core/widgets/chess_artwork.dart';
import '../../core/localization/stats_strings.dart';
import '../../core/stats/game_history.dart';
import '../../core/stats/game_record.dart';
import '../../core/stats/player_stats.dart';
import '../auth/auth_screens.dart';
import '../match/live_match_screens.dart';
import '../match/match_setup_screens.dart';
import '../stats/stats_widgets.dart';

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

/// Empty message with a button that opens the game mode picker.
class _NoGames extends StatelessWidget {
  const _NoGames();

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return EmptyStateCard(
      key: const ValueKey('analytics-empty'),
      message: s.stats.noGamesYet,
      icon: Icons.sports_esports_outlined,
      actionLabel: s.stats.playNow,
      onAction: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const ChooseGameModeScreen()),
      ),
    );
  }
}

/// Small grey heading inside a card.
class _CardLabel extends StatelessWidget {
  const _CardLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Text(
      text,
      style: AppTypography.body(
        size: 9.5,
        weight: 700,
        letterSpacing: 0.8,
        color: p.textSecondary,
      ),
    );
  }
}

String _signed(int n) => n > 0 ? '+$n' : '$n';

class _AnalyticsOverviewBody extends StatelessWidget {
  const _AnalyticsOverviewBody();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final PlayerStats st = PlayerStats.of(context);
    final DateTime now = DateTime.now();
    final DateTime monthAgo = now.subtract(const Duration(days: 30));
    final int? rating = st.rating;
    final List<int> series30 = st.ratingSeries(since: monthAgo);
    final List<int> seriesAll = st.ratingSeries();
    final int change30 = st.ratingChangeSince(monthAgo);

    // Games per week for the last 8 weeks, oldest first.
    final List<int> weeks = List<int>.filled(8, 0);
    for (final GameRecord g in st.games) {
      final int w = now.difference(g.playedAt).inDays ~/ 7;
      if (w >= 0 && w < 8) weeks[7 - w]++;
    }
    final int maxWeek = weeks.reduce((a, b) => a > b ? a : b);

    return RefreshIndicator(
      onRefresh: () => context.history.refreshOnline(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BrutalistCard(
              key: const ValueKey('analytics-rating'),
              inverted: true,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                                    rating == null ? '—' : '$rating',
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
                                  if (rating != null && change30 != 0) ...[
                                    const SizedBox(width: 8),
                                    Text(
                                      '${change30 > 0 ? '↑' : '↓'} ${change30.abs()}',
                                      style: AppTypography.body(
                                        size: 11.5,
                                        weight: 700,
                                        color: change30 > 0
                                            ? p.positive
                                            : p.negative,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              rating == null
                                  ? s.stats.noRatingYet
                                  : s.stats.bestRatingIs(
                                      st.bestRating ?? rating,
                                    ),
                              style: AppTypography.body(
                                size: 11,
                                color: p.heroTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SculptedChessPiece(
                        type: rankPiece(rankTier(rating ?? 0)),
                        side: PieceSide.white,
                        size: 56,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (rating == null)
                    BrutalistButton(
                      label: s.stats.signInForRating,
                      height: 40,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              const SignInScreen(returnAfterSignIn: true),
                        ),
                      ),
                    )
                  else if (series30.length >= 2)
                    SparklineChart(
                      values: series30.map((v) => v.toDouble()).toList(),
                      lineColor: p.heroTextPrimary,
                      showGrid: true,
                      height: 68,
                    )
                  else
                    Text(
                      s.stats.notEnoughData,
                      style: AppTypography.body(
                        size: 10.5,
                        color: p.heroTextSecondary,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: BrutalistCard(
                    key: const ValueKey('analytics-winrate'),
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _CardLabel(s.winRate),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text(
                              '${st.winRate}%',
                              style: AppTypography.display(
                                size: 28,
                                color: p.textPrimary,
                              ),
                            ),
                            const Spacer(),
                            BrutalistRingGauge(
                              percent: st.winRate / 100,
                              centerText: '${st.winRate}%',
                              size: 48,
                              strokeWidth: 5,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _StatMiniRow(label: s.winsTab, value: '${st.wins}'),
                        _StatMiniRow(label: s.lossesTab, value: '${st.losses}'),
                        _StatMiniRow(label: s.drawsTab, value: '${st.draws}'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: BrutalistCard(
                    key: const ValueKey('analytics-games'),
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _CardLabel(s.gamesPlayed),
                        const SizedBox(height: 6),
                        Text(
                          '${st.gamesPlayed}',
                          style: AppTypography.display(
                            size: 28,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 52,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              for (int i = 0; i < weeks.length; i++)
                                Container(
                                  width: 8,
                                  height: maxWeek == 0
                                      ? 2
                                      : 2 + 50 * weeks[i] / maxWeek,
                                  color: i == weeks.length - 1
                                      ? p.invertedFill
                                      : p.border,
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          s.stats.last8Weeks,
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
            if (rating != null) ...[
              BrutalistCard(
                key: const ValueKey('analytics-growth'),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _CardLabel(s.stats.ratingChange30),
                        const SizedBox(height: 4),
                        Text(
                          _signed(change30),
                          style: AppTypography.display(
                            size: 32,
                            color: change30 > 0
                                ? p.positive
                                : change30 < 0
                                ? p.negative
                                : p.textPrimary,
                          ),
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
                      child: seriesAll.length >= 2
                          ? SparklineChart(
                              values: seriesAll
                                  .map((v) => v.toDouble())
                                  .toList(),
                              lineColor: p.textPrimary,
                              height: 48,
                            )
                          : const SizedBox(height: 48),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (st.games.isEmpty) const _NoGames(),
          ],
        ),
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
    final PlayerStats st = PlayerStats.of(context);

    final List<GameRecord> filtered = switch (filter) {
      1 => st.decided.where((g) => g.myOutcome == PlayerOutcome.win).toList(),
      2 => st.decided.where((g) => g.myOutcome == PlayerOutcome.loss).toList(),
      3 => st.decided.where((g) => g.myOutcome == PlayerOutcome.draw).toList(),
      _ => st.games,
    };

    final List<String> chips = [s.allGames, s.winsTab, s.lossesTab, s.drawsTab];

    Widget summary(String label, int n, Color color) => Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: AppTypography.body(size: 9, color: p.heroTextSecondary),
          ),
          Text('$n', style: AppTypography.display(size: 30, color: color)),
          Text(
            '${st.percentOf(n)}%',
            style: AppTypography.body(size: 10, color: p.heroTextSecondary),
          ),
        ],
      ),
    );

    return RefreshIndicator(
      onRefresh: () => context.history.refreshOnline(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        children: [
          Row(
            children: List.generate(chips.length, (i) {
              final bool active = filter == i;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i == 3 ? 0 : 6),
                  child: InkWell(
                    key: ValueKey('history-filter-$i'),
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
          BrutalistCard(
            inverted: true,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
            child: Row(
              children: [
                summary(s.winsTab, st.wins, p.positive),
                summary(s.lossesTab, st.losses, p.negative),
                summary(s.drawsTab, st.draws, p.heroTextPrimary),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (st.games.isEmpty)
            const _NoGames()
          else if (filtered.isEmpty)
            EmptyStateCard(message: s.stats.noGamesYet)
          else
            for (final GameRecord g in filtered) GameRecordTile(game: g),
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
    final PlayerStats st = PlayerStats.of(context);

    if (st.games.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
        children: const [_NoGames()],
      );
    }

    Widget line(String left, String right, {Color? color}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              left,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body(size: 12, color: p.textPrimary),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            right,
            style: AppTypography.body(
              size: 11.5,
              weight: 700,
              tabular: true,
              color: color ?? p.textSecondary,
            ),
          ),
        ],
      ),
    );

    Widget section(Key key, String title, List<Widget> rows) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: BrutalistCard(
        key: key,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [_CardLabel(title), const SizedBox(height: 8), ...rows],
        ),
      ),
    );

    final (int wg, int ww, int wd, int wl) = st.asSide(PieceSide.white);
    final (int bg, int bw, int bd, int bl) = st.asSide(PieceSide.black);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: BrutalistCard(
            key: const ValueKey('performance-winrate'),
            inverted: true,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.winRate,
                        style: AppTypography.body(
                          size: 10,
                          weight: 600,
                          letterSpacing: 0.8,
                          color: p.heroTextSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${st.winRate}%',
                        style: AppTypography.display(
                          size: 46,
                          color: p.heroTextPrimary,
                        ),
                      ),
                      Text(
                        s.stats.wdl(st.wins, st.draws, st.losses),
                        style: AppTypography.body(
                          size: 11.5,
                          color: p.heroTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                BrutalistRingGauge(
                  percent: st.winRate / 100,
                  centerText: '${st.winRate}%',
                  size: 80,
                  strokeWidth: 7,
                  activeColor: Colors.white,
                  trackColor: Colors.white24,
                  textColor: Colors.white,
                ),
              ],
            ),
          ),
        ),
        section(const ValueKey('performance-streaks'), s.stats.streaksTitle, [
          line(s.stats.currentStreak, '${st.currentStreak}'),
          line(s.stats.bestStreak, '${st.bestStreak}'),
          line(s.stats.avgMoves, '${st.averageMoves}'),
        ]),
        if (wg + bg > 0)
          section(const ValueKey('performance-sides'), s.stats.sidesTitle, [
            line(
              '${s.stats.asWhite} · ${s.stats.gamesCount(wg)}',
              s.stats.wdl(ww, wd, wl),
            ),
            line(
              '${s.stats.asBlack} · ${s.stats.gamesCount(bg)}',
              s.stats.wdl(bw, bd, bl),
            ),
          ]),
        section(const ValueKey('performance-modes'), s.stats.byMode, [
          for (final (GameKind k, int n, int w) in st.byKind)
            line(
              '${kindLabel(s, k)} · ${s.stats.gamesCount(n)}',
              k == GameKind.local
                  ? ''
                  : s.stats.winRateOf(n == 0 ? 0 : (w * 100 / n).round()),
            ),
        ]),
        if (st.openings.isNotEmpty)
          section(
            const ValueKey('performance-openings'),
            s.stats.openingsTitle,
            [
              for (final OpeningStat o in st.openings.take(5))
                line(
                  '${o.name} · ${s.stats.gamesCount(o.games)}',
                  s.stats.winRateOf(o.winRate),
                ),
            ],
          ),
        section(const ValueKey('performance-endings'), s.stats.endings, [
          for (final (GameEndReason r, int n) in st.endings)
            line(endReasonName(s, r), '$n'),
        ]),
        if (st.opponents.isNotEmpty)
          section(const ValueKey('performance-opponents'), s.stats.opponents, [
            for (final (String name, int? r, int n, int w, int l, int d)
                in st.opponents.take(5))
              line(
                r == null ? name : '$name ($r)',
                '${s.stats.gamesCount(n)} · ${s.stats.wdl(w, d, l)}',
              ),
          ]),
      ],
    );
  }
}
