import 'package:flutter/material.dart';

import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chart_widgets.dart';
import '../../core/widgets/chess_artwork.dart';
import '../match/live_match_screens.dart';

/// Slide 9 — Screen 27: Community (`FRIENDS ACTIVITY`, `CHALLENGE A FRIEND`, `LIVE MATCHES`).
class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;

    const List<({String name, String desc, String time, String init})> activity =
        [
      (
        name: 'Arjun Patel',
        desc: 'won a game against Lucas Smith',
        time: '2m ago',
        init: 'AP',
      ),
      (
        name: 'Daniel Kim',
        desc: 'is playing a live match',
        time: '5m ago',
        init: 'DK',
      ),
      (
        name: 'Mateo Garcia',
        desc: 'solved Daily Puzzle',
        time: '15m ago',
        init: 'MG',
      ),
      (
        name: 'Noah Williams',
        desc: 'reached 1500 rating',
        time: '25m ago',
        init: 'NW',
      ),
    ];

    const List<({String name, String elo, String init})> friends = [
      (name: 'Lucas Smith', elo: '1380', init: 'LS'),
      (name: 'Mateo Garcia', elo: '1500', init: 'MG'),
      (name: 'Ethan Brown', elo: '1425', init: 'EB'),
      (name: 'James Anderson', elo: '1280', init: 'JA'),
    ];

    return SafeArea(
      child: Column(
        children: [
          BrutalistTopBar(
            title: s.communityTitle,
            showBack: false,
            leftWidget: IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const LeaderboardScreen(),
                  ),
                );
              },
              icon: Icon(Icons.emoji_events_outlined, color: p.textPrimary),
            ),
            trailing: IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const TournamentDetailScreen(),
                  ),
                );
              },
              icon: Icon(Icons.person_add_alt_1_outlined, color: p.textPrimary),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: BrutalistButton(
                          label: s.leaderboard,
                          outlined: true,
                          height: 38,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const LeaderboardScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: BrutalistButton(
                          label: s.tournamentTitle,
                          outlined: true,
                          height: 38,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const TournamentDetailScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s.friendsActivity,
                        style: AppTypography.body(
                          size: 10,
                          weight: 700,
                          letterSpacing: 0.8,
                          color: p.textPrimary,
                        ),
                      ),
                      Text(
                        s.viewAll,
                        style: AppTypography.body(
                          size: 9.5,
                          weight: 600,
                          color: p.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...activity.map(
                    (a) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: BrutalistCard(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            PlayerAvatar(initials: a.init, size: 36, online: true),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    a.name,
                                    style: AppTypography.body(
                                      size: 12.5,
                                      weight: 700,
                                      color: p.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    a.desc,
                                    style: AppTypography.body(
                                      size: 10.5,
                                      color: p.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    a.time,
                                    style: AppTypography.body(
                                      size: 9,
                                      color: p.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            MiniChessBoard(
                              size: 40,
                              boardTheme: settings.boardTheme,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Text(
                    s.challengeAFriend,
                    style: AppTypography.body(
                      size: 10,
                      weight: 700,
                      letterSpacing: 0.8,
                      color: p.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 126,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: friends.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, idx) {
                        final f = friends[idx];
                        return SizedBox(
                          width: 96,
                          child: BrutalistCard(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                PlayerAvatar(
                                  initials: f.init,
                                  size: 36,
                                  online: true,
                                ),
                                Text(
                                  f.name,
                                  style: AppTypography.body(
                                    size: 10,
                                    weight: 600,
                                    color: p.textPrimary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  f.elo,
                                  style: AppTypography.body(
                                    size: 9.5,
                                    tabular: true,
                                    color: p.textSecondary,
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => const LiveMatchScreen(),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    width: double.infinity,
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 4),
                                    color: p.invertedFill,
                                    child: Text(
                                      s.challengeBtn,
                                      textAlign: TextAlign.center,
                                      style: AppTypography.body(
                                        size: 8.5,
                                        weight: 700,
                                        color: p.invertedText,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s.liveMatches,
                        style: AppTypography.body(
                          size: 10,
                          weight: 700,
                          letterSpacing: 0.8,
                          color: p.textPrimary,
                        ),
                      ),
                      Text(
                        s.viewAll,
                        style: AppTypography.body(
                          size: 9.5,
                          weight: 600,
                          color: p.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  BrutalistCard(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          color: p.invertedFill,
                          child: Text(
                            s.liveBadge,
                            style: AppTypography.body(
                              size: 9,
                              weight: 700,
                              color: p.invertedText,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const PlayerAvatar(initials: 'DK', size: 32),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'GM Daniel Kim',
                                    style: AppTypography.body(
                                      size: 11,
                                      weight: 600,
                                      color: p.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    '1450',
                                    style: AppTypography.body(
                                      size: 10,
                                      color: p.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              'VS',
                              style: AppTypography.display(
                                size: 20,
                                color: p.textPrimary,
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'GM Arjun Patel',
                                    style: AppTypography.body(
                                      size: 11,
                                      weight: 600,
                                      color: p.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    '1422',
                                    style: AppTypography.body(
                                      size: 10,
                                      color: p.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const PlayerAvatar(initials: 'AP', size: 32),
                          ],
                        ),
                        const SizedBox(height: 10),
                        BrutalistButton(
                          label: s.spectate,
                          height: 36,
                          showArrow: false,
                          trailingIcon: Icons.visibility_outlined,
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Slide 9 — Screen 25: Global Leaderboard.
class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  bool _global = true;
  int _period = 0;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;

    const List<({int rank, String name, String elo, String delta, String init})>
        players = [
      (rank: 1, name: 'GM Magnus Carlsen', elo: '2886', delta: '+12', init: 'MC'),
      (rank: 2, name: 'GM Hikaru Nakamura', elo: '2824', delta: '+8', init: 'HN'),
      (rank: 3, name: 'GM Fabiano Caruana', elo: '2801', delta: '+5', init: 'FC'),
      (rank: 4, name: 'GM Alireza Firouzja', elo: '2793', delta: '+2', init: 'AF'),
      (rank: 5, name: 'GM Ian Nepomniachtchi', elo: '2789', delta: '+11', init: 'IN'),
      (rank: 6, name: 'GM Ding Liren', elo: '2780', delta: '+3', init: 'DL'),
      (rank: 7, name: 'GM Anish Giri', elo: '2765', delta: '+4', init: 'AG'),
      (rank: 8, name: 'GM Levon Aronian', elo: '2756', delta: '+1', init: 'LA'),
    ];

    final List<String> periods = [s.weekly, s.monthly, s.allTime];

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            BrutalistTopBar(
              title: s.leaderboard,
              showBack: true,
              trailing: Icon(
                Icons.emoji_events_outlined,
                color: p.textPrimary,
                size: 20,
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.globalLeaderboard,
                              style: AppTypography.display(
                                size: 36,
                                height: 0.94,
                                color: p.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              s.globalLeaderboardSub,
                              style: AppTypography.body(
                                size: 11,
                                color: p.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                InkWell(
                                  onTap: () => setState(() => _global = true),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    color: _global ? p.invertedFill : p.surface,
                                    child: Text(
                                      s.globalScope,
                                      style: AppTypography.body(
                                        size: 9.5,
                                        weight: 700,
                                        color: _global
                                            ? p.invertedText
                                            : p.textPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                InkWell(
                                  onTap: () => setState(() => _global = false),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: !_global
                                          ? p.invertedFill
                                          : p.surface,
                                      border: Border.all(color: p.border),
                                    ),
                                    child: Text(
                                      s.countryScope,
                                      style: AppTypography.body(
                                        size: 9.5,
                                        weight: 700,
                                        color: !_global
                                            ? p.invertedText
                                            : p.textPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SculptedChessPiece(
                        type: ChessPieceType.king,
                        side: PieceSide.black,
                        size: 80,
                        withPlinth: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: List.generate(periods.length, (i) {
                      final bool active = _period == i;
                      return Expanded(
                        child: InkWell(
                          onTap: () => setState(() => _period = i),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            color: active ? p.invertedFill : p.surface,
                            child: Text(
                              periods[i],
                              textAlign: TextAlign.center,
                              style: AppTypography.body(
                                size: 9.5,
                                weight: 700,
                                color:
                                    active ? p.invertedText : p.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 10),
                  ...players.map((pl) {
                    final Color rankBg = switch (pl.rank) {
                      1 => p.gold,
                      2 => p.silver,
                      3 => p.bronze,
                      _ => p.surfaceSecondary,
                    };
                    final Color rankFg = pl.rank <= 3
                        ? AppColors.pureWhite
                        : p.textPrimary;

                    return Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: p.border, width: 1),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            color: rankBg,
                            alignment: Alignment.center,
                            child: Text(
                              '${pl.rank}',
                              style: AppTypography.body(
                                size: 11,
                                weight: 700,
                                color: rankFg,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          PlayerAvatar(initials: pl.init, size: 30),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              pl.name,
                              style: AppTypography.body(
                                size: 12,
                                weight: 600,
                                color: p.textPrimary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            pl.elo,
                            style: AppTypography.body(
                              size: 12,
                              weight: 700,
                              tabular: true,
                              color: p.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            pl.delta,
                            style: AppTypography.body(
                              size: 10.5,
                              weight: 600,
                              color: p.positive,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),

            // Sticky dark YOUR RANK 32 bar
            Container(
              color: p.heroBackground,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.yourRank,
                        style: AppTypography.body(
                          size: 8.5,
                          color: p.heroTextSecondary,
                        ),
                      ),
                      Text(
                        '32',
                        style: AppTypography.display(
                          size: 28,
                          color: p.heroTextPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  const PlayerAvatar(initials: 'Y', size: 34, inverted: true),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.you,
                          style: AppTypography.body(
                            size: 12.5,
                            weight: 700,
                            color: p.heroTextPrimary,
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              '2468',
                              style: AppTypography.body(
                                size: 11,
                                tabular: true,
                                color: p.heroTextPrimary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '↑ 6',
                              style: AppTypography.body(
                                size: 10.5,
                                weight: 700,
                                color: p.positive,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.bar_chart, color: p.heroTextPrimary),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Slide 9 — Screen 26: Tournament Detail (`CHAMPIONS CHESS CUP 2025`).
class TournamentDetailScreen extends StatelessWidget {
  const TournamentDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            BrutalistTopBar(
              title: s.tournamentTitle,
              showBack: true,
              trailing: Icon(Icons.share_outlined, color: p.textPrimary, size: 20),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BrutalistCard(
                      inverted: true,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.emoji_events,
                                size: 46,
                                color: p.gold,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: Colors.white54,
                                          ),
                                        ),
                                        child: Text(
                                          s.ongoing,
                                          style: AppTypography.body(
                                            size: 8.5,
                                            weight: 700,
                                            color: p.heroTextPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Text(
                                      'CHAMPIONS\nCHESS CUP 2025',
                                      style: AppTypography.display(
                                        size: 26,
                                        height: 0.96,
                                        color: p.heroTextPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 14,
                            runSpacing: 8,
                            children: [
                              _MetaCol(title: '32', sub: s.players.toUpperCase()),
                              _MetaCol(title: s.roundsSwiss, sub: 'SWISS'),
                              const _MetaCol(title: '15+10', sub: 'TIME CONTROL'),
                              const _MetaCol(title: 'JUN 1 - JUN 8', sub: 'DATES'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    BrutalistCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.prizePool.toUpperCase(),
                                  style: AppTypography.body(
                                    size: 9.5,
                                    color: p.textSecondary,
                                  ),
                                ),
                                Text(
                                  '\$50,000',
                                  style: AppTypography.display(
                                    size: 36,
                                    color: p.textPrimary,
                                  ),
                                ),
                                Text(
                                  s.totalPrize,
                                  style: AppTypography.body(
                                    size: 10.5,
                                    color: p.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              children: const [
                                _PrizeLine(place: '1st Place', amount: '\$20,000'),
                                _PrizeLine(place: '2nd Place', amount: '\$12,000'),
                                _PrizeLine(place: '3rd Place', amount: '\$8,000'),
                                _PrizeLine(place: '4th Place', amount: '\$5,000'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    BrutalistButton(
                      label: s.viewLiveGames,
                      trailingIcon: Icons.sensors,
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
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaCol extends StatelessWidget {
  const _MetaCol({required this.title, required this.sub});
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.body(
            size: 10,
            weight: 700,
            color: p.heroTextPrimary,
          ),
        ),
        Text(
          sub,
          style: AppTypography.body(
            size: 7.5,
            color: p.heroTextSecondary,
          ),
        ),
      ],
    );
  }
}

class _PrizeLine extends StatelessWidget {
  const _PrizeLine({required this.place, required this.amount});
  final String place;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              place,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body(size: 10.5, color: p.textSecondary),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            amount,
            style: AppTypography.body(
              size: 11,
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
