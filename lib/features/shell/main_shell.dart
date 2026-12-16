import 'package:flutter/material.dart';

import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../analytics/analytics_screens.dart';
import '../home/home_hub_screens.dart';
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
      body: IndexedStack(
        index: settings.mainTabIndex,
        children: tabs,
      ),
      bottomNavigationBar: BrutalistBottomNav(
        currentIndex: settings.mainTabIndex,
        onTap: settings.setMainTabIndex,
      ),
    );
  }
}
