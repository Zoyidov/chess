import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_runtime.dart';
import '../../core/chess/chess_game.dart';
import '../../core/chess/move_quality.dart';
import '../../core/chess/premove.dart';
import '../../core/feedback/game_feedback.dart';
import '../../core/localization/app_strings.dart';
import '../../core/localization/online_strings.dart';
import '../../core/online/online_match_controller.dart';
import '../../core/online/online_game_logic.dart';
import '../../core/online/online_models.dart';
import '../../core/online/online_service.dart';
import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/appearance_pickers.dart';
import '../../core/widgets/brutalist_dialogs.dart';
import '../../core/widgets/brutalist_icons.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chess_artwork.dart';
import '../match/best_move_hint.dart';
import '../match/live_match_screens.dart';
import '../match/match_effects.dart';
import 'online_lobby_screen.dart';

/// A live game against another player on the server.
class OnlineMatchScreen extends StatefulWidget {
  const OnlineMatchScreen({super.key, required this.gameId, this.controller});

  final String gameId;

  /// Injected in tests.
  final OnlineMatchController? controller;

  @override
  State<OnlineMatchScreen> createState() => _OnlineMatchScreenState();
}

class _OnlineMatchScreenState extends State<OnlineMatchScreen> {
  OnlineMatchController? _controller;
  bool _owns = false;
  bool _resultShown = false;
  String? _shownError;
  final BestMoveHint _bestMove = BestMoveHint();
  final MoveQualityTracker _quality = MoveQualityTracker();

  @override
  void initState() {
    super.initState();
    _bestMove.addListener(_onHint);
    _quality.addListener(_onHint);
  }

  void _onHint() {
    if (mounted) setState(() {});
  }

