import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/localization/online_strings.dart';
import '../../core/localization/stats_strings.dart';
import '../../core/online/online_models.dart';
import '../../core/online/online_service.dart';
import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_dialogs.dart';
import '../../core/widgets/brutalist_icons.dart';
import '../../core/widgets/brutalist_widgets.dart';
import 'friends_screen.dart';
import 'online_match_screen.dart';

/// The bell on the home screen: a red dot with the count of unread
/// notifications. [onSignedOut] runs when nobody is signed in.
class NotificationsBell extends StatelessWidget {
  const NotificationsBell({super.key, this.onSignedOut});

  final VoidCallback? onSignedOut;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final OnlineService svc = context.online;
    final bool signedIn = svc.isAvailable && svc.isSignedIn;
    Widget bell(int unread) => IconButton(
      key: const ValueKey('notifications-bell'),
      tooltip: context.strings.online.notifications,
      onPressed: signedIn
          ? () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const NotificationsScreen(),
              ),
            )
          : onSignedOut,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(Icons.notifications_none, size: 22, color: p.textPrimary),
          if (unread > 0)
            Positioned(
              right: -6,
              top: -5,
              child: Container(
                key: const ValueKey('notifications-badge'),
                constraints: const BoxConstraints(minWidth: 16),
                height: 16,
                padding: const EdgeInsets.symmetric(horizontal: 3),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: p.negative,
                  border: Border.all(color: p.background, width: 1.5),
                ),
                child: Text(
                  unread > 9 ? '9+' : '$unread',
                  style: AppTypography.body(
                    size: 9,
                    weight: 700,
                    color: AppColors.pureWhite,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    if (!signedIn) return bell(0);
    return StreamBuilder<List<AppNotice>>(
      stream: svc.watchNotifications(),
      builder: (context, snap) =>
          bell((snap.data ?? const []).where((n) => !n.read).length),
    );
  }
}

/// Everything the server pushed to this player: invites, moves left to
/// answer, results, new followers and friend requests.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  Stream<List<AppNotice>>? _stream;
  List<AppNotice> _shown = const [];

  /// Ids this screen marked read, so each is written once.
  final Set<String> _marked = {};

  OnlineStrings get o => context.strings.online;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stream ??= context.online.watchNotifications();
  }

  /// Marks what the player has now seen; the dots stay until the next
  /// visit so the new ones still stand out this time.
  void _markSeen(List<AppNotice> list) {
    final List<String> ids = [
      for (final AppNotice n in list)
        if (!n.read && _marked.add(n.id)) n.id,
    ];
    if (ids.isEmpty) return;
    unawaited(
      context.online.markNotificationsRead(ids).catchError((Object _) {}),
    );
  }

  Future<void> _clear() async {
    final bool yes = await confirmBrutalist(
      context,
      title: o.clearNotificationsTitle,
      message: o.clearNotificationsBody,
      confirmLabel: o.clearNotifications,
      glyph: BrutalGlyph.trash,
      danger: true,
      dialogKey: const ValueKey('confirm-clear-notifications'),
    );
    if (!yes || !mounted) return;
    try {
      await context.online.clearNotifications(_shown.map((n) => n.id));
    } on OnlineException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(o.error(e.code))));
      }
    }
  }

  void _open(AppNotice n) {
    final NavigatorState nav = Navigator.of(context);
    final Widget? to = switch (n.type) {
      'invite' ||
      'turn' ||
      'gameOver' when n.gameId != null => OnlineMatchScreen(gameId: n.gameId!),
      'follow' => const FriendsScreen(showFollowers: true),
      'friendRequest' || 'friendAccepted' => const FriendsScreen(),
      _ => null,
    };
    if (to != null) nav.push(MaterialPageRoute<void>(builder: (_) => to));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: StreamBuilder<List<AppNotice>>(
          stream: _stream,
          builder: (context, snap) {
            final List<AppNotice> list = snap.data ?? const [];
            _shown = list;
            if (list.isNotEmpty) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _markSeen(list);
              });
            }
            return Column(
              children: [
                BrutalistTopBar(
                  title: o.notifications.toUpperCase(),
                  trailing: list.isEmpty
                      ? const SizedBox(width: 34)
                      : TextButton(
                          key: const ValueKey('clear-notifications'),
                          onPressed: _clear,
                          child: Text(
                            o.clearNotifications,
                            style: AppTypography.body(
                              size: 12,
                              weight: 600,
                              color: p.textSecondary,
                            ),
                          ),
                        ),
                ),
                Expanded(
                  child: !snap.hasData
                      ? const Center(child: CircularProgressIndicator())
                      : list.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(32),
                          child: Center(
                            child: Text(
                              o.noNotifications,
                              key: const ValueKey('no-notifications'),
                              textAlign: TextAlign.center,
                              style: AppTypography.body(
                                size: 13,
                                color: p.textSecondary,
                              ),
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                          itemCount: list.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, i) {
                            final AppNotice n = list[i];
                            final ({String title, String body}) t = n.textIn(
                              s.locale.name,
                            );
                            return _NoticeTile(
                              key: ValueKey('notice-${n.id}'),
                              notice: n,
                              title: t.title,
                              body: t.body,
                              when: n.createdAt == null
                                  ? ''
                                  : s.stats.ago(n.createdAt!, DateTime.now()),
                              onTap: () => _open(n),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NoticeTile extends StatelessWidget {
  const _NoticeTile({
    super.key,
    required this.notice,
    required this.title,
    required this.body,
    required this.when,
    required this.onTap,
  });

  final AppNotice notice;
  final String title;
  final String body;
  final String when;
  final VoidCallback onTap;

  IconData get _icon => switch (notice.type) {
    'invite' => Icons.sports_esports_outlined,
    'turn' => Icons.timer_outlined,
    'gameOver' => Icons.emoji_events_outlined,
    'follow' => Icons.person_add_alt_1_outlined,
    'friendRequest' || 'friendAccepted' => Icons.group_outlined,
    _ => Icons.notifications_none,
  };

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: notice.read ? p.surface : p.surfaceSecondary,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            border: Border.all(
              color: notice.read ? p.border : p.strongBorder,
              width: notice.read ? 1 : 1.5,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(_icon, size: 22, color: p.textPrimary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.body(
                        size: 13,
                        weight: 700,
                        color: p.textPrimary,
                      ),
                    ),
                    if (body.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        body,
                        style: AppTypography.body(
                          size: 12,
                          color: p.textSecondary,
                        ),
                      ),
                    ],
                    if (when.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        when,
                        style: AppTypography.body(
                          size: 10.5,
                          color: p.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!notice.read)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 4, left: 6),
                  color: p.negative,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
