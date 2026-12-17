import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/app_runtime.dart';
import '../../core/state/app_settings.dart';
import '../../core/localization/online_strings.dart';
import '../../core/online/online_models.dart';
import '../../core/online/online_service.dart';
import '../../core/widgets/brutalist_dialogs.dart';
import '../../core/widgets/brutalist_icons.dart';
import '../auth/auth_screens.dart';
import 'online_match_screen.dart';

/// Sits above every screen. It tells the player when another device took
/// their account, and pops up each new game invite with Accept and Decline,
/// so a friend's challenge can be taken from anywhere in the app.
class AccountWatcher extends StatefulWidget {
  const AccountWatcher({super.key, required this.child});

  final Widget child;

  /// Invites older than this stay in the lobby only. Same as the lobby's
  /// incoming list, so an invite that is listed there also pops up.
  static const Duration fresh = Duration(hours: 1);

  @override
  State<AccountWatcher> createState() => _AccountWatcherState();
}

class _AccountWatcherState extends State<AccountWatcher>
    with WidgetsBindingObserver {
  OnlineService? _svc;
  String? _uid;
  StreamSubscription<List<OnlineGameData>>? _games;
  bool _showingElsewhere = false;
  bool _showingInvite = false;
  final List<OnlineGameData> _queue = <OnlineGameData>[];

  /// The player's games as last seen, to look again when the app comes back.
  List<OnlineGameData> _latest = const [];

  /// Invites closed without an answer: they come back the next time the
  /// app is opened, not while the player is still using it.
  final Set<String> _dismissed = <String>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    _dismissed.clear();
    _onGames(_latest);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final OnlineService svc = OnlineScope.read(context);
    if (!identical(svc, _svc)) {
      _svc?.removeListener(_onService);
      _svc = svc;
      svc.addListener(_onService);
      _onService();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _svc?.removeListener(_onService);
    _games?.cancel();
    super.dispose();
  }

  void _onService() {
    final OnlineService svc = _svc!;
    final String? uid = svc.isAvailable ? svc.user?.uid : null;
    if (uid != _uid) {
      _uid = uid;
      _games?.cancel();
      _games = null;
      _queue.clear();
      _latest = const [];
      _dismissed.clear();
      if (uid != null) {
        _games = svc.watchMyGames().listen(
          _onGames,
          onError: (Object e) => debugPrint('Invite watch failed: $e'),
        );
      }
    }
    if (svc.signedOutElsewhere && !_showingElsewhere) {
      _showingElsewhere = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _signedOut());
    }
  }

  void _onGames(List<OnlineGameData> games) {
    final String? uid = _uid;
    if (uid == null) return;
    _latest = games;
    final DateTime oldest = _svc!.serverNow().subtract(AccountWatcher.fresh);
    for (final OnlineGameData g in games) {
      if (!_waitsForMe(g, uid, oldest)) continue;
      if (_dismissed.contains(g.id)) continue;
      if (!AppRuntime.seenInvites.add(g.id)) continue;
      _queue.add(g);
    }
    // A tapped notification may be opening this very game: give it a moment.
    if (_queue.isNotEmpty) {
      Future<void>.delayed(const Duration(milliseconds: 600), _next);
    }
  }

  Future<void> _signedOut() async {
    final BuildContext? ctx = AppRuntime.navigatorKey.currentContext;
    final OnlineService svc = _svc!;
    if (ctx == null || !ctx.mounted) {
      _showingElsewhere = false;
      return;
    }
    final OnlineStrings o = ctx.strings.online;
    await showBrutalistDialog<void>(
      context: ctx,
      barrierDismissible: false,
      builder: (dctx) => BrutalistDialog(
        key: const ValueKey('signed-out-elsewhere'),
        title: o.signedOutElsewhereTitle,
        message: o.signedOutElsewhereBody,
        glyph: BrutalGlyph.leave,
        actions: [
          DialogAction(
            key: const ValueKey('signed-out-elsewhere-ok'),
            label: o.signIn,
            primary: true,
            onPressed: () => Navigator.of(dctx).pop(),
          ),
        ],
      ),
    );
    svc.acknowledgeSignedOutElsewhere();
    _showingElsewhere = false;
    final NavigatorState? nav = AppRuntime.navigatorKey.currentState;
    nav?.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const SignInScreen()),
      (route) => false,
    );
  }

  bool _waitsForMe(OnlineGameData g, String uid, DateTime oldest) =>
      g.status == OnlineGameStatus.pending &&
      g.invitee == uid &&
      (g.createdAt?.isAfter(oldest) ?? true);

  Future<void> _next() async {
    if (_showingInvite || _showingElsewhere || !mounted) return;
    final String? uid = _uid;
    if (_queue.isEmpty || uid == null) return;
    final BuildContext? ctx = AppRuntime.navigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) {
      // The app is still starting: try again once the screens are up.
      Future<void>.delayed(const Duration(milliseconds: 500), _next);
      return;
    }
    final OnlineGameData g = _queue.removeAt(0);
    // Already on that game's screen, which has its own buttons.
    if (AppRuntime.visibleGameId == g.id) return _next();
    // Answered, cancelled or taken on another screen meanwhile.
    final OnlineGameData now = _latest.firstWhere(
      (x) => x.id == g.id,
      orElse: () => g,
    );
    if (!_waitsForMe(
      now,
      uid,
      _svc!.serverNow().subtract(AccountWatcher.fresh),
    )) {
      return _next();
    }
    _showingInvite = true;
    final OnlineStrings o = ctx.strings.online;
    final String from = g.nameOf(g.sideOf(g.opponentOf(uid))!);
    final bool? accept = await showBrutalistDialog<bool>(
      context: ctx,
      builder: (dctx) => BrutalistDialog(
        key: ValueKey('invite-dialog-${g.id}'),
        title: o.challengeFrom(from),
        message: '${g.timeControl.key} · ${g.rated ? o.rated : o.casual}',
        glyph: BrutalGlyph.swords,
        actions: [
          DialogAction(
            key: const ValueKey('invite-decline'),
            label: o.decline,
            onPressed: () => Navigator.of(dctx).pop(false),
          ),
          DialogAction(
            key: const ValueKey('invite-accept'),
            label: o.accept,
            primary: true,
            onPressed: () => Navigator.of(dctx).pop(true),
          ),
        ],
      ),
    );
    _showingInvite = false;
    final OnlineService svc = _svc!;
    if (accept == null) {
      AppRuntime.seenInvites.remove(g.id);
      _dismissed.add(g.id);
    }
    if (accept != null) {
      try {
        if (accept) {
          await svc.acceptChallenge(g);
          AppRuntime.navigatorKey.currentState?.push(
            MaterialPageRoute<void>(
              builder: (_) => OnlineMatchScreen(gameId: g.id),
            ),
          );
        } else {
          await svc.declineChallenge(g);
        }
      } on OnlineException catch (e) {
        final BuildContext? c = AppRuntime.navigatorKey.currentContext;
        if (c != null && c.mounted) {
          ScaffoldMessenger.maybeOf(c)
              ?.showSnackBar(SnackBar(content: Text(o.error(e.code))));
        }
      }
    }
    if (mounted) await _next();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
