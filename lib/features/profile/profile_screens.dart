import 'package:flutter/material.dart';

import '../../core/localization/app_strings.dart';
import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chart_widgets.dart';
import '../../core/widgets/chess_artwork.dart';
import '../onboarding/splash_screen.dart';

/// Slide 10 — Screen 28: Profile (`Daniel Kim`, `RAPID RATING 1460`, `PLAY STYLE`, `ACHIEVEMENTS`).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;

    return SafeArea(
      child: Column(
        children: [
          BrutalistTopBar(
            title: s.profileTitle,
            showBack: false,
            leftWidget: const SizedBox(width: 24),
            trailing: IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SettingsScreen(),
                  ),
                );
              },
              icon: Icon(Icons.settings_outlined, color: p.textPrimary),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const PlayerAvatar(initials: 'DK', size: 64),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Daniel Kim',
                              style: AppTypography.body(
                                size: 17,
                                weight: 700,
                                color: p.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              color: p.invertedFill,
                              child: Text(
                                '♛ ${s.proMember}',
                                style: AppTypography.body(
                                  size: 9.5,
                                  weight: 600,
                                  color: p.invertedText,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '🇰🇷 South Korea',
                              style: AppTypography.body(
                                size: 11,
                                color: p.textPrimary,
                              ),
                            ),
                            Text(
                              s.memberSince,
                              style: AppTypography.body(
                                size: 10,
                                color: p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SculptedChessPiece(
                        type: ChessPieceType.king,
                        side: PieceSide.black,
                        size: 74,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Dark RAPID RATING card
                  BrutalistCard(
                    inverted: true,
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.rapidRating,
                              style: AppTypography.body(
                                size: 9,
                                color: p.heroTextSecondary,
                              ),
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  '1460',
                                  style: AppTypography.display(
                                    size: 38,
                                    color: p.heroTextPrimary,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '↑ 24',
                                  style: AppTypography.body(
                                    size: 11,
                                    weight: 700,
                                    color: p.positive,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              s.bestRating,
                              style: AppTypography.body(
                                size: 9.5,
                                color: p.heroTextSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: SparklineChart(
                            values: const [1200, 1290, 1340, 1370, 1410, 1460],
                            lineColor: p.heroTextPrimary,
                            showGrid: true,
                            height: 62,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 4-column stats row
                  BrutalistCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        _ProfileStat(label: s.gamesCaps, val: '568', color: p.textPrimary),
                        _ProfileStat(label: s.winsTab, val: '312', color: p.positive),
                        _ProfileStat(label: s.lossesTab, val: '198', color: p.negative),
                        _ProfileStat(label: s.drawsTab, val: '58', color: p.textPrimary),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // PLAY STYLE + FAVORITE OPENING
                  Row(
                    children: [
                      Expanded(
                        child: BrutalistCard(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.playStyle,
                                style: AppTypography.body(
                                  size: 9.5,
                                  weight: 700,
                                  color: p.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              _StyleBar(label: s.aggressive, pct: 0.72),
                              _StyleBar(label: s.strategic, pct: 0.65),
                              _StyleBar(label: s.defensive, pct: 0.48),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: BrutalistCard(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.favoriteOpening,
                                style: AppTypography.body(
                                  size: 9.5,
                                  weight: 700,
                                  color: p.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                s.sicilianDefense,
                                style: AppTypography.body(
                                  size: 12.5,
                                  weight: 700,
                                  color: p.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          s.winRate,
                                          style: AppTypography.body(
                                            size: 8.5,
                                            color: p.textSecondary,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          '62%',
                                          style: AppTypography.display(
                                            size: 22,
                                            color: p.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          s.gamesCaps,
                                          style: AppTypography.body(
                                            size: 8.5,
                                            color: p.textSecondary,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          '128',
                                          style: AppTypography.display(
                                            size: 22,
                                            color: p.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              MiniChessBoard(
                                size: 46,
                                boardTheme: settings.boardTheme,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s.achievementsTitle,
                        style: AppTypography.body(
                          size: 10,
                          weight: 700,
                          letterSpacing: 0.8,
                          color: p.textPrimary,
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const AchievementsScreen(),
                            ),
                          );
                        },
                        child: Text(
                          s.viewAll,
                          style: AppTypography.body(
                            size: 10,
                            weight: 600,
                            color: p.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  BrutalistCard(
                    inverted: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 12,
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const AchievementsScreen(),
                        ),
                      );
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: const [
                        _MiniBadge(icon: Icons.emoji_events, label: 'First Win', unlocked: true),
                        _MiniBadge(icon: Icons.local_fire_department, label: '10 Streak', unlocked: true),
                        _MiniBadge(icon: Icons.extension, label: '100', unlocked: true),
                        _MiniBadge(icon: Icons.star_border, label: 'Rising Star', unlocked: false),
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

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({
    required this.label,
    required this.val,
    required this.color,
  });

  final String label;
  final String val;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: AppTypography.body(size: 8.5, color: p.textSecondary),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            val,
            style: AppTypography.display(size: 24, color: color),
          ),
        ],
      ),
    );
  }
}

class _StyleBar extends StatelessWidget {
  const _StyleBar({required this.label, required this.pct});
  final String label;
  final double pct;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: AppTypography.body(size: 10.5, color: p.textPrimary),
              ),
              Text(
                '${(pct * 100).round()}%',
                style: AppTypography.body(
                  size: 10,
                  weight: 700,
                  tabular: true,
                  color: p.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Container(
            height: 4,
            color: p.border,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: pct,
              child: Container(color: p.invertedFill),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  const _MiniBadge({
    required this.icon,
    required this.label,
    required this.unlocked,
  });

  final IconData icon;
  final String label;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            border: Border.all(
              color: unlocked ? p.gold : Colors.white24,
              width: 1.5,
            ),
          ),
          child: Icon(
            icon,
            size: 20,
            color: unlocked ? p.gold : Colors.white38,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTypography.body(
            size: 8.5,
            color: p.heroTextSecondary,
          ),
        ),
      ],
    );
  }
}

/// Slide 10 — Screen 29: Achievements (`TOTAL ACHIEVEMENTS 24 / 60`).
class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;

    final List<String> tabs = [s.badgesTab, s.titlesTab, s.milestonesTab];

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            BrutalistTopBar(title: s.achievementsTitle, showBack: true),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: p.border)),
              ),
              child: Row(
                children: List.generate(tabs.length, (i) {
                  final bool active = _tab == i;
                  return Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _tab = i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: active
                                  ? p.strongBorder
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                        ),
                        child: Text(
                          tabs[i],
                          textAlign: TextAlign.center,
                          style: AppTypography.body(
                            size: 10.5,
                            weight: active ? 700 : 500,
                            color: active ? p.textPrimary : p.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      s.totalAchievements,
                      style: AppTypography.body(
                        size: 10,
                        color: p.textSecondary,
                      ),
                    ),
                    Text(
                      '24 / 60',
                      style: AppTypography.display(
                        size: 32,
                        color: p.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 4,
                      color: p.border,
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: 24 / 60,
                        child: Container(color: p.invertedFill),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _AchievementCategory(
                      title: 'COMBAT',
                      count: '5 / 10',
                      items: const [
                        ('First Win', Icons.emoji_events, true),
                        ('Win Streak', Icons.local_fire_department, true),
                        ('Unstoppable', Icons.bolt, false),
                        ('Comeback Kid', Icons.shield, false),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _AchievementCategory(
                      title: 'PUZZLES',
                      count: '6 / 12',
                      items: const [
                        ('Puzzler', Icons.extension, true),
                        ('Puzzle Master', Icons.psychology, true),
                        ('Brainiac', Icons.lightbulb, false),
                        ('Endgame Expert', Icons.castle, false),
                      ],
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

class _AchievementCategory extends StatelessWidget {
  const _AchievementCategory({
    required this.title,
    required this.count,
    required this.items,
  });

  final String title;
  final String count;
  final List<(String, IconData, bool)> items;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: AppTypography.body(
                size: 10.5,
                weight: 700,
                color: p.textPrimary,
              ),
            ),
            Text(
              count,
              style: AppTypography.body(
                size: 10,
                color: p.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.72,
          ),
          itemCount: items.length,
          itemBuilder: (context, idx) {
            final (String name, IconData icon, bool earned) = items[idx];
            return BrutalistCard(
              padding: const EdgeInsets.all(6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    color: earned ? p.invertedFill : p.surfaceSecondary,
                    alignment: Alignment.center,
                    child: Icon(
                      icon,
                      size: 20,
                      color: earned ? p.gold : p.textMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    name,
                    textAlign: TextAlign.center,
                    style: AppTypography.body(
                      size: 8.5,
                      weight: 600,
                      color: p.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    earned ? s.earned : s.locked,
                    style: AppTypography.body(
                      size: 7.5,
                      weight: 600,
                      color: earned ? p.positive : p.textMuted,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Slide 10 — Screen 30: Settings (`PREFERENCES`, `LANGUAGE`, `BOARD THEME`, `ACCOUNT`).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;

    final List<({BoardThemeType type, String label})> themes = [
      (type: BoardThemeType.classic, label: s.classicTheme),
      (type: BoardThemeType.wood, label: s.woodTheme),
      (type: BoardThemeType.blue, label: s.blueTheme),
      (type: BoardThemeType.green, label: s.greenTheme),
    ];

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            BrutalistTopBar(title: s.settingsTitle, showBack: true),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      s.preferences,
                      style: AppTypography.body(
                        size: 10,
                        weight: 700,
                        letterSpacing: 0.9,
                        color: p.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _SwitchRow(
                      icon: Icons.dark_mode_outlined,
                      label: s.darkMode,
                      value: settings.isDarkMode,
                      onChanged: settings.setDarkMode,
                    ),
                    _SwitchRow(
                      icon: Icons.volume_up_outlined,
                      label: s.soundEffects,
                      value: settings.soundEffects,
                      onChanged: settings.setSoundEffects,
                    ),
                    _SwitchRow(
                      icon: Icons.music_note_outlined,
                      label: s.backgroundMusic,
                      value: settings.backgroundMusic,
                      onChanged: settings.setBackgroundMusic,
                    ),
                    _ActionRow(
                      icon: Icons.notifications_none,
                      label: s.notifications,
                      onTap: () {},
                    ),
                    _SwitchRow(
                      icon: Icons.vibration,
                      label: s.vibration,
                      value: settings.vibration,
                      onChanged: settings.setVibration,
                    ),
                    const SizedBox(height: 16),

                    // Trilingual Language Switcher (UZ / RU / EN)
                    Text(
                      s.languageLabel,
                      style: AppTypography.body(
                        size: 10,
                        weight: 700,
                        letterSpacing: 0.9,
                        color: p.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: AppLocale.values.map((loc) {
                        final bool active = settings.locale == loc;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: loc == AppLocale.en ? 0 : 8,
                            ),
                            child: InkWell(
                              onTap: () => settings.setLocale(loc),
                              child: Container(
                                height: 42,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: active ? p.invertedFill : p.surface,
                                  border: Border.all(
                                    color: active ? p.invertedFill : p.border,
                                  ),
                                ),
                                child: Text(
                                  '${loc.shortLabel} · ${loc.nativeName}',
                                  style: AppTypography.body(
                                    size: 11,
                                    weight: 600,
                                    color:
                                        active ? p.invertedText : p.textPrimary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // BOARD THEME Swatches
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          s.boardTheme,
                          style: AppTypography.body(
                            size: 10,
                            weight: 700,
                            letterSpacing: 0.9,
                            color: p.textSecondary,
                          ),
                        ),
                        Text(
                          s.viewMore,
                          style: AppTypography.body(
                            size: 10,
                            color: p.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: themes.map((t) {
                        final bool selected = settings.boardTheme == t.type;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: t.type == BoardThemeType.green ? 0 : 8,
                            ),
                            child: BrutalistCard(
                              strongBorder: selected,
                              padding: const EdgeInsets.all(6),
                              onTap: () => settings.setBoardTheme(t.type),
                              child: Column(
                                children: [
                                  Text(
                                    t.label,
                                    style: AppTypography.body(
                                      size: 9.5,
                                      weight: selected ? 700 : 500,
                                      color: p.textPrimary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  MiniChessBoard(
                                    size: 56,
                                    boardTheme: t.type,
                                    showPieces: true,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    Text(
                      s.account,
                      style: AppTypography.body(
                        size: 10,
                        weight: 700,
                        letterSpacing: 0.9,
                        color: p.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _ActionRow(
                      icon: Icons.person_outline,
                      label: s.editProfile,
                      onTap: () {},
                    ),
                    _ActionRow(
                      icon: Icons.lock_outline,
                      label: s.changePassword,
                      onTap: () {},
                    ),
                    _ActionRow(
                      icon: Icons.link,
                      label: s.linkedAccounts,
                      onTap: () {},
                    ),
                    _ActionRow(
                      icon: Icons.privacy_tip_outlined,
                      label: s.privacyPolicy,
                      onTap: () {},
                    ),
                    _ActionRow(
                      icon: Icons.logout,
                      label: s.logOut,
                      textColor: p.negative,
                      showChevron: false,
                      onTap: () {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute<void>(
                            builder: (_) => const SplashScreen(),
                          ),
                          (route) => false,
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    Text(
                      s.appVersion,
                      textAlign: TextAlign.center,
                      style: AppTypography.body(
                        size: 9.5,
                        color: p.textMuted,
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

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: p.surface,
        border: Border.all(color: p.border, width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, size: 19, color: p.textPrimary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: AppTypography.body(
                size: 13,
                weight: 500,
                color: p.textPrimary,
              ),
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeTrackColor: p.invertedFill,
            activeThumbColor: p.invertedText,
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.textColor,
    this.showChevron = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? textColor;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final Color fg = textColor ?? p.textPrimary;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: p.surface,
        border: Border.all(color: p.border, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          child: Row(
            children: [
              Icon(icon, size: 19, color: fg),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.body(
                    size: 13,
                    weight: 500,
                    color: fg,
                  ),
                ),
              ),
              if (showChevron)
                Icon(Icons.chevron_right, size: 18, color: p.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
