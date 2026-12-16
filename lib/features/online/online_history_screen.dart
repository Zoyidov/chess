import 'package:flutter/material.dart';

import '../../core/chess/chess_game.dart';
import '../../core/localization/online_strings.dart';
import '../../core/online/elo.dart';
import '../../core/online/online_models.dart';
import '../../core/online/online_service.dart';
import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../match/live_match_screens.dart';
import 'online_lobby_screen.dart';

/// The player's finished online games, newest first.
class OnlineHistoryScreen extends StatefulWidget {
  const OnlineHistoryScreen({super.key});

  @override
  State<OnlineHistoryScreen> createState() => _OnlineHistoryScreenState();
}

class _OnlineHistoryScreenState extends State<OnlineHistoryScreen> {
  Future<List<OnlineGameData>>? _games;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final OnlineService svc = OnlineScope.of(context);
    _games ??= svc.isSignedIn ? svc.recentGames() : null;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final o = context.strings.online;
    final OnlineService svc = OnlineScope.of(context);
    final String? myUid = svc.user?.uid;

    Widget body;
    if (myUid == null || _games == null) {
      body = OnlineUnavailable(message: o.signInNeeded);
    } else {
      body = FutureBuilder<List<OnlineGameData>>(
        future: _games,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final List<OnlineGameData> games = snap.data ?? const [];
          if (games.isEmpty) {
            return Center(
              child: Text(
                o.noHistory,
                style: AppTypography.body(size: 12, color: p.textSecondary),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            itemCount: games.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) =>
                _HistoryTile(game: games[i], myUid: myUid),
          );
        },
      );
    }

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            BrutalistTopBar(title: o.history, showBack: true),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.game, required this.myUid});

  final OnlineGameData game;
  final String myUid;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final o = s.online;
    final PlayerOutcome? outcome = game.outcomeFor(myUid);
    final int? delta = game.ratingChangeFor(myUid);
    final (String label, Color color) = switch (outcome) {
      PlayerOutcome.win => (o.win, p.positive),
      PlayerOutcome.loss => (o.loss, p.negative),
      PlayerOutcome.draw => (o.draw, p.textSecondary),
      null => (o.gameAborted, p.textSecondary),
    };
    final GameEndReason? reason = reasonFromCode(game.reason);
    final side = game.sideOf(myUid)!;
    final DateTime? when = game.finishedAt ?? game.createdAt;

    return BrutalistCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: game.moves.isEmpty
          ? null
          : () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => GameAnalysisScreen(game: game.replay().$1),
              ),
            ),
      child: Row(
        children: [
          Container(width: 4, height: 38, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${game.nameOf(side.opposite)} (${game.ratingOf(side.opposite)})',
                  style: AppTypography.body(
                    size: 12.5,
                    weight: 700,
                    color: p.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    game.timeControl.key,
                    if (reason != null) endReasonName(s, reason),
                    if (when != null)
                      '${when.day.toString().padLeft(2, '0')}.'
                          '${when.month.toString().padLeft(2, '0')}.${when.year}',
                  ].join(' · '),
                  style: AppTypography.body(size: 10, color: p.textSecondary),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                label,
                style: AppTypography.body(
                  size: 11,
                  weight: 700,
                  color: color,
                ),
              ),
              if (delta != null)
                Text(
                  o.ratingChange(delta),
                  style: AppTypography.body(
                    size: 10,
                    color: p.textSecondary,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
