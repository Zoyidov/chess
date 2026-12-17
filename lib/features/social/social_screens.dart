import 'package:flutter/material.dart';

import '../../core/localization/online_strings.dart';
import '../../core/online/online_models.dart';
import '../../core/online/online_service.dart';
import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chart_widgets.dart';
import '../../core/widgets/chess_artwork.dart';
import '../../core/localization/stats_strings.dart';
import '../../core/stats/game_history.dart';
import '../auth/auth_screens.dart';
import '../online/online_match_screen.dart';
import '../stats/stats_widgets.dart';
import '../online/friends_screen.dart';
import '../online/online_lobby_screen.dart';

/// Slide 9 — Screen 27: Community (`FRIENDS ACTIVITY`, `CHALLENGE A FRIEND`, `LIVE MATCHES`).
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  Future<List<PlayerProfile>>? _top;
  String? _topFor;

  void _toast(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _challenge(FriendInfo f) async {
    final OnlineStrings o = context.strings.online;
    final ({TimeControl tc, bool rated, SideChoice side})? pick =
        await showChallengeDialog(context, initial: const TimeControl(10));
    if (pick == null || !mounted) return;
    try {
      final String id = await context.online.challenge(
        f.uid,
        pick.tc,
        rated: pick.rated,
        side: pick.side,
      );
      if (!mounted) return;
      _toast(o.challengeSent);
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => OnlineMatchScreen(gameId: id)),
      );
    } on OnlineException catch (e) {
      if (mounted) _toast(o.error(e.code));
    }
  }

  void _open(Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final o = s.online;
    final OnlineService svc = OnlineScope.of(context);
    final String? uid = svc.user?.uid;
    final GameHistory history = GameHistoryScope.of(context);
    final List<OnlineGameData> active = uid == null
        ? const <OnlineGameData>[]
        : history.activeOnline
              .where((g) => g.isActive && g.sideOf(uid) != null)
              .toList();
    if (svc.isAvailable && _topFor != (uid ?? '')) {
      _topFor = uid ?? '';
      _top = svc.leaderboard(limit: 5);
    }

    Widget header(String text, {VoidCallback? onMore}) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            text,
            style: AppTypography.body(
              size: 10,
              weight: 700,
              letterSpacing: 0.8,
              color: p.textPrimary,
            ),
          ),
          if (onMore != null)
            InkWell(
              onTap: onMore,
              child: Text(
                s.viewAll,
                style: AppTypography.body(
                  size: 9.5,
                  weight: 600,
                  color: p.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );

    return SafeArea(
      child: Column(
        children: [
          BrutalistTopBar(
            title: s.communityTitle,
            showBack: false,
            leftWidget: IconButton(
              onPressed: () => _open(const LeaderboardScreen()),
              icon: Icon(Icons.emoji_events_outlined, color: p.textPrimary),
            ),
            trailing: IconButton(
              key: const ValueKey('community-friends'),
              onPressed: () => _open(const FriendsScreen()),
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
                          key: const ValueKey('community-online'),
                          label: o.onlinePlay,
                          height: 38,
                          showArrow: false,
                          onPressed: () => _open(const OnlineLobbyScreen()),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: BrutalistButton(
                          label: s.leaderboard,
                          outlined: true,
                          height: 38,
                          showArrow: false,
                          onPressed: () => _open(const LeaderboardScreen()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (!svc.isAvailable)
                    EmptyStateCard(
                      message: o.offlineMode,
                      icon: Icons.cloud_off_outlined,
                    )
                  else if (uid == null)
                    EmptyStateCard(
                      key: const ValueKey('community-sign-in'),
                      message: o.signInNeeded,
                      icon: Icons.lock_outline,
                      actionLabel: s.signInTitle,
                      onAction: () =>
                          _open(const SignInScreen(returnAfterSignIn: true)),
                    )
                  else ...[
                    if (active.isNotEmpty) ...[
                      header(s.stats.activeGames),
                      for (final OnlineGameData g in active)
                        ActiveGameTile(game: g, myUid: uid),
                      const SizedBox(height: 8),
                    ],
                    header(
                      s.challengeAFriend,
                      onMore: () => _open(const FriendsScreen()),
                    ),
                    StreamBuilder<List<FriendInfo>>(
                      stream: svc.watchFriends(),
                      builder: (context, snap) {
                        final List<FriendInfo> friends =
                            snap.data ?? const <FriendInfo>[];
                        if (friends.isEmpty) {
                          return EmptyStateCard(
                            key: const ValueKey('community-no-friends'),
                            message: o.noFriends,
                            icon: Icons.group_outlined,
                            actionLabel: o.addFriend,
                            onAction: () => _open(const FriendsScreen()),
                          );
                        }
                        return SizedBox(
                          height: 118,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: friends.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, i) {
                              final FriendInfo f = friends[i];
                              return SizedBox(
                                width: 100,
                                child: BrutalistCard(
                                  padding: const EdgeInsets.all(8),
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      PlayerAvatar(
                                        initials: initialsOf(f.name),
                                        size: 36,
                                      ),
                                      Text(
                                        f.name,
                                        style: AppTypography.body(
                                          size: 10,
                                          weight: 600,
                                          color: p.textPrimary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      InkWell(
                                        key: ValueKey(
                                          'community-challenge-${f.uid}',
                                        ),
                                        onTap: () => _challenge(f),
                                        child: Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 4,
                                          ),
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
                        );
                      },
                    ),
                  ],
                  if (svc.isAvailable) ...[
                    const SizedBox(height: 16),
                    header(
                      s.leaderboard,
                      onMore: () => _open(const LeaderboardScreen()),
                    ),
                    FutureBuilder<List<PlayerProfile>>(
                      future: _top,
                      builder: (context, snap) {
                        if (snap.connectionState != ConnectionState.done) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        final List<PlayerProfile> top =
                            snap.data ?? const <PlayerProfile>[];
                        if (top.isEmpty) {
                          return EmptyStateCard(
                            message: o.leaderboardEmpty,
                            icon: Icons.emoji_events_outlined,
                          );
                        }
                        return Column(
                          children: [
                            for (int i = 0; i < top.length; i++)
                              _LeaderRow(
                                rank: i + 1,
                                player: top[i],
                                isMe: top[i].uid == uid,
                              ),
                          ],
                        );
                      },
                    ),
                  ],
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
  Future<List<PlayerProfile>>? _board;
  OnlineService? _svc;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final OnlineService svc = OnlineScope.of(context);
    if (!identical(svc, _svc)) {
      _svc = svc;
      _board = svc.isAvailable ? svc.leaderboard() : null;
    }
  }

  Future<void> _refresh() async {
    final OnlineService? svc = _svc;
    if (svc == null || !svc.isAvailable) return;
    final Future<List<PlayerProfile>> f = svc.leaderboard();
    setState(() => _board = f);
    await f;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final o = s.online;
    final OnlineService svc = OnlineScope.of(context);
    final PlayerProfile? me = svc.profile;

    Widget body;
    if (!svc.isAvailable) {
      body = OnlineUnavailable(message: o.offlineMode);
    } else {
      body = FutureBuilder<List<PlayerProfile>>(
        future: _board,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: Text(
                o.error('unknown'),
                style: AppTypography.body(size: 12, color: p.textSecondary),
              ),
            );
          }
          final List<PlayerProfile> players = snap.data ?? const [];
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              key: const ValueKey('leaderboard-list'),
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
                if (players.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      o.leaderboardEmpty,
                      textAlign: TextAlign.center,
                      style: AppTypography.body(
                        size: 12,
                        color: p.textSecondary,
                      ),
                    ),
                  ),
                for (int i = 0; i < players.length; i++)
                  _LeaderRow(
                    rank: i + 1,
                    player: players[i],
                    isMe: players[i].uid == me?.uid,
                  ),
              ],
            ),
          );
        },
      );
    }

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
            Expanded(child: body),
            if (me != null)
              FutureBuilder<List<PlayerProfile>>(
                future: _board,
                builder: (context, snap) {
                  final int idx = (snap.data ?? const <PlayerProfile>[])
                      .indexWhere((pl) => pl.uid == me.uid);
                  return _MyRankBar(
                    profile: me,
                    rank: idx < 0 ? null : idx + 1,
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _LeaderRow extends StatelessWidget {
  const _LeaderRow({
    required this.rank,
    required this.player,
    required this.isMe,
  });

  final int rank;
  final PlayerProfile player;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final Color rankBg = switch (rank) {
      1 => p.gold,
      2 => p.silver,
      3 => p.bronze,
      _ => p.surfaceSecondary,
    };
    final Color rankFg = rank <= 3 ? AppColors.pureWhite : p.textPrimary;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
      decoration: BoxDecoration(
        color: isMe ? p.surfaceSecondary : null,
        border: Border(bottom: BorderSide(color: p.border, width: 1)),
      ),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            color: rankBg,
            alignment: Alignment.center,
            child: Text(
              '$rank',
              style: AppTypography.body(size: 11, weight: 700, color: rankFg),
            ),
          ),
          const SizedBox(width: 10),
          PlayerAvatar(initials: player.initials, size: 30),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isMe
                  ? '${player.displayName} (${context.strings.online.you})'
                  : player.displayName,
              style: AppTypography.body(
                size: 12,
                weight: isMe ? 700 : 600,
                color: p.textPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '${player.gamesPlayed} ${context.strings.online.games}',
            style: AppTypography.body(size: 10, color: p.textSecondary),
          ),
          const SizedBox(width: 10),
          Text(
            '${player.rating}',
            style: AppTypography.body(
              size: 12,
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

class _MyRankBar extends StatelessWidget {
  const _MyRankBar({required this.profile, required this.rank});

  final PlayerProfile profile;
  final int? rank;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    return Container(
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
                rank == null ? '—' : '$rank',
                style: AppTypography.display(
                  size: 28,
                  color: p.heroTextPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          PlayerAvatar(initials: profile.initials, size: 34, inverted: true),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.displayName,
                  style: AppTypography.body(
                    size: 12.5,
                    weight: 700,
                    color: p.heroTextPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${profile.rating}',
                  style: AppTypography.body(
                    size: 11,
                    tabular: true,
                    color: p.heroTextPrimary,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.bar_chart, color: p.heroTextPrimary),
        ],
      ),
    );
  }
}
