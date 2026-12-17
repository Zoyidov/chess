import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/app_runtime.dart';
import '../../core/localization/app_strings.dart';
import '../../core/localization/online_strings.dart';
import '../../core/localization/stats_strings.dart';
import '../../core/online/online_models.dart';
import '../../core/online/online_service.dart';
import '../../core/state/app_settings.dart';
import '../../core/stats/player_stats.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_dialogs.dart';
import '../../core/widgets/brutalist_icons.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chart_widgets.dart';
import '../../core/widgets/chess_artwork.dart';
import '../auth/auth_screens.dart';
import '../online/friends_screen.dart';
import '../online/online_history_screen.dart';
import '../online/play_friend_screen.dart';
import '../onboarding/splash_screen.dart';
import 'edit_name_sheet.dart';

/// Slide 10 — Screen 28: Profile with the player's real rating and stats.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final o = s.online;
    final settings = context.settings;
    final OnlineService svc = OnlineScope.of(context);
    final PlayerProfile? me = svc.profile;
    final PlayerStats st = PlayerStats.of(context);
    final OpeningStat? fav = st.favoriteOpening;
    final (int wg, int ww, _, _) = st.asSide(PieceSide.white);
    final (int bg, int bw, _, _) = st.asSide(PieceSide.black);
    final List<Achievement> badges = [
      ...st.achievements.where((a) => a.earned),
      ...st.achievements.where((a) => !a.earned),
    ].take(4).toList();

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
                      PlayerAvatar(initials: me?.initials ?? '?', size: 64),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    me?.displayName ?? o.guest,
                                    key: const ValueKey('profile-name'),
                                    style: AppTypography.body(
                                      size: 17,
                                      weight: 700,
                                      color: p.textPrimary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (me != null)
                                  IconButton(
                                    key: const ValueKey('edit-name'),
                                    visualDensity: VisualDensity.compact,
                                    tooltip: o.editName,
                                    onPressed: () =>
                                        showEditNameDialog(context, me),
                                    icon: Icon(
                                      Icons.edit_outlined,
                                      size: 16,
                                      color: p.textSecondary,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            if (me != null)
                              InkWell(
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const FriendsScreen(),
                                  ),
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  color: p.invertedFill,
                                  child: Text(
                                    '${o.yourCode}: ${me.friendCode}',
                                    style: AppTypography.body(
                                      size: 9.5,
                                      weight: 600,
                                      color: p.invertedText,
                                    ),
                                  ),
                                ),
                              )
                            else if (svc.isAvailable)
                              BrutalistButton(
                                key: const ValueKey('profile-sign-in'),
                                label: o.signIn,
                                height: 34,
                                showArrow: false,
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const SignInScreen(
                                      returnAfterSignIn: true,
                                    ),
                                  ),
                                ),
                              )
                            else
                              Text(
                                o.offlineMode,
                                style: AppTypography.body(
                                  size: 10,
                                  color: p.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                      SculptedChessPiece(
                        type: rankPiece(rankTier(me?.rating ?? 0)),
                        side: PieceSide.black,
                        size: 74,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // The account, out in the open: friends, playing a
                  // friend and signing out.
                  if (me != null) ...[
                    _AccountCard(me: me, user: svc.user),
                    const SizedBox(height: 12),
                  ],

                  // Dark RATING card
                  BrutalistCard(
                    inverted: true,
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              o.ratingLabel,
                              style: AppTypography.body(
                                size: 9,
                                color: p.heroTextSecondary,
                              ),
                            ),
                            Text(
                              me == null ? '—' : '${me.rating}',
                              key: const ValueKey('profile-rating'),
                              style: AppTypography.display(
                                size: 38,
                                color: p.heroTextPrimary,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              st.decided.isEmpty ? '—' : '${st.winRate}%',
                              style: AppTypography.display(
                                size: 28,
                                color: p.heroTextPrimary,
                              ),
                            ),
                            Text(
                              s.winRate,
                              style: AppTypography.body(
                                size: 9,
                                color: p.heroTextSecondary,
                              ),
                            ),
                          ],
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
                        _ProfileStat(
                          label: s.gamesCaps,
                          val: '${st.gamesPlayed}',
                          color: p.textPrimary,
                        ),
                        _ProfileStat(
                          label: s.winsTab,
                          val: '${st.wins}',
                          color: p.positive,
                        ),
                        _ProfileStat(
                          label: s.lossesTab,
                          val: '${st.losses}',
                          color: p.negative,
                        ),
                        _ProfileStat(
                          label: s.drawsTab,
                          val: '${st.draws}',
                          color: p.textPrimary,
                        ),
                      ],
                    ),
                  ),
                  if (st.games.isNotEmpty || me != null) ...[
                    const SizedBox(height: 10),
                    BrutalistButton(
                      key: const ValueKey('online-history'),
                      label: s.gameHistory,
                      outlined: true,
                      height: 40,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const OnlineHistoryScreen(),
                        ),
                      ),
                    ),
                  ],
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
                                s.stats.sidesTitle,
                                style: AppTypography.body(
                                  size: 9.5,
                                  weight: 700,
                                  color: p.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              _StyleBar(
                                label: s.stats.asWhite,
                                pct: wg == 0 ? 0 : ww / wg,
                              ),
                              _StyleBar(
                                label: s.stats.asBlack,
                                pct: bg == 0 ? 0 : bw / bg,
                              ),
                              Text(
                                s.stats.winRateOf(st.winRate),
                                style: AppTypography.body(
                                  size: 9.5,
                                  color: p.textSecondary,
                                ),
                              ),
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
                                fav?.name ?? s.stats.noOpening,
                                key: const ValueKey('profile-opening'),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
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
                                          fav == null ? '—' : '${fav.winRate}%',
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
                                          fav == null ? '—' : '${fav.games}',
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
                      children: [
                        for (final Achievement a in badges)
                          Expanded(
                            child: _MiniBadge(
                              icon: a.icon,
                              label: s.stats.achievementName(a.id),
                              unlocked: a.earned,
                            ),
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
          Text(val, style: AppTypography.display(size: 24, color: color)),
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
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(size: 10.5, color: p.textPrimary),
                ),
              ),
              const SizedBox(width: 6),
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
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.body(size: 8.5, color: p.heroTextSecondary),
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
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final List<Achievement> all = PlayerStats.of(context).achievements;
    final int earned = all.where((a) => a.earned).length;

    Widget category(int c, String title) {
      final List<Achievement> items = all
          .where((a) => a.category == c)
          .toList();
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: _AchievementCategory(
          title: title,
          count: '${items.where((a) => a.earned).length} / ${items.length}',
          items: [
            for (final Achievement a in items)
              (s.stats.achievementName(a.id), a.icon, a.earned),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            BrutalistTopBar(title: s.achievementsTitle, showBack: true),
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
                      '$earned / ${all.length}',
                      key: const ValueKey('achievements-total'),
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
                        widthFactor: all.isEmpty ? 0 : earned / all.length,
                        child: Container(color: p.invertedFill),
                      ),
                    ),
                    const SizedBox(height: 16),
                    category(0, s.stats.combat),
                    category(1, s.stats.puzzlesCategory),
                    category(2, s.stats.learningCategory),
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
              style: AppTypography.body(size: 10, color: p.textSecondary),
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

  static void _toast(BuildContext context, String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  static Future<void> _confirmDelete(
    BuildContext context,
    OnlineService svc,
  ) async {
    final OnlineStrings o = context.strings.online;
    final bool yes = await confirmBrutalist(
      context,
      title: o.deleteAccount,
      message: o.deleteAccountConfirm,
      confirmLabel: o.delete,
      glyph: BrutalGlyph.trash,
      danger: true,
      confirmKey: const ValueKey('confirm-delete'),
    );
    if (!yes || !context.mounted) return;
    try {
      await AppRuntime.push?.beforeSignOut();
      await svc.deleteAccount();
      if (!context.mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const SplashScreen()),
        (route) => false,
      );
    } on OnlineException catch (e) {
      if (context.mounted) _toast(context, o.error(e.code));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final o = s.online;
    final settings = context.settings;
    final OnlineService svc = OnlineScope.of(context);
    final PlayerProfile? me = svc.profile;
    final OnlineUser? user = svc.user;

    final List<({BoardThemeType type, String label})> themes = [
      (type: BoardThemeType.classic, label: s.classicTheme),
      (type: BoardThemeType.wood, label: s.woodTheme),
      (type: BoardThemeType.blue, label: s.blueTheme),
      (type: BoardThemeType.green, label: s.greenTheme),
      (type: BoardThemeType.marble, label: s.marbleTheme),
      (type: BoardThemeType.walnut, label: s.walnutTheme),
      (type: BoardThemeType.ocean, label: s.oceanTheme),
      (type: BoardThemeType.coral, label: s.coralTheme),
      (type: BoardThemeType.purple, label: s.purpleTheme),
      (type: BoardThemeType.night, label: s.nightTheme),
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
                    _SwitchRow(
                      key: const ValueKey('notifications-switch'),
                      icon: Icons.notifications_none,
                      label: s.notifications,
                      value: settings.notificationsEnabled,
                      onChanged: (v) {
                        settings.setNotificationsEnabled(v);
                        AppRuntime.push?.setEnabled(v);
                      },
                    ),
                    _SwitchRow(
                      icon: Icons.vibration,
                      label: s.vibration,
                      value: settings.vibration,
                      onChanged: settings.setVibration,
                    ),
                    _SwitchRow(
                      key: const ValueKey('move-quality-switch'),
                      icon: Icons.star_outline_rounded,
                      label: s.moveQualityIcons,
                      value: settings.showMoveQuality,
                      onChanged: settings.setShowMoveQuality,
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
                                    color: active
                                        ? p.invertedText
                                        : p.textPrimary,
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
                    _BoardThemePicker(themes: themes),
                    const SizedBox(height: 8),
                    const _PieceSetPicker(),
                    const SizedBox(height: 8),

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
                    if (me != null && user != null) ...[
                      Text(
                        user.email ?? user.phone ?? me.displayName,
                        style: AppTypography.body(
                          size: 11,
                          color: p.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (user.email != null)
                        _ActionRow(
                          icon: Icons.lock_outline,
                          label: s.changePassword,
                          onTap: () async {
                            try {
                              await svc.sendPasswordReset(user.email!);
                              if (context.mounted) _toast(context, o.resetSent);
                            } on OnlineException catch (e) {
                              if (context.mounted) {
                                _toast(context, o.error(e.code));
                              }
                            }
                          },
                        ),
                    ] else
                      _ActionRow(
                        key: const ValueKey('settings-sign-in'),
                        icon: Icons.login,
                        label: o.signIn,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                const SignInScreen(returnAfterSignIn: true),
                          ),
                        ),
                      ),
                    const SizedBox(height: 18),
                    FutureBuilder<PackageInfo>(
                      future: PackageInfo.fromPlatform(),
                      builder: (context, snap) => Text(
                        snap.hasData
                            ? s.stats.appVersion(
                                '${snap.data!.version} (${snap.data!.buildNumber})',
                              )
                            : '',
                        key: const ValueKey('app-version'),
                        textAlign: TextAlign.center,
                        style: AppTypography.body(
                          size: 9.5,
                          color: p.textMuted,
                        ),
                      ),
                    ),
                    // Kept small and out of the way, next to the version.
                    if (me != null && user != null)
                      Center(
                        child: TextButton(
                          key: const ValueKey('delete-account'),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(0, 28),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () => _confirmDelete(context, svc),
                          child: Text(
                            o.deleteAccount,
                            style: AppTypography.body(
                              size: 9.5,
                              color: p.negative.withValues(alpha: 0.8),
                            ),
                          ),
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

/// Board colours: one row, and the rest behind "View more".
class _BoardThemePicker extends StatefulWidget {
  const _BoardThemePicker({required this.themes});

  final List<({BoardThemeType type, String label})> themes;

  @override
  State<_BoardThemePicker> createState() => _BoardThemePickerState();
}

class _BoardThemePickerState extends State<_BoardThemePicker> {
  static const int _perRow = 4;
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;
    final List<({BoardThemeType type, String label})> all = widget.themes;
    List<({BoardThemeType type, String label})> shown = all;
    if (!_open && all.length > _perRow) {
      shown = all.take(_perRow).toList();
      // The chosen board stays in sight even when it is further down.
      final int at = all.indexWhere((t) => t.type == settings.boardTheme);
      if (at >= _perRow) shown[_perRow - 1] = all[at];
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
            if (all.length > _perRow)
              InkWell(
                key: const ValueKey('board-themes-more'),
                onTap: () => setState(() => _open = !_open),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _open ? s.viewLess : s.viewMore,
                        style: AppTypography.body(
                          size: 10.5,
                          weight: 600,
                          color: p.textPrimary,
                        ),
                      ),
                      Icon(
                        _open ? Icons.expand_less : Icons.expand_more,
                        size: 16,
                        color: p.textPrimary,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: Column(
            children: [
              for (int row = 0; row < shown.length; row += _perRow)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: List.generate(_perRow, (i) {
                      if (row + i >= shown.length) {
                        return const Expanded(child: SizedBox());
                      }
                      final t = shown[row + i];
                      final bool selected = settings.boardTheme == t.type;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: i == _perRow - 1 ? 0 : 8,
                          ),
                          child: BrutalistCard(
                            key: ValueKey<String>('board-theme-${t.type.name}'),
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
                    }),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Chooses how the pieces look: one row, the rest behind "View more".
class _PieceSetPicker extends StatefulWidget {
  const _PieceSetPicker();

  @override
  State<_PieceSetPicker> createState() => _PieceSetPickerState();
}

class _PieceSetPickerState extends State<_PieceSetPicker> {
  static const int _perRow = 4;
  bool _open = false;

  String _label(BuildContext context, PieceSetType set) => switch (set) {
    PieceSetType.classic => context.strings.classicTheme,
    PieceSetType.chessnut => 'Chessnut',
    PieceSetType.fantasy => 'Fantasy',
    PieceSetType.spatial => 'Spatial',
    PieceSetType.celtic => 'Celtic',
    PieceSetType.pixel => context.strings.pixelPieces,
  };

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;
    const List<PieceSetType> all = PieceSetType.values;
    List<PieceSetType> shown = all;
    if (!_open && all.length > _perRow) {
      shown = all.take(_perRow).toList();
      // The chosen set stays in sight even when it is further down.
      final int at = all.indexOf(settings.pieceSet);
      if (at >= _perRow) shown[_perRow - 1] = all[at];
    }
    final (Color light, Color dark) = settings.boardTheme.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              s.pieceSet,
              style: AppTypography.body(
                size: 10,
                weight: 700,
                letterSpacing: 0.9,
                color: p.textSecondary,
              ),
            ),
            InkWell(
              key: const ValueKey('piece-sets-more'),
              onTap: () => setState(() => _open = !_open),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _open ? s.viewLess : s.viewMore,
                      style: AppTypography.body(
                        size: 10.5,
                        weight: 600,
                        color: p.textPrimary,
                      ),
                    ),
                    Icon(
                      _open ? Icons.expand_less : Icons.expand_more,
                      size: 16,
                      color: p.textPrimary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: Column(
            children: [
              for (int row = 0; row < shown.length; row += _perRow)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: List.generate(_perRow, (i) {
                      if (row + i >= shown.length) {
                        return const Expanded(child: SizedBox());
                      }
                      final PieceSetType set = shown[row + i];
                      final bool selected = settings.pieceSet == set;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: i == _perRow - 1 ? 0 : 8,
                          ),
                          child: BrutalistCard(
                            key: ValueKey<String>('piece-set-${set.name}'),
                            strongBorder: selected,
                            padding: const EdgeInsets.all(6),
                            onTap: () => settings.setPieceSet(set),
                            child: Column(
                              children: [
                                Text(
                                  _label(context, set),
                                  style: AppTypography.body(
                                    size: 9.5,
                                    weight: selected ? 700 : 500,
                                    color: p.textPrimary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                // A preview in this set's own pictures, on
                                // the chosen board's colours.
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    ColoredBox(
                                      color: light,
                                      child: ChessPieceIcon(
                                        piece: const BoardPiece(
                                          ChessPieceType.knight,
                                          PieceSide.white,
                                        ),
                                        size: 28,
                                        pieceSet: set,
                                      ),
                                    ),
                                    ColoredBox(
                                      color: dark,
                                      child: ChessPieceIcon(
                                        piece: const BoardPiece(
                                          ChessPieceType.king,
                                          PieceSide.black,
                                        ),
                                        size: 28,
                                        pieceSet: set,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    super.key,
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

/// Who is signed in, with the account's everyday actions.
class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.me, required this.user});

  final PlayerProfile me;
  final OnlineUser? user;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final o = s.online;
    final OnlineService svc = OnlineScope.read(context);
    void open(Widget screen) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => screen));

    return BrutalistCard(
      key: const ValueKey('account-card'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  o.myAccount,
                  style: AppTypography.body(
                    size: 10,
                    weight: 700,
                    letterSpacing: 0.9,
                    color: p.textSecondary,
                  ),
                ),
              ),
              if ((user?.email ?? user?.phone) != null)
                Flexible(
                  child: Text(
                    user?.email ?? user?.phone ?? '',
                    key: const ValueKey('account-login'),
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(
                      size: 10.5,
                      color: p.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _AccountTile(
                key: const ValueKey('account-play-friend'),
                icon: Icons.people_alt,
                label: o.playFriendTitle,
                filled: true,
                onTap: () => open(const PlayFriendScreen()),
              ),
              const SizedBox(width: 8),
              _AccountTile(
                key: const ValueKey('account-friends'),
                icon: Icons.person_add_alt,
                label: o.friends,
                onTap: () => open(const FriendsScreen()),
              ),
              const SizedBox(width: 8),
              _AccountTile(
                key: const ValueKey('account-edit-name'),
                icon: Icons.edit_outlined,
                label: o.editName,
                onTap: () => showEditNameDialog(context, me),
              ),
              const SizedBox(width: 8),
              _AccountTile(
                key: const ValueKey('sign-out'),
                icon: Icons.logout,
                label: s.logOut,
                color: p.negative,
                onTap: () async {
                  final bool yes = await confirmBrutalist(
                    context,
                    title: o.logOutTitle,
                    message: o.logOutBody,
                    confirmLabel: s.logOut,
                    glyph: BrutalGlyph.leave,
                    danger: true,
                    dialogKey: const ValueKey('confirm-sign-out'),
                  );
                  if (!yes || !context.mounted) return;
                  await AppRuntime.push?.beforeSignOut();
                  await svc.signOut();
                  if (!context.mounted) return;
                  Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                    MaterialPageRoute<void>(
                      builder: (_) => const SignInScreen(),
                    ),
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final Color fg = filled ? p.invertedText : (color ?? p.textPrimary);
    return Expanded(
      child: Material(
        color: filled ? p.invertedFill : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 68,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              border: Border.all(color: filled ? p.invertedFill : p.border),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: fg),
                const SizedBox(height: 5),
                Text(
                  label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(
                    size: 9.5,
                    weight: 600,
                    height: 1.1,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final Color fg = p.textPrimary;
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
                  style: AppTypography.body(size: 13, weight: 500, color: fg),
                ),
              ),
              Icon(Icons.chevron_right, size: 18, color: p.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lets the player change the name other players see.
Future<void> showEditNameDialog(BuildContext context, PlayerProfile me) =>
    showEditNameSheet(context, me);
