import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/localization/online_strings.dart';
import '../../core/online/deep_links.dart';
import '../../core/online/online_models.dart';
import '../../core/online/online_service.dart';
import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/side_choice_picker.dart';
import '../../core/widgets/brutalist_dialogs.dart';
import '../../core/widgets/brutalist_icons.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chart_widgets.dart';
import 'incoming_inbox.dart';
import 'online_lobby_screen.dart';
import 'online_match_screen.dart';
import 'play_friend_screen.dart';

/// Friend code, friend requests, the friends list and challenges.
class FriendsScreen extends StatefulWidget {
  const FriendsScreen({
    super.key,
    this.timeControl,
    this.showFollowers = false,
  });

  /// Clock used for challenges; the player can change it per challenge.
  final TimeControl? timeControl;

  /// Opens on the list of people who follow the player.
  final bool showFollowers;

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final TextEditingController _code = TextEditingController();
  bool _busy = false;
  late bool _followersTab = widget.showFollowers;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  OnlineStrings get o => context.strings.online;

  void _toast(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  /// The player the search found, waiting for a tap on Follow.
  PlayerProfile? _found;

  Future<void> _search() async {
    final OnlineService svc = context.online;
    final String query = _code.text.trim();
    if (query.isEmpty || _busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _found = null;
    });
    try {
      final PlayerProfile? p = await svc.findPlayer(query);
      if (!mounted) return;
      if (p == null) {
        _toast(o.noPlayerFound);
      } else if (p.uid == svc.profile?.uid) {
        _toast(o.error('self'));
      } else {
        setState(() => _found = p);
      }
    } on OnlineException catch (e) {
      if (mounted) _toast(o.error(e.code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _follow(PlayerProfile p) async {
    setState(() => _busy = true);
    try {
      await context.online.follow(p);
      if (!mounted) return;
      _code.clear();
      setState(() => _found = null);
      _toast(o.nowFollowing(p.displayName));
    } on OnlineException catch (e) {
      if (mounted) _toast(o.error(e.code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Sends a link that opens the app and follows this player.
  Future<void> _shareMe(PlayerProfile me) async {
    final String link = DeepLinks.player(me.friendCode);
    final String text = o.shareProfileLink(me.displayName, link);
    if (await shareLink(link, text) || !mounted) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) _toast(o.linkCopied);
  }

  Future<void> _followBack(FriendInfo f) async {
    final OnlineService svc = context.online;
    setState(() => _busy = true);
    try {
      final PlayerProfile? pr = await svc.getProfile(f.uid);
      if (pr == null) throw const OnlineException('not-found');
      await svc.follow(pr);
      if (mounted) _toast(o.nowFollowing(pr.displayName));
    } on OnlineException catch (e) {
      if (mounted) _toast(o.error(e.code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _challenge(FriendInfo f) async {
    final ({TimeControl tc, bool rated, SideChoice side})? pick =
        await showChallengeDialog(
          context,
          initial: widget.timeControl ?? const TimeControl(10),
        );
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

  Future<void> _remove(FriendInfo f) async {
    final bool ok = await confirmBrutalist(
      context,
      title: o.removeFriend,
      message: f.name,
      confirmLabel: o.delete,
      glyph: BrutalGlyph.removeUser,
      danger: true,
    );
    if (!ok || !mounted) return;
    try {
      await context.online.removeFriend(f.uid);
    } on OnlineException catch (e) {
      if (mounted) _toast(o.error(e.code));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final OnlineService svc = context.online;

    final Widget body;
    if (!svc.isAvailable) {
      body = OnlineUnavailable(message: o.offlineMode);
    } else if (!svc.isSignedIn) {
      body = const SignInPrompt();
    } else {
      final PlayerProfile? me = svc.profile;
      body = ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          BrutalistCard(
            inverted: true,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        o.yourCode,
                        style: AppTypography.body(
                          size: 9.5,
                          weight: 700,
                          letterSpacing: 1,
                          color: p.invertedText.withValues(alpha: 0.7),
                        ),
                      ),
                      Text(
                        me?.friendCode ?? '······',
                        key: const ValueKey('my-friend-code'),
                        style: AppTypography.display(
                          size: 34,
                          letterSpacing: 4,
                          color: p.invertedText,
                        ),
                      ),
                      Text(
                        o.shareCodeHint,
                        style: AppTypography.body(
                          size: 10.5,
                          color: p.invertedText.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: o.codeCopied,
                  onPressed: me == null
                      ? null
                      : () async {
                          await Clipboard.setData(
                            ClipboardData(text: me.friendCode),
                          );
                          if (mounted) _toast(o.codeCopied);
                        },
                  icon: Icon(Icons.copy, color: p.invertedText),
                ),
                IconButton(
                  key: const ValueKey('share-my-link'),
                  tooltip: o.shareMyLink,
                  onPressed: me == null ? null : () => _shareMe(me),
                  icon: Icon(Icons.send, color: p.invertedText),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SectionLabel(o.addFriend),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: BrutalistTextField(
                  key: const ValueKey('friend-code-field'),
                  label: o.friendCodeLabel,
                  hint: o.findPlayerHint,
                  controller: _code,
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 116,
                child: BrutalistButton(
                  key: const ValueKey('add-friend'),
                  label: o.search,
                  showArrow: false,
                  onPressed: _busy ? null : _search,
                ),
              ),
            ],
          ),
          if (_found != null) ...[
            const SizedBox(height: 10),
            StreamBuilder<List<FriendInfo>>(
              stream: svc.watchFriends(),
              builder: (context, snap) {
                final PlayerProfile found = _found!;
                final bool following = (snap.data ?? const <FriendInfo>[]).any(
                  (FriendInfo f) => f.uid == found.uid,
                );
                return _FoundPlayer(
                  player: found,
                  following: following,
                  onFollow: _busy || following ? null : () => _follow(found),
                );
              },
            ),
          ],
          const SizedBox(height: 18),
          StreamBuilder<List<FriendRequest>>(
            stream: svc.watchFriendRequests(),
            builder: (context, snap) {
              final List<FriendRequest> reqs = snap.data ?? const [];
              if (reqs.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionLabel(o.requests),
                  const SizedBox(height: 8),
                  for (final FriendRequest r in reqs)
                    FriendRequestTile(request: r),
                  const SizedBox(height: 10),
                ],
              );
            },
          ),
          StreamBuilder<List<FriendInfo>>(
            stream: svc.watchFriends(),
            builder: (context, fSnap) {
              final List<FriendInfo> friends = fSnap.data ?? const [];
              return StreamBuilder<List<FriendInfo>>(
                stream: svc.watchFollowers(),
                builder: (context, rSnap) {
                  final List<FriendInfo> followers = rSnap.data ?? const [];
                  final Set<String> iFollow = {
                    for (final FriendInfo f in friends) f.uid,
                  };
                  final Set<String> followMe = {
                    for (final FriendInfo f in followers) f.uid,
                  };
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _TabButton(
                              key: const ValueKey('tab-following'),
                              label: '${o.followingTab} ${friends.length}',
                              selected: !_followersTab,
                              onTap: () =>
                                  setState(() => _followersTab = false),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _TabButton(
                              key: const ValueKey('tab-followers'),
                              label: '${o.followers} ${followers.length}',
                              selected: _followersTab,
                              onTap: () => setState(() => _followersTab = true),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (!_followersTab && friends.isEmpty)
                        Text(
                          o.noFriends,
                          style: AppTypography.body(
                            size: 12,
                            color: p.textSecondary,
                          ),
                        ),
                      if (_followersTab && followers.isEmpty)
                        Text(
                          o.noFollowers,
                          key: const ValueKey('no-followers'),
                          style: AppTypography.body(
                            size: 12,
                            color: p.textSecondary,
                          ),
                        ),
                      if (!_followersTab)
                        for (final FriendInfo f in friends)
                          _FriendTile(
                            friend: f,
                            followsMe: followMe.contains(f.uid),
                            onChallenge: () => _challenge(f),
                            onRemove: () => _remove(f),
                          ),
                      if (_followersTab)
                        for (final FriendInfo f in followers)
                          _FriendTile(
                            key: ValueKey('follower-${f.uid}'),
                            friend: f,
                            followsMe: true,
                            onChallenge: iFollow.contains(f.uid)
                                ? () => _challenge(f)
                                : null,
                            onFollowBack: iFollow.contains(f.uid) || _busy
                                ? null
                                : () => _followBack(f),
                          ),
                    ],
                  );
                },
              );
            },
          ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            BrutalistTopBar(title: o.friends),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

class _FriendTile extends StatelessWidget {
  const _FriendTile({
    super.key,
    required this.friend,
    this.followsMe = false,
    this.onChallenge,
    this.onRemove,
    this.onFollowBack,
  });

  final FriendInfo friend;
  final bool followsMe;
  final VoidCallback? onChallenge;
  final VoidCallback? onRemove;
  final VoidCallback? onFollowBack;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final o = context.strings.online;
    final OnlineService svc = context.online;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: BrutalistCard(
        padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
        child: FutureBuilder<PlayerProfile?>(
          future: svc.getProfile(friend.uid),
          builder: (context, snap) {
            final PlayerProfile? pr = snap.data;
            final bool online = pr?.isOnline(svc.serverNow()) ?? false;
            final String name = pr?.displayName ?? friend.name;
            return Row(
              children: [
                PlayerAvatar(
                  initials: name.isEmpty ? '?' : name[0].toUpperCase(),
                  size: 34,
                  online: online,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(
                          size: 13,
                          weight: 700,
                          color: p.textPrimary,
                        ),
                      ),
                      Text(
                        [
                          if (pr?.rating != null) '${pr!.rating}',
                          online ? o.online : o.offline,
                          if (followsMe && onRemove != null) o.followsYou,
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(
                          size: 11,
                          color: online ? p.positive : p.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onFollowBack != null)
                  TextButton(
                    key: ValueKey('follow-back-${friend.uid}'),
                    onPressed: onFollowBack,
                    child: Text(o.followBack),
                  )
                else if (onChallenge != null)
                  TextButton(
                    key: ValueKey('challenge-${friend.uid}'),
                    onPressed: onChallenge,
                    child: Text(o.challenge),
                  ),
                if (onRemove != null)
                  PopupMenuButton<int>(
                    onSelected: (_) => onRemove!(),
                    itemBuilder: (_) => [
                      PopupMenuItem<int>(value: 0, child: Text(o.removeFriend)),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// One half of the Following / Followers switch.
class _TabButton extends StatelessWidget {
  const _TabButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: selected ? p.invertedFill : p.surface,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
          decoration: BoxDecoration(
            border: Border.all(color: p.strongBorder, width: 1.5),
          ),
          child: Text(
            label.toUpperCase(),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.body(
              size: 11,
              weight: 700,
              letterSpacing: 0.6,
              color: selected ? p.invertedText : p.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Asks for the clock and rated/casual before sending a challenge.
Future<({TimeControl tc, bool rated, SideChoice side})?> showChallengeDialog(
  BuildContext context, {
  required TimeControl initial,
}) {
  final OnlineStrings o = context.strings.online;
  TimeControl tc = initial;
  bool rated = true;
  return showBrutalistDialog<({TimeControl tc, bool rated, SideChoice side})>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) {
        final p = ctx.palette;
        return BrutalistDialog(
          title: o.challenge,
          glyph: BrutalGlyph.swords,
          actions: [
            DialogAction(
              key: const ValueKey('dialog-cancel'),
              label: o.cancel,
              onPressed: () => Navigator.of(ctx).pop(),
            ),
            DialogAction(
              key: const ValueKey('send-challenge'),
              label: o.challenge,
              primary: true,
              onPressed: () => Navigator.of(ctx)
                  .pop((tc: tc, rated: rated, side: ctx.settings.sideChoice)),
            ),
          ],
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                o.timeControl,
                style: AppTypography.body(
                  size: 12,
                  weight: 600,
                  color: p.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final TimeControl t in TimeControl.presets)
                    Material(
                      color: t == tc ? p.invertedFill : p.surface,
                      child: InkWell(
                        onTap: () => setLocal(() => tc = t),
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 58),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: p.strongBorder,
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            t.key,
                            textAlign: TextAlign.center,
                            style: AppTypography.body(
                              size: 13,
                              weight: 700,
                              tabular: true,
                              color: t == tc ? p.invertedText : p.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      o.rated,
                      style: AppTypography.body(
                        size: 14,
                        weight: 600,
                        color: p.textPrimary,
                      ),
                    ),
                  ),
                  Switch(
                    value: rated,
                    activeThumbColor: p.invertedText,
                    activeTrackColor: p.invertedFill,
                    onChanged: (v) => setLocal(() => rated = v),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const SideChoicePicker(),
            ],
          ),
        );
      },
    ),
  );
}

class _FoundPlayer extends StatelessWidget {
  const _FoundPlayer({
    required this.player,
    required this.following,
    required this.onFollow,
  });

  final PlayerProfile player;
  final bool following;
  final VoidCallback? onFollow;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final o = context.strings.online;
    final String name = player.displayName;
    return BrutalistCard(
      key: ValueKey('found-${player.uid}'),
      padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
      child: Row(
        children: [
          PlayerAvatar(
            initials: name.isEmpty ? '?' : name[0].toUpperCase(),
            size: 34,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(
                    size: 13,
                    weight: 700,
                    color: p.textPrimary,
                  ),
                ),
                Text(
                  '${player.rating}',
                  style: AppTypography.body(size: 11, color: p.textSecondary),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 128,
            child: BrutalistButton(
              key: ValueKey('follow-${player.uid}'),
              label: following ? o.following : o.follow,
              showArrow: false,
              onPressed: onFollow,
            ),
          ),
        ],
      ),
    );
  }
}
