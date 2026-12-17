import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/localization/online_strings.dart';
import '../../core/online/deep_links.dart';
import '../../core/online/online_game_logic.dart';
import '../../core/online/online_models.dart';
import '../../core/online/online_service.dart';
import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/side_choice_picker.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/brutalist_dialogs.dart';
import '../match/live_match_screens.dart';
import 'friends_screen.dart';
import 'incoming_inbox.dart';
import 'online_lobby_screen.dart';
import 'online_match_screen.dart';

/// One place to play a friend: make a game and share its 4-letter code,
/// join a friend's game by code, call someone from the friends list, or
/// play on one phone.
class PlayFriendScreen extends StatefulWidget {
  const PlayFriendScreen({super.key, this.joinCode});

  /// A game or friend code from a link: it is filled in and used at once.
  final String? joinCode;

  @override
  State<PlayFriendScreen> createState() => _PlayFriendScreenState();
}

class _PlayFriendScreenState extends State<PlayFriendScreen> {
  final TextEditingController _join = TextEditingController();
  TimeControl _tc = const TimeControl(10);
  bool _rated = true;
  bool _busy = false;
  String? _code;
  String? _joinError;
  int _joinLength = 0;
  StreamSubscription<String?>? _roomSub;
  OnlineService? _svc;

  OnlineStrings get o => context.strings.online;

  @override
  void initState() {
    super.initState();
    final String? code = widget.joinCode;
    if (code != null) {
      _join.text = code;
      _joinLength = code.length;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && context.online.isSignedIn) unawaited(_joinGame());
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _svc = OnlineScope.read(context);
  }

  @override
  void dispose() {
    _roomSub?.cancel();
    final String? code = _code;
    if (code != null) _svc?.closeRoom(code);
    _join.dispose();
    super.dispose();
  }

