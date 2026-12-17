import 'package:flutter/material.dart';

import '../../core/localization/online_strings.dart';
import '../../core/chess/piece.dart';
import '../../core/online/online_models.dart';
import '../../core/online/online_service.dart';
import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../auth/auth_screens.dart';
import '../match/live_match_screens.dart';
import '../match/match_setup_screens.dart';
import 'friends_screen.dart';
import 'online_match_screen.dart';

/// Start of online play: pick a clock, find an opponent or challenge a
/// friend, and see games in progress and challenges.
class OnlineLobbyScreen extends StatefulWidget {
  const OnlineLobbyScreen({super.key, this.initialTimeControl});

  final TimeControl? initialTimeControl;

  @override
  State<OnlineLobbyScreen> createState() => _OnlineLobbyScreenState();
}

class _OnlineLobbyScreenState extends State<OnlineLobbyScreen> {
  late TimeControl _tc = widget.initialTimeControl ?? const TimeControl(10);

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final OnlineService svc = context.online;
    final OnlineStrings o = s.online;

    final Widget body;
    if (!svc.isAvailable) {
      body = OnlineUnavailable(message: o.offlineMode);
    } else if (!svc.isSignedIn) {
      body = const SignInPrompt();
    } else {
      body = ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          _ProfileStrip(profile: svc.profile),
          const SizedBox(height: 18),
          SectionLabel(o.timeControl),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final TimeControl tc in TimeControl.presets)
                ChoiceChip(
                  key: ValueKey('tc-${tc.key}'),
                  label: Text(tc.key),
                  selected: tc == _tc,
                  onSelected: (_) => setState(() => _tc = tc),
                ),
            ],
          ),
          const SizedBox(height: 16),
          BrutalistButton(
            key: const ValueKey('find-opponent'),
            label: o.findOpponent,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => MatchmakingScreen(timeControl: _tc),
              ),
            ),
          ),
          const SizedBox(height: 10),
          BrutalistButton(
            label: o.challengeFriend,
            outlined: true,
            trailingIcon: Icons.people_outline,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => FriendsScreen(timeControl: _tc),
              ),
            ),
          ),
          const SizedBox(height: 22),
          StreamBuilder<List<OnlineGameData>>(
            stream: svc.watchMyGames(),
            builder: (context, snap) {
              final List<OnlineGameData> games =
                  snap.data ?? const <OnlineGameData>[];
              final String me = svc.user!.uid;
              final List<OnlineGameData> pending = [
                for (final g in games)
                  if (g.status == OnlineGameStatus.pending) g,
              ];
              final List<OnlineGameData> active = [
                for (final g in games)
                  if (g.status == OnlineGameStatus.active) g,
              ];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (pending.isNotEmpty) ...[
                    SectionLabel(o.challenges),
                    const SizedBox(height: 8),
                    for (final g in pending) ChallengeTile(game: g, myUid: me),
                    const SizedBox(height: 16),
                  ],
                  SectionLabel(o.yourGames),
                  const SizedBox(height: 8),
                  if (active.isEmpty)
                    Text(
                      o.noGames,
                      style: AppTypography.body(
                        size: 12,
                        color: p.textSecondary,
                      ),
                    ),
                  for (final g in active) ActiveGameTile(game: g, myUid: me),
                ],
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
            BrutalistTopBar(title: o.onlinePlay),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: AppTypography.body(
      size: 10.5,
      weight: 700,
      letterSpacing: 1,
      color: context.palette.textSecondary,
    ),
  );
}

class _ProfileStrip extends StatelessWidget {
  const _ProfileStrip({required this.profile});

