import 'package:flutter/material.dart';

import '../../core/chess/piece.dart';
import '../../core/localization/app_strings.dart';
import '../../core/localization/stats_strings.dart';
import '../../core/online/elo.dart';
import '../../core/state/app_settings.dart';
import '../../core/stats/game_record.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chart_widgets.dart';
import '../match/live_match_screens.dart';

/// Initials for an avatar: two letters of a name, `AI` for the computer.
String initialsOf(String name, {GameKind? kind}) {
  if (kind == GameKind.ai) return 'AI';
  final List<String> words = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.isEmpty) return '?';
  if (words.length == 1) {
    final String w = words.first;
    return (w.length >= 2 ? w.substring(0, 2) : w).toUpperCase();
  }
  return (words[0][0] + words[1][0]).toUpperCase();
}

/// Label and colour for the player's result in [g].
(String, Color) resultLabel(BuildContext context, GameRecord g) {
  final p = context.palette;
  final AppStrings s = context.strings;
  return switch (g.myOutcome) {
    PlayerOutcome.win => (s.win, p.positive),
    PlayerOutcome.loss => (s.loss, p.negative),
    PlayerOutcome.draw => (s.draw, p.textSecondary),
    null => (
      switch (g.result.winner) {
        null => s.draw,
        PieceSide.white => s.stats.whiteWon,
        PieceSide.black => s.stats.blackWon,
      },
      p.textSecondary,
    ),
  };
}

String kindLabel(AppStrings s, GameKind k) => switch (k) {
  GameKind.ai => s.stats.vsAi,
  GameKind.local => s.stats.passAndPlay,
  GameKind.online => s.stats.online,
};

/// A finished game; tap to replay it in the analysis screen.
class GameRecordTile extends StatelessWidget {
  const GameRecordTile({super.key, required this.game});

  final GameRecord game;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final (String label, Color color) = resultLabel(context, game);
    final int? delta = game.ratingChange;
    final String sub = <String>[
      kindLabel(s, game.kind),
      if (game.opponentRating != null) '${game.opponentRating}',
      endReasonName(s, game.reason),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: BrutalistCard(
        key: ValueKey('game-${game.id}'),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => GameAnalysisScreen(game: game.replay()),
          ),
        ),
        child: Row(
          children: [
            PlayerAvatar(
              initials: initialsOf(game.opponentName, kind: game.kind),
              size: 36,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.opponentName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(
                      size: 13,
                      weight: 600,
                      color: p.textPrimary,
                    ),
                  ),
                  Text(
                    sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(
                      size: 10.5,
                      color: p.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  delta == null
                      ? label
                      : '$label ${delta >= 0 ? '+' : ''}$delta',
                  style: AppTypography.body(
                    size: 11,
                    weight: 700,
                    color: color,
                  ),
                ),
                Text(
                  s.stats.ago(game.playedAt, DateTime.now()),
                  style: AppTypography.body(size: 9.5, color: p.textSecondary),
                ),
              ],
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right, size: 18, color: p.textSecondary),
          ],
        ),
      ),
    );
  }
}

/// A plain message for a list with nothing in it yet.
class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    super.key,
    required this.message,
    this.icon = Icons.history,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return BrutalistCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(icon, size: 28, color: p.textSecondary),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.body(size: 12, color: p.textSecondary),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 12),
            BrutalistButton(
              label: actionLabel!,
              height: 40,
              showArrow: false,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}