  OnlineMatchController get c => _controller!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    final OnlineService svc = OnlineScope.read(context);
    _controller =
        widget.controller ??
        OnlineMatchController(
          service: svc,
          gameId: widget.gameId,
          myUid: svc.user?.uid ?? '',
        );
    _owns = widget.controller == null;
    c.addListener(_onChange);
    c.clockTick.addListener(_onClock);
    final AppSettingsController settings = context.settings;
    _feedback = GameFeedback(
      soundOn: () => settings.soundEffects,
      vibrationOn: () => settings.vibration,
    );
    AppRuntime.visibleGameId = widget.gameId;
  }

  @override
  void dispose() {
    AppRuntime.visibleGameId = null;
    c.removeListener(_onChange);
    c.clockTick.removeListener(_onClock);
    if (_owns) c.dispose();
    _bestMove
      ..removeListener(_onHint)
      ..dispose();
    _quality
      ..removeListener(_onHint)
      ..dispose();
    super.dispose();
  }

  late final GameFeedback _feedback;
  Premove? _lastPremove;

  void _onClock() {
    if (c.isMyTurn) _feedback.onClock(c.mySide, c.timeLeft(c.mySide));
  }

  OnlineStrings get o => context.strings.online;

  void _onChange() {
    if (!mounted) return;
    setState(() {});
    if (c.loaded && !c.missing) {
      _feedback.onGame(c.game, result: c.result);
      if (c.premove != _lastPremove) {
        _lastPremove = c.premove;
        if (_lastPremove != null) _feedback.onPremove();
      }
    }
    final String? err = c.error;
    if (err != null && err != _shownError) {
      _shownError = err;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(o.error(err))));
      c.clearError();
      _shownError = null;
    }
    final OnlineGameData? d = c.data;
    if (d != null &&
        d.status == OnlineGameStatus.finished &&
        !_resultShown &&
        // Wait for our rating update so the result shows the change.
        (!d.rated || d.ratingDoneFor(c.mySide) || c.myRatingChange != null)) {
      _resultShown = true;
      final GameResult? r = c.result;
      Future<void>.delayed(r == null ? Duration.zero : resultDelay(r), () {
        if (mounted) _openResult();
      });
    }
  }

  bool _opened = false;

  void _openResult() {
    final OnlineGameData? d = c.data;
    final GameResult? r = c.result;
    if (d == null || r == null) return;
    if (_opened) return;
    _opened = true;
    closeRoutesAbove(context);
    final AppStrings s = context.strings;
    final PieceSide opp = c.opponentSide;
    final TimeControl tc = d.timeControl;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => MatchFinishedScreen(
          summary: MatchSummary(
            result: r,
            game: c.game,
            mode: GameModeType.online,
            aiLevel: AiDifficultyLevel.medium,
            whiteName: d.whiteName,
            blackName: d.blackName,
            whiteTimeLeft: c.timeLeft(PieceSide.white),
            blackTimeLeft: c.timeLeft(PieceSide.black),
            humanSide: c.mySide,
            ratingChange: c.myRatingChange,
            caption: s.online.vsPlayer(d.nameOf(opp), d.ratingOf(opp)),
            playAgainBuilder: () => OnlineLobbyScreen(initialTimeControl: tc),
          ),
        ),
      ),
    );
  }

  Future<void> _resign() async {
    final AppStrings s = context.strings;
    final bool abort = c.canAbort;
    final bool yes = await confirmBrutalist(
      context,
      title: abort ? o.abortGame : s.resign,
      message: abort ? null : s.resignConfirm,
      confirmLabel: abort ? o.abortGame : s.resign,
      glyph: BrutalGlyph.flag,
      danger: true,
    );
    if (yes && mounted) unawaited(c.resign());
  }

  Future<void> _offerDraw() async {
    await c.offerDraw();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(o.drawOfferSent)));
  }

  void _showMenu() {
    final AppStrings s = context.strings;
    showActionSheet(
      context,
      title: s.gameMenu,
      actions: [
        SheetAction(BrutalGlyph.flip, s.flipBoard, c.flipBoard),
        SheetAction(BrutalGlyph.moves, s.moveHistory, _showMoves),
        SheetAction(
          BrutalGlyph.board,
          s.boardLook,
          () => showAppearanceSheet(context),
          key: const ValueKey('menu-board-look'),
        ),
        if (c.isActive && !c.canAbort && !c.myDrawOfferPending)
          SheetAction(BrutalGlyph.draw, s.offerDraw, _offerDraw),
        if (c.isActive)
          SheetAction(
            BrutalGlyph.flag,
            c.canAbort ? o.abortGame : s.resign,
            _resign,
            danger: true,
          ),
      ],
    );
  }

  void _showMoves() => showMovesSheet(context, c.game);

  Future<void> _leave() async {
    if (c.isActive &&
        !await confirmBrutalist(
          context,
          title: o.leaveGameTitle,
          message: o.leaveGameBody,
          confirmLabel: o.leave,
          cancelLabel: o.stay,
          glyph: BrutalGlyph.leave,
        )) {
      return;
    }
    // Not maybePop: PopScope blocks that while the game runs, which would ask
    // again and never leave.
    if (mounted) Navigator.of(context).pop();
  }

  String _status(AppStrings s) {
    final OnlineGameData? d = c.data;
    if (c.missing) return o.gameMissing;
    if (d == null) return '…';
    if (c.corrupt) return o.badMoveFromServer;
    switch (d.status) {
      case OnlineGameStatus.pending:
        if (d.invitee == c.myUid) {
          return o.challengeFrom(d.nameOf(d.sideOf(d.opponentOf(c.myUid))!));
        }
        return o.waitingAccept;
      case OnlineGameStatus.aborted:
        return o.gameAborted;
      case OnlineGameStatus.declined:
        return o.challengeDeclined;
      case OnlineGameStatus.finished:
        final GameResult? r = c.result;
        if (r == null) return s.gameOver;
        final String who = r.isDraw
            ? s.draw
            : '${d.nameOf(r.winner!)} ${s.winsRight}';
        return '${s.gameOver} · $who · ${endReasonName(s, r.reason)}';
      case OnlineGameStatus.active:
        if (c.sending) return o.sendingMove;
        final Premove? pre = c.premove;
        if (pre != null) {
          return s.premoveSet(squareName(pre.from), squareName(pre.to));
        }
        final String turn = c.turn == c.mySide ? s.yourMove : o.opponentMove;
        return c.checkSquare != null ? '${s.checkLabel} $turn' : turn;
    }
  }

  bool _answering = false;

  /// Accept or decline the invite this screen was opened for.
  Future<void> _answerInvite(bool accept) async {
    final OnlineGameData? d = c.data;
    if (d == null || _answering) return;
    setState(() => _answering = true);
    final OnlineService svc = OnlineScope.read(context);
    try {
      if (accept) {
        await svc.acceptChallenge(d);
      } else {
        await svc.declineChallenge(d);
        if (mounted) Navigator.of(context).pop();
      }
    } on OnlineException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(o.error(e.code))));
      }
    } finally {
      if (mounted) setState(() => _answering = false);
    }
  }

  Widget _inviteBanner(BuildContext context) {
    final OnlineGameData d = c.data!;
    return BrutalistCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${d.timeControl.key} · ${d.rated ? o.rated : o.casual}',
            textAlign: TextAlign.center,
            style: AppTypography.body(
              size: 12,
              weight: 700,
              color: context.palette.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: BrutalistButton(
                  key: const ValueKey('match-invite-decline'),
                  label: o.decline,
                  outlined: true,
                  showArrow: false,
                  onPressed: _answering ? null : () => _answerInvite(false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BrutalistButton(
                  key: const ValueKey('match-invite-accept'),
                  label: o.accept,
                  showArrow: false,
                  onPressed: _answering ? null : () => _answerInvite(true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _drawBanner(BuildContext context) {
    final p = context.palette;
    return BrutalistCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              o.drawOffered,
              style: AppTypography.body(
                size: 12.5,
                weight: 700,
                color: p.textPrimary,
              ),
            ),
          ),
          TextButton(
            key: const ValueKey('draw-decline'),
            onPressed: () => c.answerDraw(false),
            child: Text(o.decline),
          ),
          TextButton(
            key: const ValueKey('draw-accept'),
            onPressed: () => c.answerDraw(true),
            child: Text(o.accept),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;
    final PieceSide bottom = c.bottomSide;
    final PieceSide top = bottom.opposite;
    // Unrated: only the account the server marks for it. Rated: both players
    // or neither, and both are told (see [OnlineGameData.help]), so the
    // ladder stays fair.
    final bool rated = c.data?.rated ?? true;
    final bool help = rated && (c.data?.help ?? false);
    final bool bestMoveAllowed =
        (rated ? help : OnlineScope.of(context).canSeeBestMove) &&
        c.isMyTurn &&
        c.pendingPromotion == null;

    Widget bar(PieceSide side) => ValueListenableBuilder<int>(
      valueListenable: c.clockTick,
      builder: (context, _, _) {
        final String name = c.nameOf(side);
        return PlayerClockBar(
          name: side == c.mySide ? '$name (${o.you})' : name,
          elo: c.data == null ? '' : '${c.ratingOf(side)}',
          initials: name.isEmpty ? '?' : name.substring(0, 1).toUpperCase(),
          clock: formatClock(c.timeLeft(side)),
          clockInverted: c.isActive && c.turn == side,
          low: c.isActive && c.timeLeft(side) <= GameFeedback.lowTime,
          activeDot: c.isActive && c.turn == side,
        );
      },
    );

    return PopScope(
      canPop: !c.isActive,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        backgroundColor: p.background,
        body: SafeArea(
          child: Column(
            children: [
              BrutalistTopBar(
                title: s.online.onlinePlay,
                darkBar: true,
                showDivider: false,
                onBack: _leave,
                trailing: IconButton(
                  onPressed: _showMenu,
                  icon: const BrutalIcon(
                    BrutalGlyph.more,
                    color: AppColors.pureWhite,
                    size: 20,
                  ),
                ),
              ),
              Expanded(
                child: !c.loaded
                    ? const Center(child: CircularProgressIndicator())
                    : SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(4, 12, 4, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              child: bar(top),
                            ),
                            const SizedBox(height: 10),
                            BoardStage(
                              stamp: c.result == null
                                  ? null
                                  : endReasonName(s, c.result!.reason),
                              board: ChessBoardWidget(
                                key: const ValueKey('online-board'),
                                board: c.board,
                                boardTheme: settings.boardTheme,
                                selectedSquare: c.selected,
                                legalTargets: c.legalTargets,
                                lastMoveFrom: c.lastFrom,
                                lastMoveTo: c.lastTo,
                                // In a rated game the grades would hint at
                                // the opponent's mistakes, so they wait for
                                // the end of the game.
                                lastMoveQuality:
                                    settings.showMoveQuality &&
                                        (!rated || c.isOver)
                                    ? _quality.forMove(c.game.lastMove)
                                    : null,
                                checkSquare: c.checkSquare,
                                hintSquares: bestMoveAllowed
                                    ? _bestMove.squaresFor(c.position.fen)
                                    : const <int>{},
                                premoveSquares:
                                    c.premove?.squares ?? const <int>{},
                                premoving: c.canPremove,
                                fallenKing: fallenKingSquare(c.game, c.result),
                                flipped: c.flipped,
                                onSquareTap: c.tapSquare,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  bar(bottom),
                                  const SizedBox(height: 10),
                                  if (c.drawOffered) ...[
                                    _drawBanner(context),
                                    const SizedBox(height: 10),
                                  ],
                                  if (c.data?.status ==
                                          OnlineGameStatus.pending &&
                                      c.data?.invitee == c.myUid) ...[
                                    _inviteBanner(context),
                                    const SizedBox(height: 10),
                                  ],
                                  if (c.pendingPromotion != null)
                                    PromotionPicker(
                                      side: c.mySide,
                                      onPick: c.choosePromotion,
                                      onCancel: c.cancelPromotion,
                                    )
                                  else
                                    SecretBestMoveArea(
                                      enabled: bestMoveAllowed,
                                      holdFor: rated
                                          ? kRatedHelpHold
                                          : kLongPressTimeout,
                                      onAsk: () {
                                        // Says the hold was long enough.
                                        if (rated && settings.vibration) {
                                          unawaited(
                                            HapticFeedback.mediumImpact(),
                                          );
                                        }
                                        _bestMove.show(c.position.fen);
                                      },
                                      child: Padding(
                                        // Room for a finger to rest on.
                                        padding: EdgeInsets.symmetric(
                                          vertical: help ? 14 : 0,
                                        ),
                                        child: Text(
                                          _status(s),
                                          key: const ValueKey('online-status'),
                                          textAlign: TextAlign.center,
                                          style: AppTypography.body(
                                            size: 12,
                                            weight: 700,
                                            letterSpacing: 0.4,
                                            color:
                                                c.checkSquare != null &&
                                                    c.isActive
                                                ? p.negative
                                                : p.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  const SizedBox(height: 10),
                                  CapturedPiecesCard(
                                    game: c.game,
                                    mySide: c.mySide,
                                  ),
                                  if (c.data?.isOver ?? false) ...[
                                    const SizedBox(height: 12),
                                    if (c.result != null)
                                      BrutalistButton(
                                        label: s.matchFinished,
                                        onPressed: _openResult,
                                      ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              _OnlineToolbar(
                onMenu: _showMenu,
                onMoves: _showMoves,
                onFlip: c.flipBoard,
                onResign: c.isActive ? _resign : null,
                resignLabel: c.canAbort ? o.abortGame : s.resign,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnlineToolbar extends StatelessWidget {
  const _OnlineToolbar({
    required this.onMenu,
    required this.onMoves,
    required this.onFlip,
    required this.onResign,
    required this.resignLabel,
  });

  final VoidCallback onMenu;
  final VoidCallback onMoves;
  final VoidCallback onFlip;
  final VoidCallback? onResign;
  final String resignLabel;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    Widget btn(BrutalGlyph icon, String tip, VoidCallback? onTap, Key key) =>
        Expanded(
          child: IconButton(
            key: key,
            tooltip: tip,
            onPressed: onTap,
            icon: BrutalIcon(
              icon,
              size: 20,
              color: onTap == null ? p.textMuted : p.textPrimary,
            ),
          ),
        );
    final s = context.strings;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.border)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          btn(BrutalGlyph.menu, s.gameMenu, onMenu, const ValueKey('ot-menu')),
          btn(
            BrutalGlyph.moves,
            s.movesLabel,
            onMoves,
            const ValueKey('ot-moves'),
          ),
          btn(BrutalGlyph.flip, s.flipBoard, onFlip, const ValueKey('ot-flip')),
          btn(
            BrutalGlyph.flag,
            resignLabel,
            onResign,
            const ValueKey('ot-resign'),
          ),
        ],
      ),
    );
  }
}
