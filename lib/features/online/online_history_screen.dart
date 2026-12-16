import 'package:flutter/material.dart';

import '../../core/localization/stats_strings.dart';
import '../../core/state/app_settings.dart';
import '../../core/stats/game_history.dart';
import '../../core/stats/game_record.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../match/match_setup_screens.dart';
import '../stats/stats_widgets.dart';

/// Every finished game on this device and online, newest first.
class OnlineHistoryScreen extends StatefulWidget {
  const OnlineHistoryScreen({super.key});

  @override
  State<OnlineHistoryScreen> createState() => _OnlineHistoryScreenState();
}

class _OnlineHistoryScreenState extends State<OnlineHistoryScreen> {
  bool _refreshed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_refreshed) return;
    _refreshed = true;
    GameHistoryScope.read(context)?.refreshOnline();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final GameHistory history = GameHistoryScope.of(context);
    final List<GameRecord> games = history.games;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            BrutalistTopBar(title: s.gameHistory, showBack: true),
            Expanded(
              child: RefreshIndicator(
                onRefresh: history.refreshOnline,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [
                    if (games.isEmpty && history.loadingOnline)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (games.isEmpty)
                      EmptyStateCard(
                        key: const ValueKey('history-empty'),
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
                      for (final GameRecord g in games) GameRecordTile(game: g),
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