  void _toast(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _create() async {
    if (_busy) return;
    final OnlineService svc = context.online;
    setState(() => _busy = true);
    try {
      final String code = await svc.createRoom(
        _tc,
        rated: _rated,
        side: context.settings.sideChoice,
      );
      if (!mounted) {
        unawaited(svc.closeRoom(code));
        return;
      }
      setState(() => _code = code);
      _roomSub = svc.watchRoom(code).listen((gameId) {
        if (gameId == null || !mounted) return;
        _roomSub?.cancel();
        _code = null;
        unawaited(svc.closeRoom(code));
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => OnlineMatchScreen(gameId: gameId),
          ),
        );
      });
    } on OnlineException catch (e) {
      if (mounted) _toast(o.error(e.code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _cancel() {
    final String? code = _code;
    final StreamSubscription<String?>? sub = _roomSub;
    _roomSub = null;
    setState(() => _code = null);
    unawaited(sub?.cancel());
    if (code != null) unawaited(context.online.closeRoom(code));
  }

  Future<void> _joinGame() async {
    final String code = normalizeRoomCode(_join.text);
    if (_busy) return;
    if (code.length == kFriendCodeLength) return _addFriend(code);
    if (code.length != kRoomCodeLength) {
      setState(() => _joinError = o.noGameWithCode);
      return;
    }
    final OnlineService svc = context.online;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _joinError = null;
    });
    try {
      final String gameId = await svc.joinRoom(code);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => OnlineMatchScreen(gameId: gameId),
        ),
      );
    } on OnlineException catch (e) {
      if (!mounted) return;
      setState(
        () => _joinError = e.code == 'not-found'
            ? o.noGameWithCode
            : o.error(e.code),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// A friend code typed here instead of a game code: follows that player,
  /// so the two can then challenge each other.
  Future<void> _addFriend(String code) async {
    final OnlineService svc = context.online;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _joinError = null;
    });
    try {
      final PlayerProfile? friend = await svc.findPlayerByCode(code);
      if (friend == null) throw const OnlineException('no-player');
      await svc.follow(friend);
      if (!mounted) return;
      _join.clear();
      _joinLength = 0;
      _toast(o.nowFollowing(friend.displayName));
    } on OnlineException catch (e) {
      if (!mounted) return;
      setState(
        () => _joinError = e.code == 'no-player'
            ? o.noPlayerWithCode
            : o.error(e.code),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copy(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (mounted) _toast(o.codeCopied);
  }

  /// Sends a link that opens the app on this game; without Telegram the
  /// link and code are copied instead.
  Future<void> _share(String code) async {
    final String link = DeepLinks.game(code);
    final bool opened = await shareLink(link, o.shareCodeText(code));
    if (opened || !mounted) return;
    await Clipboard.setData(ClipboardData(text: o.shareGameLink(code, link)));
    if (mounted) _toast(o.linkCopied);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final OnlineService svc = context.online;
    final String? code = _code;

    final List<Widget> online;
    if (!svc.isAvailable) {
      online = [OnlineUnavailable(message: o.offlineMode)];
    } else if (!svc.isSignedIn) {
      online = const [SignInPrompt()];
    } else if (code != null) {
      online = [_waiting(code)];
    } else {
      online = [
        const _FriendsCard(),
        const SizedBox(height: 12),
        _createCard(),
        const SizedBox(height: 12),
        _joinCard(),
      ];
    }

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            BrutalistTopBar(title: o.playFriendTitle, showBack: true),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                children: [
                  if (code == null) const IncomingInbox(),
                  ...online,
                  const SizedBox(height: 22),
                  SectionLabel(o.otherWays),
                  const SizedBox(height: 8),
                  if (svc.isSignedIn)
                    _WayRow(
                      key: const ValueKey('friends-list-way'),
                      icon: Icons.people_outline,
                      label: o.myFriendsList,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const FriendsScreen(),
                        ),
                      ),
                    ),
                  _WayRow(
                    key: const ValueKey('one-phone-way'),
                    icon: Icons.phone_iphone,
                    label: o.onePhone,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            const LiveMatchScreen(mode: GameModeType.friend),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _createCard() {
    final p = context.palette;
    return BrutalistCard(
      inverted: true,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            o.createGame,
            style: AppTypography.display(size: 22, color: p.heroTextPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            o.createGameDesc,
            style: AppTypography.body(size: 12, color: p.heroTextSecondary),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final TimeControl tc in TimeControl.presets)
                _TcChip(
                  key: ValueKey('room-tc-${tc.key}'),
                  label: tc.key,
                  selected: tc == _tc,
                  onTap: () => setState(() => _tc = tc),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  o.rated,
                  style: AppTypography.body(
                    size: 13,
                    weight: 600,
                    color: p.heroTextPrimary,
                  ),
                ),
              ),
              Switch(
                key: const ValueKey('room-rated'),
                value: _rated,
                activeThumbColor: p.heroBackground,
                activeTrackColor: p.heroTextPrimary,
                inactiveThumbColor: p.heroTextSecondary,
                inactiveTrackColor: p.heroBackground,
                onChanged: (v) => setState(() => _rated = v),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const SideChoicePicker(onHero: true),
          const SizedBox(height: 12),
          BrutalistButton(
            key: const ValueKey('create-room'),
            label: o.getCode,
            invertedOnDark: true,
            onPressed: _busy ? null : _create,
          ),
        ],
      ),
    );
  }

  Widget _joinCard() {
    final p = context.palette;
    return BrutalistCard(
      strongBorder: true,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            o.joinGame,
            style: AppTypography.display(size: 22, color: p.textPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            o.joinGameDesc,
            style: AppTypography.body(size: 12, color: p.textSecondary),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const ValueKey('join-code-field'),
                  controller: _join,
                  enabled: !_busy,
                  textAlign: TextAlign.center,
                  textCapitalization: TextCapitalization.characters,
                  autocorrect: false,
                  enableSuggestions: false,
                  inputFormatters: <TextInputFormatter>[
                    TextInputFormatter.withFunction((oldValue, newValue) {
                      final String t = normalizeRoomCode(newValue.text);
                      final String cut = t.length > kFriendCodeLength
                          ? t.substring(0, kFriendCodeLength)
                          : t;
                      return TextEditingValue(
                        text: cut,
                        selection: TextSelection.collapsed(offset: cut.length),
                      );
                    }),
                  ],
                  onChanged: (v) {
                    if (_joinError != null) setState(() => _joinError = null);
                    // Four letters typed (not deleted down to) open the game.
                    if (v.length == kRoomCodeLength && v.length > _joinLength) {
                      _joinGame();
                    }
                    _joinLength = v.length;
                  },
                  onSubmitted: (_) => _joinGame(),
                  style: AppTypography.display(
                    size: 28,
                    letterSpacing: 10,
                    color: p.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: '····',
                    errorText: _joinError == null ? null : '',
                    errorStyle: const TextStyle(height: 0, fontSize: 0),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 104,
                height: 58,
                child: BrutalistButton(
                  key: const ValueKey('join-room'),
                  label: o.join,
                  height: 58,
                  showArrow: false,
                  leadingWidget: _busy
                      ? SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: p.invertedText,
                          ),
                        )
                      : null,
                  onPressed: _busy ? null : _joinGame,
                ),
              ),
            ],
          ),
          if (_joinError != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.error_outline, size: 15, color: p.negative),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _joinError!,
                    key: const ValueKey('join-error'),
                    style: AppTypography.body(size: 12, color: p.negative),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _waiting(String code) {
    final p = context.palette;
    return BrutalistCard(
      inverted: true,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            o.gameCode,
            textAlign: TextAlign.center,
            style: AppTypography.body(
              size: 10.5,
              weight: 700,
              letterSpacing: 1,
              color: p.heroTextSecondary,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              code,
              key: const ValueKey('room-code'),
              style: AppTypography.display(
                size: 64,
                letterSpacing: 14,
                color: p.heroTextPrimary,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${o.timeControl}: ${_tc.key} · ${_rated ? o.rated : o.casual}',
            textAlign: TextAlign.center,
            style: AppTypography.body(size: 11, color: p.heroTextSecondary),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: BrutalistButton(
                  key: const ValueKey('copy-room-code'),
                  label: o.copyCode,
                  invertedOnDark: true,
                  showArrow: false,
                  trailingIcon: Icons.copy,
                  onPressed: () => _copy(code),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: BrutalistButton(
                  key: const ValueKey('share-room-code'),
                  label: o.shareCode,
                  invertedOnDark: true,
                  outlined: true,
                  showArrow: false,
                  trailingIcon: Icons.send,
                  onPressed: () => _share(code),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox.square(
                dimension: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: p.heroTextPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  o.waitingForFriend,
                  style: AppTypography.body(size: 12, color: p.heroTextPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextButton(
            key: const ValueKey('cancel-room'),
            onPressed: _cancel,
            child: Text(
              o.cancelGame,
              style: AppTypography.body(
                size: 12,
                weight: 600,
                color: p.heroTextSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Friends to challenge with one tap: the friend gets a notification and
/// opens the game from it, no code needed.
class _FriendsCard extends StatefulWidget {
  const _FriendsCard();

  @override
  State<_FriendsCard> createState() => _FriendsCardState();
}

class _FriendsCardState extends State<_FriendsCard> {
  Stream<List<FriendInfo>>? _friends;
  String? _uid;
  String? _sending;

  OnlineStrings get o => context.strings.online;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final OnlineService svc = OnlineScope.of(context);
    final String? uid = svc.user?.uid;
    if (uid != _uid) {
      _uid = uid;
      _friends = uid == null ? null : svc.watchFriends();
    }
  }

  Future<void> _challenge(FriendInfo f) async {
    final ({TimeControl tc, bool rated, SideChoice side})? pick =
        await showChallengeDialog(context, initial: const TimeControl(10));
    if (pick == null || !mounted) return;
    final NavigatorState nav = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = f.uid);
    try {
      final String id = await context.online.challenge(
        f.uid,
        pick.tc,
        rated: pick.rated,
        side: pick.side,
      );
      messenger.showSnackBar(SnackBar(content: Text(o.challengeSent)));
      nav.push(
        MaterialPageRoute<void>(builder: (_) => OnlineMatchScreen(gameId: id)),
      );
    } on OnlineException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(o.error(e.code))));
    } finally {
      if (mounted) setState(() => _sending = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return BrutalistCard(
      key: const ValueKey('friends-card'),
      strongBorder: true,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            o.challengeFriend,
            style: AppTypography.display(size: 22, color: p.textPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            o.callFriendDesc,
            style: AppTypography.body(size: 12, color: p.textSecondary),
          ),
          const SizedBox(height: 10),
          StreamBuilder<List<FriendInfo>>(
            stream: _friends,
            builder: (context, snap) {
              final List<FriendInfo> friends =
                  snap.data ?? const <FriendInfo>[];
              if (friends.isEmpty) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (snap.hasData)
                      Text(
                        o.noFriendsYet,
                        key: const ValueKey('no-friends-yet'),
                        style: AppTypography.body(
                          size: 12,
                          color: p.textSecondary,
                        ),
                      ),
                    const SizedBox(height: 8),
                    BrutalistButton(
                      key: const ValueKey('add-friend-from-play'),
                      label: o.addFriend,
                      outlined: true,
                      showArrow: false,
                      height: 42,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const FriendsScreen(),
                        ),
                      ),
                    ),
                  ],
                );
              }
              return BrutalistButton(
                key: const ValueKey('choose-friend'),
                label: '${o.chooseFriend} · ${o.friendsCount(friends.length)}',
                showArrow: true,
                height: 46,
                onPressed: _sending == null ? () => _pick(friends) : null,
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _pick(List<FriendInfo> friends) async {
    final FriendInfo? f = await showBrutalistSheet<FriendInfo>(
      context: context,
      builder: (_) => FriendPickerSheet(friends: friends),
    );
    if (f != null && mounted) await _challenge(f);
  }
}

/// Bottom sheet with every friend and a search box; it closes with the
/// friend the player picked.
class FriendPickerSheet extends StatefulWidget {
  const FriendPickerSheet({super.key, required this.friends});

  final List<FriendInfo> friends;

  @override
  State<FriendPickerSheet> createState() => _FriendPickerSheetState();
}

class _FriendPickerSheetState extends State<FriendPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final OnlineStrings o = context.strings.online;
    final String q = _query.trim().toLowerCase();
    final List<FriendInfo> shown = q.isEmpty
        ? widget.friends
        : widget.friends
              .where((f) => f.name.toLowerCase().contains(q))
              .toList();
    return BrutalistSheet(
      key: const ValueKey('friend-picker'),
      title: o.chooseFriend,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.friends.length > 5) ...[
            TextField(
              key: const ValueKey('friend-search'),
              onChanged: (v) => setState(() => _query = v),
              style: AppTypography.body(size: 13, color: p.textPrimary),
              decoration: InputDecoration(
                hintText: o.searchFriends,
                prefixIcon: Icon(
                  Icons.search,
                  size: 18,
                  color: p.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                o.noFriendMatches,
                key: const ValueKey('no-friend-matches'),
                textAlign: TextAlign.center,
                style: AppTypography.body(size: 12, color: p.textSecondary),
              ),
            ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final FriendInfo f in shown)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      children: [
                        Icon(
                          Icons.person_outline,
                          size: 18,
                          color: p.textPrimary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            f.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.body(
                              size: 13,
                              weight: 600,
                              color: p.textPrimary,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 118,
                          child: BrutalistButton(
                            key: ValueKey('call-friend-${f.uid}'),
                            label: o.challenge,
                            showArrow: false,
                            height: 36,
                            onPressed: () => Navigator.of(context).pop(f),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TcChip extends StatelessWidget {
  const _TcChip({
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
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? p.heroTextPrimary : Colors.transparent,
          border: Border.all(color: p.heroTextSecondary),
        ),
        child: Text(
          label,
          style: AppTypography.body(
            size: 12,
            weight: 700,
            color: selected ? p.heroBackground : p.heroTextPrimary,
          ),
        ),
      ),
    );
  }
}

class _WayRow extends StatelessWidget {
  const _WayRow({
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: BrutalistCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: p.textPrimary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: AppTypography.body(
                  size: 13,
                  weight: 600,
                  color: p.textPrimary,
                ),
              ),
            ),
            Icon(Icons.chevron_right, size: 18, color: p.textSecondary),
          ],
        ),
      ),
    );
  }
}

/// Opens Telegram's share page with [link] and [text]; false when nothing
/// could open it.
Future<bool> shareLink(String link, String text) {
  final Uri uri = Uri.https('t.me', '/share/url', <String, String>{
    'url': link,
    'text': text,
  });
  return launchUrl(
    uri,
    mode: LaunchMode.externalApplication,
  ).catchError((_) => false);
}
