import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/localization/online_strings.dart';
import '../../core/online/online_models.dart';
import '../../core/online/online_service.dart';
import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import 'online_lobby_screen.dart';

/// The newest invite to a game, or else a friend request, waiting for this
/// player's answer. Takes no space when there is none. Shown on the main
/// tabs, so invites are seen without opening the lobby or push messages.
class IncomingInbox extends StatefulWidget {
  const IncomingInbox({super.key, this.padding = EdgeInsets.zero});

  final EdgeInsets padding;

  @override
  State<IncomingInbox> createState() => _IncomingInboxState();
}

class _IncomingInboxState extends State<IncomingInbox> {
  /// Older invites stay in the lobby only: the sender has likely left.
  static const Duration _fresh = Duration(hours: 1);

  String? _uid;
  StreamSubscription<List<OnlineGameData>>? _gamesSub;
  StreamSubscription<List<FriendRequest>>? _requestsSub;
  List<OnlineGameData> _invites = const <OnlineGameData>[];
  List<FriendRequest> _requests = const <FriendRequest>[];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final OnlineService svc = OnlineScope.of(context);
    final String? uid = svc.isAvailable ? svc.user?.uid : null;
    if (uid == _uid) return;
    _uid = uid;
    _gamesSub?.cancel();
    _requestsSub?.cancel();
    _gamesSub = null;
    _requestsSub = null;
    _invites = const <OnlineGameData>[];
    _requests = const <FriendRequest>[];
    if (uid == null) return;
    _gamesSub = svc.watchMyGames().listen((list) {
      if (!mounted) return;
      setState(
        () => _invites = [
          for (final OnlineGameData g in list)
            if (g.status == OnlineGameStatus.pending && g.invitee == uid) g,
        ],
      );
    }, onError: (Object e) => debugPrint('Invites stream failed: $e'));
    _requestsSub = svc.watchFriendRequests().listen((list) {
      if (mounted) setState(() => _requests = list);
    }, onError: (Object e) => debugPrint('Requests stream failed: $e'));
  }

  @override
  void dispose() {
    _gamesSub?.cancel();
    _requestsSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String? uid = _uid;
    if (uid == null) return const SizedBox.shrink();
    final DateTime oldest = OnlineScope.read(context)
        .serverNow()
        .subtract(_fresh);
    final List<OnlineGameData> invites = [
      for (final OnlineGameData g in _invites)
        if (g.createdAt?.isAfter(oldest) ?? true) g,
    ];
    invites.sort(
      (a, b) =>
          (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
    );
    final Widget child;
    if (invites.isNotEmpty) {
      child = ChallengeTile(
        key: ValueKey('inbox-${invites.first.id}'),
        game: invites.first,
        myUid: uid,
      );
    } else if (_requests.isNotEmpty) {
      child = FriendRequestTile(
        key: ValueKey('inbox-${_requests.first.id}'),
        request: _requests.first,
      );
    } else {
      return const SizedBox.shrink();
    }
    return Padding(padding: widget.padding, child: child);
  }
}

/// Someone wants to be friends: accept or decline.
class FriendRequestTile extends StatelessWidget {
  const FriendRequestTile({super.key, required this.request});

  final FriendRequest request;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final o = context.strings.online;
    final OnlineService svc = context.online;
    Future<void> answer(bool accept) async {
      // The tile goes away as soon as the request does.
      final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
      try {
        await svc.answerFriendRequest(request, accept);
      } on OnlineException catch (e) {
        if (messenger.mounted) {
          messenger.showSnackBar(SnackBar(content: Text(o.error(e.code))));
        }
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: BrutalistCard(
        padding: const EdgeInsets.fromLTRB(12, 10, 6, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              o.friendRequestFrom(request.fromName),
              style: AppTypography.body(
                size: 12.5,
                weight: 700,
                color: p.textPrimary,
              ),
            ),
            Wrap(
              alignment: WrapAlignment.end,
              children: [
                TextButton(
                  key: ValueKey('decline-friend-${request.from}'),
                  onPressed: () => answer(false),
                  child: Text(o.decline),
                ),
                TextButton(
                  key: ValueKey('accept-friend-${request.from}'),
                  onPressed: () => answer(true),
                  child: Text(o.accept),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
