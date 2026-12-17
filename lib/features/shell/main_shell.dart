import 'package:flutter/material.dart';

import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../analytics/analytics_screens.dart';
import '../home/home_hub_screens.dart';
import '../online/incoming_inbox.dart';
import '../profile/profile_screens.dart';
import '../puzzles/puzzle_screens.dart';
import '../social/social_screens.dart';

/// Main 5-tab application shell matching the Dribbble bottom navigation bar.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.settings;
    final p = context.palette;

    const List<Widget> tabs = [
      DashboardScreen(),
      PuzzleOfTheDayScreen(),
      AnalyticsScreen(),
      CommunityScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: p.background,
      body: Column(
        children: [
          Expanded(
            child: IndexedStack(index: settings.mainTabIndex, children: tabs),
          ),
          const IncomingInbox(padding: EdgeInsets.fromLTRB(12, 8, 12, 0)),
        ],
      ),
      bottomNavigationBar: BrutalistBottomNav(
        currentIndex: settings.mainTabIndex,
        onTap: settings.setMainTabIndex,
      ),
    );
  }
}
