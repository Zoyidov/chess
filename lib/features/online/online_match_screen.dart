import 'package:flutter/material.dart';

import '../../core/app_runtime.dart';
import '../../core/chess/chess_game.dart';
import '../../core/localization/app_strings.dart';
import '../../core/localization/online_strings.dart';
import '../../core/online/online_match_controller.dart';
import '../../core/online/online_models.dart';
import '../../core/online/online_service.dart';
import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chess_artwork.dart';
import '../match/best_move_hint.dart';
import '../match/live_match_screens.dart';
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

  @override
  void initState() {
    super.initState();
    _bestMove.addListener(_onHint);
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
    AppRuntime.visibleGameId = widget.gameId;
  }

  @override
  void dispose() {
    AppRuntime.visibleGameId = null;
    c.removeListener(_onChange);
    if (_owns) c.dispose();
    _bestMove
      ..removeListener(_onHint)
      ..dispose();
    super.dispose();
  }

  OnlineStrings get o => context.strings.online;

  void _onChange() {
    if (!mounted) return;
    setState(() {});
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
      Future<void>.delayed(const Duration(milliseconds: 1400), () {
        if (mounted) _openResult();
      });
    }
  }

  void _openResult() {
    final OnlineGameData? d = c.data;
    final GameResult? r = c.result;
    if (d == null || r == null) return;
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

  Future<bool> _confirm(String title, String body, String yes) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(yes),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _resign() async {
    final AppStrings s = context.strings;
    if (c.canAbort) {
      if (await _confirm(o.abortGame, '', o.abortGame)) c.resign();
      return;
    }
    if (await _confirm(s.resign, s.resignConfirm, s.resign)) c.resign();
  }

  Future<void> _offerDraw() async {
    await c.offerDraw();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(o.drawOfferSent)));
  }

  void _showMenu() {
    final AppStrings s = context.strings;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        Widget item(IconData icon, String label, VoidCallback onTap) =>
            ListTile(
              leading: Icon(icon),
              title: Text(label),
              onTap: () {
                Navigator.of(ctx).pop();
                onTap();
              },
            );
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              item(Icons.swap_vert, s.flipBoard, c.flipBoard),
              if (c.isActive && !c.canAbort && !c.myDrawOfferPending)
                item(Icons.handshake_outlined, s.offerDraw, _offerDraw),
              if (c.isActive)
                item(
                  Icons.outlined_flag,
                  c.canAbort ? o.abortGame : s.resign,
                  _resign,
                ),
            ],
          ),
        );
      },
    );
  }

  void _showMoves() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.6,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: MoveHistoryTable(game: c.game),
          ),
        ),
      ),
    );
  }

  Future<void> _leave() async {
    if (c.isActive &&
        !await _confirm(o.leaveGameTitle, o.leaveGameBody, o.leave)) {
      return;
    }
    if (mounted) Navigator.of(context).maybePop();
  }

  String _status(AppStrings s) {
    final OnlineGameData? d = c.data;
    if (c.missing) return o.gameMissing;
    if (d == null) return '…';
    if (c.corrupt) return o.badMoveFromServer;
    switch (d.status) {
      case OnlineGameStatus.pending:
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
        final String turn = c.turn == c.mySide ? s.yourMove : o.opponentMove;
        return c.checkSquare != null ? '${s.checkLabel} $turn' : turn;
    }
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
    // Hidden from everyone but the account the server marks for it, and
    // never in a rated game, so the ladder stays fair.
    final bool bestMoveAllowed =
        OnlineScope.of(context).canSeeBestMove &&
        c.isMyTurn &&
        c.pendingPromotion == null &&
        !(c.data?.rated ?? true);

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
                  icon: const Icon(
                    Icons.more_vert,
                    color: AppColors.pureWhite,
                    size: 20,
                  ),
                ),
              ),
              Expanded(
                child: !c.loaded
                    ? const Center(child: CircularProgressIndicator())
                    : SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            bar(top),
                            const SizedBox(height: 10),
                            ChessBoardWidget(
                              key: const ValueKey('online-board'),
                              board: c.board,
                              boardTheme: settings.boardTheme,
                              selectedSquare: c.selected,
                              legalTargets: c.legalTargets,
                              lastMoveFrom: c.lastFrom,
                              lastMoveTo: c.lastTo,
                              checkSquare: c.checkSquare,
                              hintSquares: bestMoveAllowed
                                  ? _bestMove.squaresFor(c.position.fen)
                                  : const <int>{},
                              flipped: c.flipped,
                              onSquareTap: c.tapSquare,
                            ),
                            const SizedBox(height: 10),
                            bar(bottom),
                            const SizedBox(height: 10),
                            if (c.drawOffered) ...[
                              _drawBanner(context),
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
                                onAsk: () => _bestMove.show(c.position.fen),
                                child: Text(
                                  _status(s),
                                  key: const ValueKey('online-status'),
                                  textAlign: TextAlign.center,
                                  style: AppTypography.body(
                                    size: 12,
                                    weight: 700,
                                    letterSpacing: 0.4,
                                    color: c.checkSquare != null && c.isActive
                                        ? p.negative
                                        : p.textPrimary,
                                  ),
                                ),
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
    Widget btn(IconData icon, String tip, VoidCallback? onTap, Key key) =>
        Expanded(
          child: IconButton(
            key: key,
            tooltip: tip,
            onPressed: onTap,
            icon: Icon(
              icon,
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
          btn(Icons.menu, s.gameAnalysis, onMenu, const ValueKey('ot-menu')),
          btn(
            Icons.list_alt,
            s.movesLabel,
            onMoves,
            const ValueKey('ot-moves'),
          ),
          btn(Icons.swap_vert, s.flipBoard, onFlip, const ValueKey('ot-flip')),
          btn(
            Icons.outlined_flag,
            resignLabel,
            onResign,
            const ValueKey('ot-resign'),
          ),
        ],
      ),
    );
  }
}