  final PlayerProfile? profile;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final o = context.strings.online;
    final PlayerProfile? pr = profile;
    return BrutalistCard(
      inverted: true,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pr?.displayName ?? '…',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.display(size: 26, color: p.invertedText),
                ),
                const SizedBox(height: 2),
                Text(
                  pr == null
                      ? ''
                      : '${pr.wins}W · ${pr.draws}D · ${pr.losses}L',
                  style: AppTypography.body(
                    size: 11,
                    color: p.invertedText.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                o.ratingLabel,
                style: AppTypography.body(
                  size: 9,
                  weight: 700,
                  color: p.invertedText.withValues(alpha: 0.7),
                ),
              ),
              Text(
                '${pr?.rating ?? '—'}',
                style: AppTypography.display(size: 34, color: p.invertedText),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// An open challenge: accept/decline it, or cancel your own.
class ChallengeTile extends StatelessWidget {
  const ChallengeTile({super.key, required this.game, required this.myUid});

  final OnlineGameData game;
  final String myUid;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final o = context.strings.online;
    final OnlineService svc = context.online;
    final bool incoming = game.invitee == myUid;
    final String other = game.nameOf(game.sideOf(game.opponentOf(myUid))!);
    Future<void> run(Future<void> Function() f, {bool open = false}) async {
      // Firestore shows our own write before the server confirms it, so this
      // tile may be gone by then: don't rely on its context afterwards.
      final NavigatorState nav = Navigator.of(context);
      final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
      try {
        await f();
        if (open && nav.mounted) {
          nav.push(
            MaterialPageRoute<void>(
              builder: (_) => OnlineMatchScreen(gameId: game.id),
            ),
          );
        }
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
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    incoming ? o.challengeFrom(other) : o.waitingFor(other),
                    style: AppTypography.body(
                      size: 12.5,
                      weight: 700,
                      color: p.textPrimary,
                    ),
                  ),
                  Text(
                    '${game.timeControl.key} · ${game.rated ? o.rated : o.casual}',
                    style: AppTypography.body(size: 11, color: p.textSecondary),
                  ),
                ],
              ),
            ),
            Wrap(
              alignment: WrapAlignment.end,
              children: [
                if (incoming) ...[
                  TextButton(
                    onPressed: () => run(() => svc.declineChallenge(game)),
                    child: Text(o.decline),
                  ),
                  TextButton(
                    key: ValueKey('accept-${game.id}'),
                    onPressed: () =>
                        run(() => svc.acceptChallenge(game), open: true),
                    child: Text(o.accept),
                  ),
                ] else
                  // Only the invited player can decline; the sender aborts.
                  TextButton(
                    key: ValueKey('cancel-${game.id}'),
                    onPressed: () => run(() => svc.abort(game)),
                    child: Text(o.cancel),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A game in progress; tap to go back to it.
class ActiveGameTile extends StatelessWidget {
  const ActiveGameTile({super.key, required this.game, required this.myUid});

  final OnlineGameData game;
  final String myUid;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final PieceSide opp = game.sideOf(myUid)!.opposite;
    final bool myTurn = game.uidToMove == myUid;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: BrutalistCard(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => OnlineMatchScreen(gameId: game.id),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              color: myTurn ? p.positive : p.border,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.online.vsPlayer(game.nameOf(opp), game.ratingOf(opp)),
                    style: AppTypography.body(
                      size: 12.5,
                      weight: 700,
                      color: p.textPrimary,
                    ),
                  ),
                  Text(
                    '${game.timeControl.key} · ${myTurn ? s.yourMove : s.online.opponentMove}',
                    style: AppTypography.body(size: 11, color: p.textSecondary),
                  ),
                ],
              ),
            ),
            Text(
              s.online.resume,
              style: AppTypography.body(
                size: 11,
                weight: 700,
                color: p.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown where an account is needed.
class SignInPrompt extends StatelessWidget {
  const SignInPrompt({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.lock_outline, size: 40, color: p.textPrimary),
            const SizedBox(height: 12),
            Text(
              s.online.signInNeeded,
              textAlign: TextAlign.center,
              style: AppTypography.body(
                size: 14,
                weight: 600,
                color: p.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            BrutalistButton(
              key: const ValueKey('sign-in-prompt'),
              label: s.signInTitle,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SignInScreen(returnAfterSignIn: true),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown when the server is not set up or unreachable.
class OnlineUnavailable extends StatelessWidget {
  const OnlineUnavailable({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.cloud_off_outlined, size: 40, color: p.textPrimary),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.body(size: 13, color: p.textPrimary),
            ),
            const SizedBox(height: 16),
            BrutalistButton(
              label: s.aiMatch,
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => const LiveMatchScreen(mode: GameModeType.ai),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
