import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/chess/chess_ai.dart';
import '../../core/chess/chess_game.dart';
import '../../core/localization/app_strings.dart';
import '../../core/localization/online_strings.dart';
import '../../core/localization/stats_strings.dart';
import '../../core/online/online_service.dart';
import '../../core/state/app_settings.dart';
import '../../core/stats/game_history.dart';
import '../../core/stats/game_record.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chart_widgets.dart';
import '../../core/widgets/chess_artwork.dart';
import 'best_move_hint.dart';
import 'match_controller.dart';

String formatClock(Duration d) {
  final int total = (d.inMilliseconds / 1000).ceil();
  final int m = total ~/ 60;
  final int s = total % 60;
  return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}

String aiLevelName(AppStrings s, AiDifficultyLevel level) => switch (level) {
  AiDifficultyLevel.beginner => s.beginner,
  AiDifficultyLevel.easy => s.easy,
  AiDifficultyLevel.medium => s.medium,
  AiDifficultyLevel.hard => s.hard,
  AiDifficultyLevel.expert => s.expert,
  AiDifficultyLevel.grandmaster => s.grandmaster,
};

String endReasonName(AppStrings s, GameEndReason reason) => switch (reason) {
  GameEndReason.checkmate => s.reasonCheckmate,
  GameEndReason.stalemate => s.reasonStalemate,
  GameEndReason.fiftyMoveRule => s.reasonFiftyMove,
  GameEndReason.threefoldRepetition => s.reasonThreefold,
  GameEndReason.insufficientMaterial => s.reasonInsufficient,
  GameEndReason.timeout => s.reasonTimeout,
  GameEndReason.resignation => s.reasonResignation,
  GameEndReason.agreement => s.reasonAgreement,
};

String sideName(AppStrings s, PieceSide side) =>
    side == PieceSide.white ? s.whiteSide : s.blackSide;

/// Everything the result screen needs about a finished game.
class MatchSummary {
  const MatchSummary({
    required this.result,
    required this.game,
    required this.mode,
    required this.aiLevel,
    required this.whiteName,
    required this.blackName,
    required this.whiteTimeLeft,
    required this.blackTimeLeft,
    this.humanSide,
    this.ratingChange,
    this.caption,
    this.playAgainBuilder,
  });

  final GameResult result;
  final ChessGame game;
  final GameModeType mode;
  final AiDifficultyLevel aiLevel;
  final String whiteName;
  final String blackName;
  final Duration whiteTimeLeft;
  final Duration blackTimeLeft;

  /// The side of the player on this device (vs AI or online).
  final PieceSide? humanSide;

  /// Online rated games: the player's rating change.
  final int? ratingChange;

  /// Replaces the opponent line under the reason (online games).
  final String? caption;

  /// Builds the screen "Play again" opens; defaults to a new local game.
  final Widget Function()? playAgainBuilder;
}

/// Slide 5 — Screen 13: Live Match with full chess rules.
class LiveMatchScreen extends StatefulWidget {
  const LiveMatchScreen({super.key, this.mode, this.aiLevel, this.controller});

  /// Defaults to the mode and AI level chosen in settings.
  final GameModeType? mode;
  final AiDifficultyLevel? aiLevel;

  /// Injected in tests.
  final MatchController? controller;

  @override
  State<LiveMatchScreen> createState() => _LiveMatchScreenState();
}

class _LiveMatchScreenState extends State<LiveMatchScreen> {
  MatchController? _controller;
  final BestMoveHint _bestMove = BestMoveHint();
  bool _ownsController = false;
  bool _resultShown = false;

  MatchController get c => _controller!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    final AppSettingsController settings = context.settings;
    if (widget.controller != null) {
      _controller = widget.controller;
    } else {
      // Online games have a screen of their own. Here a game is against
      // the AI unless two people share this device: pass and play, or a
      // friend game opened without an account. A mode left over in settings
      // from another menu never turns an AI game into a two-player one.
      final GameModeType asked = widget.mode ?? settings.gameMode;
      final GameModeType mode = switch (asked) {
        GameModeType.localPassPlay => GameModeType.localPassPlay,
        GameModeType.friend when widget.mode == GameModeType.friend =>
          GameModeType.friend,
        _ => GameModeType.ai,
      };
      _controller = MatchController(
        mode: mode,
        aiLevel: widget.aiLevel ?? settings.aiDifficulty,
      );
      _ownsController = true;
    }
    c.addListener(_onChange);
  }

  @override
  void initState() {
    super.initState();
    _bestMove.addListener(_onHint);
  }

  void _onHint() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    c.removeListener(_onChange);
    if (_ownsController) c.dispose();
    _bestMove
      ..removeListener(_onHint)
      ..dispose();
    super.dispose();
  }

  void _onChange() {
    if (!mounted) return;
    setState(() {});
    if (c.isOver && !_resultShown) {
      _resultShown = true;
      _record();
      Future<void>.delayed(const Duration(milliseconds: 1200), () {
        if (!mounted || !c.isOver) {
          _resultShown = false;
          return;
        }
        _openResult();
      });
    } else if (!c.isOver) {
      _resultShown = false;
    }
  }

  bool _recorded = false;

  /// Saves the finished game to the player's history (once).
  void _record() {
    final GameResult? r = c.result;
    if (_recorded || r == null || c.game.moves.isEmpty) return;
    final GameHistory? history = GameHistoryScope.read(context);
    if (history == null) return;
    _recorded = true;
    final DateTime now = DateTime.now();
    final bool ai = c.vsAi;
    history.recordLocal(
      GameRecord(
        id: 'local-${now.microsecondsSinceEpoch}',
        kind: ai ? GameKind.ai : GameKind.local,
        playedAt: now,
        moves: <String>[for (final m in c.game.moves) m.move.uci],
        outcome: r.outcome,
        reason: r.reason,
        opponentName: ai
            ? aiLevelName(context.strings, c.aiLevel)
            : context.strings.stats.passAndPlay,
        mySide: ai ? c.humanSide : null,
        myOutcome: ai ? outcomeForSide(r, c.humanSide) : null,
        aiLevel: ai ? c.aiLevel.name : null,
      ),
    );
  }

  String _name(PieceSide side) {
    final AppStrings s = context.strings;
    if (c.vsAi) return side == c.humanSide ? s.you : s.aiOpponent;
    return sideName(s, side);
  }

  String _subtitle(PieceSide side) {
    final AppStrings s = context.strings;
    if (c.vsAi && side == c.aiSide) return aiLevelName(s, c.aiLevel);
    return sideName(s, side);
  }

  String _initials(PieceSide side) {
    if (c.vsAi && side == c.aiSide) return 'AI';
    return _name(side).characters.first.toUpperCase();
  }

  MatchSummary _summary() => MatchSummary(
    result: c.result!,
    game: c.game,
    mode: c.mode,
    aiLevel: c.aiLevel,
    whiteName: _name(PieceSide.white),
    blackName: _name(PieceSide.black),
    whiteTimeLeft: c.timeLeft(PieceSide.white),
    blackTimeLeft: c.timeLeft(PieceSide.black),
    humanSide: c.vsAi ? c.humanSide : null,
  );

  void _openResult() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => MatchFinishedScreen(summary: _summary()),
      ),
    );
  }

  void _openAnalysis() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => GameAnalysisScreen(game: c.game)),
    );
  }

  Future<void> _confirmResign() async {
    if (c.isOver) return;
    final AppStrings s = context.strings;
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.resign),
        content: Text(s.resignConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(s.resign),
          ),
        ],
      ),
    );
    if (yes == true) c.resign();
  }

  Future<void> _offerDraw() async {
    if (c.isOver) return;
    final AppStrings s = context.strings;
    if (c.vsAi) {
      if (c.aiAcceptsDraw()) {
        c.agreeDraw();
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(s.aiDeclinedDraw)));
      }
      return;
    }
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(s.drawOfferFrom(sideName(s, c.turn))),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.decline),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(s.accept),
          ),
        ],
      ),
    );
    if (yes == true) c.agreeDraw();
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
              item(Icons.refresh, s.newGame, c.newGame),
              item(Icons.swap_vert, s.flipBoard, c.flipBoard),
              item(Icons.analytics_outlined, s.gameAnalysis, _openAnalysis),
              if (!c.isOver) ...[
                item(Icons.handshake_outlined, s.offerDraw, _offerDraw),
                item(Icons.outlined_flag, s.resign, _confirmResign),
              ],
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

  String _statusText(AppStrings s) {
    final GameResult? r = c.result;
    if (r != null) {
      final String who = r.isDraw
          ? s.draw
          : '${sideName(s, r.winner!)} ${s.winsRight}';
      return '${s.gameOver} · $who · ${endReasonName(s, r.reason)}';
    }
    if (c.aiThinking) return s.aiThinking;
    final String turn = c.vsAi && c.turn == c.humanSide
        ? s.yourMove
        : (c.turn == PieceSide.white ? s.whiteToMove : s.blackToMove);
    return c.checkSquare != null ? '${s.checkLabel} $turn' : turn;
  }

  Widget _capturedRow(PieceSide side, BuildContext context) {
    final p = context.palette;
    final List<BoardPiece> captured = c.game.capturedBy(side);
    final int balance = c.game.materialBalance;
    final int lead = side == PieceSide.white ? balance : -balance;
    return Text(
      '${captured.map((e) => e.symbol).join(' ')}${lead > 0 ? '  +$lead' : ''}',
      style: AppTypography.body(size: 13, weight: 600, color: p.textPrimary),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;
    final PieceSide bottom = c.bottomSide;
    final PieceSide top = bottom.opposite;
    // Hidden from everyone but the account the server marks for it.
    final bool bestMoveAllowed =
        OnlineScope.of(context).canSeeBestMove &&
        !c.isOver &&
        c.isHumanTurn &&
        !c.aiThinking &&
        c.pendingPromotion == null;

    Widget bar(PieceSide side) => ValueListenableBuilder<int>(
      valueListenable: c.clockTick,
      builder: (context, _, _) => PlayerClockBar(
        name: _name(side),
        elo: _subtitle(side),
        initials: _initials(side),
        clock: formatClock(c.timeLeft(side)),
        clockInverted: !c.isOver && c.turn == side,
        activeDot: !c.isOver && c.turn == side,
      ),
    );

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            BrutalistTopBar(
              title: s.liveMatch,
              darkBar: true,
              showDivider: false,
              trailing: IconButton(
                onPressed: _openAnalysis,
                icon: const Icon(
                  Icons.more_vert,
                  color: AppColors.pureWhite,
                  size: 20,
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    bar(top),
                    const SizedBox(height: 10),
                    ChessBoardWidget(
                      key: const ValueKey('live-board'),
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
                    if (c.pendingPromotion != null)
                      PromotionPicker(
                        side: c.pendingPromotion!.side,
                        onPick: c.choosePromotion,
                        onCancel: c.cancelPromotion,
                      )
                    else
                      SecretBestMoveArea(
                        enabled: bestMoveAllowed,
                        onAsk: () => _bestMove.show(c.position.fen),
                        child: Text(
                          _statusText(s),
                          key: const ValueKey('match-status'),
                          textAlign: TextAlign.center,
                          style: AppTypography.body(
                            size: 12,
                            weight: 700,
                            letterSpacing: 0.4,
                            color: c.checkSquare != null && !c.isOver
                                ? p.negative
                                : p.textPrimary,
                          ),
                        ),
                      ),
                    const SizedBox(height: 10),
                    BrutalistCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.capturedPieces,
                            style: AppTypography.body(
                              size: 9.5,
                              weight: 700,
                              letterSpacing: 0.8,
                              color: p.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Flexible(child: _capturedRow(bottom, context)),
                              const SizedBox(width: 8),
                              const Spacer(),
                              Flexible(child: _capturedRow(top, context)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _GameBottomToolbar(
              onMenu: _showMenu,
              onMoves: _showMoves,
              onFlip: c.flipBoard,
              onUndo: c.undo,
              onFinish: c.isOver ? _openResult : _confirmResign,
            ),
          ],
        ),
      ),
    );
  }
}

class PromotionPicker extends StatelessWidget {
  const PromotionPicker({
    super.key,
    required this.side,
    required this.onPick,
    required this.onCancel,
  });

  final PieceSide side;
  final ValueChanged<ChessPieceType> onPick;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    const List<ChessPieceType> types = [
      ChessPieceType.queen,
      ChessPieceType.rook,
      ChessPieceType.bishop,
      ChessPieceType.knight,
    ];
    return BrutalistCard(
      strongBorder: true,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.choosePromotion,
                  style: AppTypography.body(
                    size: 10,
                    weight: 700,
                    letterSpacing: 0.8,
                    color: p.textSecondary,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: onCancel,
                icon: Icon(Icons.close, size: 18, color: p.textPrimary),
              ),
            ],
          ),
          Row(
            children: [
              for (final ChessPieceType t in types)
                Expanded(
                  child: InkWell(
                    key: ValueKey('promote-${t.name}'),
                    onTap: () => onPick(t),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        BoardPiece(t, side).symbol,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 34, color: p.textPrimary),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class PlayerClockBar extends StatelessWidget {
  const PlayerClockBar({
    super.key,
    required this.name,
    required this.elo,
    required this.initials,
    required this.clock,
    required this.clockInverted,
    required this.activeDot,
  });

  final String name;
  final String elo;
  final String initials;
  final String clock;
  final bool clockInverted;
  final bool activeDot;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        PlayerAvatar(initials: initials, size: 36),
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
                  weight: 600,
                  color: p.textPrimary,
                ),
              ),
              Text(
                elo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body(
                  size: 11,
                  tabular: true,
                  color: p.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: clockInverted ? p.invertedFill : p.surface,
            border: Border.all(color: p.strongBorder, width: 1),
          ),
          child: Text(
            clock,
            style: AppTypography.body(
              size: 15,
              weight: 700,
              tabular: true,
              color: clockInverted ? p.invertedText : p.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: activeDot ? p.textPrimary : p.border,
          ),
        ),
      ],
    );
  }
}

class _GameBottomToolbar extends StatelessWidget {
  const _GameBottomToolbar({
    required this.onMenu,
    required this.onMoves,
    required this.onFlip,
    required this.onUndo,
    required this.onFinish,
  });

  final VoidCallback onMenu;
  final VoidCallback onMoves;
  final VoidCallback onFlip;
  final VoidCallback onUndo;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    return Container(
      height: 58,
      decoration: BoxDecoration(
        color: p.navBarBackground,
        border: Border(top: BorderSide(color: p.border, width: 1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: IconButton(
              key: const ValueKey('toolbar-menu'),
              tooltip: s.newGame,
              onPressed: onMenu,
              icon: Icon(Icons.menu, color: p.textPrimary, size: 20),
            ),
          ),
          Expanded(
            child: IconButton(
              key: const ValueKey('toolbar-moves'),
              tooltip: s.moveHistory,
              onPressed: onMoves,
              icon: Icon(
                Icons.format_list_numbered,
                color: p.textPrimary,
                size: 19,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: InkWell(
                key: const ValueKey('toolbar-flip'),
                onTap: onFlip,
                child: Container(
                  width: 44,
                  height: 44,
                  color: p.navActiveFill,
                  child: Icon(
                    Icons.swap_vert,
                    color: p.navActiveIcon,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: IconButton(
              key: const ValueKey('toolbar-undo'),
              tooltip: s.undo,
              onPressed: onUndo,
              icon: Icon(Icons.undo, color: p.textPrimary, size: 20),
            ),
          ),
          Expanded(
            child: IconButton(
              key: const ValueKey('toolbar-resign'),
              tooltip: s.resign,
              onPressed: onFinish,
              icon: Icon(Icons.outlined_flag, color: p.textPrimary, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

/// Numbered two-column move list. [onTapPly] receives the ply count after
/// the tapped move (1 = after white's first move).
class MoveHistoryTable extends StatelessWidget {
  const MoveHistoryTable({
    super.key,
    required this.game,
    this.currentPly,
    this.onTapPly,
  });

  final ChessGame game;
  final int? currentPly;
  final ValueChanged<int>? onTapPly;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final List<PlayedMove> moves = game.moves;

    Widget cell(int ply, String san, double weight) {
      final bool current = currentPly == ply;
      return InkWell(
        onTap: onTapPly == null ? null : () => onTapPly!(ply),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          color: current ? p.invertedFill : null,
          child: Text(
            san,
            style: AppTypography.body(
              size: 12.5,
              weight: weight,
              color: current ? p.invertedText : p.textPrimary,
            ),
          ),
        ),
      );
    }

    final List<Widget> rows = <Widget>[];
    int ply = 0;
    for (final pair in game.movePairs) {
      final int? whitePly = pair.white == null ? null : ++ply;
      final int? blackPly = pair.black == null ? null : ++ply;
      rows.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              SizedBox(
                width: 30,
                child: Text(
                  '${pair.number}.',
                  style: AppTypography.body(
                    size: 12,
                    tabular: true,
                    color: p.textSecondary,
                  ),
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: whitePly == null
                      ? const SizedBox.shrink()
                      : cell(whitePly, pair.white!, 600),
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: blackPly == null
                      ? const SizedBox.shrink()
                      : cell(blackPly, pair.black!, 500),
                ),
              ),
            ],
          ),
        ),
      );
    }
    assert(ply == moves.length);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.moveHistory,
          style: AppTypography.body(
            size: 10,
            weight: 700,
            letterSpacing: 0.8,
            color: p.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        if (rows.isEmpty)
          Text(
            s.noMovesYet,
            style: AppTypography.body(size: 12, color: p.textSecondary),
          )
        else
          ...rows,
      ],
    );
  }
}

/// Slide 5 — Screen 14: Game Analysis with engine evaluation, best move
/// and a navigable move history.
class GameAnalysisScreen extends StatefulWidget {
  const GameAnalysisScreen({super.key, required this.game});

  /// The game to review.
  final ChessGame game;

  @override
  State<GameAnalysisScreen> createState() => _GameAnalysisScreenState();
}

class _GameAnalysisScreenState extends State<GameAnalysisScreen> {
  late final ChessGame _game = widget.game;
  late int _ply = _game.moves.length;
  String? _bestUci;
  int? _scoreWhite;
  bool _analysing = false;
  bool _showBest = false;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _analyse(initial: true);
  }

  ChessPosition get _position => _game.positions[_ply];

  Future<void> _analyse({bool initial = false}) async {
    final int req = ++_request;
    final ChessPosition pos = _position;
    _analysing = true;
    _bestUci = null;
    _scoreWhite = null;
    if (pos.legalMoves.isEmpty) {
      _analysing = false;
      _scoreWhite = pos.isInCheck()
          ? (pos.sideToMove == PieceSide.white
                ? -ChessAi.mateScore
                : ChessAi.mateScore)
          : 0;
    }
    if (!initial) setState(() {});
    if (!_analysing) return;
    final (String?, int) r = kIsWeb
        ? await ChessAi.analyseAsync(pos.fen)
        : await compute(ChessAi.analyse, pos.fen);
    if (!mounted || req != _request) return;
    setState(() {
      _analysing = false;
      _bestUci = r.$1;
      _scoreWhite = r.$2;
    });
  }

  void _goTo(int ply) {
    final int clamped = ply.clamp(0, _game.moves.length);
    if (clamped == _ply) return;
    setState(() {
      _ply = clamped;
      _showBest = false;
    });
    _analyse();
  }

  String _evalText() {
    final int? sc = _scoreWhite;
    if (sc == null) return '…';
    if (sc.abs() > ChessAi.mateThreshold) {
      final int plies = ChessAi.mateScore - sc.abs();
      return '${sc > 0 ? '+' : '-'}M${(plies + 1) ~/ 2}';
    }
    final double pawns = sc / 100;
    return '${pawns >= 0 ? '+' : ''}${pawns.toStringAsFixed(2)}';
  }

  String _evalCaption(AppStrings s) {
    final int? sc = _scoreWhite;
    if (sc == null) return s.analysing;
    if (sc.abs() > ChessAi.mateThreshold) {
      final int plies = ChessAi.mateScore - sc.abs();
      return '${sc > 0 ? s.whiteSide : s.blackSide}: ${s.mateIn((plies + 1) ~/ 2)}';
    }
    if (sc.abs() < 30) return s.equalPosition;
    return sc > 0 ? s.advantageWhite : s.advantageBlack;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;
    final ChessPosition pos = _position;
    final ChessMove? best = _bestUci == null ? null : pos.parseMove(_bestUci!);
    final String bestSan = best == null ? '—' : pos.toSan(best);
    final List<double> curve = <double>[
      for (int i = 0; i <= _ply; i++)
        () {
          final ChessPosition q = _game.positions[i];
          final int e = ChessAi.evaluate(q);
          final int w = q.sideToMove == PieceSide.white ? e : -e;
          return (w / 100).clamp(-10, 10).toDouble();
        }(),
    ];
    final PlayedMove? shown = _ply == 0 ? null : _game.moves[_ply - 1];

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            BrutalistTopBar(title: s.gameAnalysis, showBack: true),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BrutalistCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.evaluation,
                                  style: AppTypography.body(
                                    size: 10,
                                    weight: 700,
                                    letterSpacing: 0.8,
                                    color: p.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    _evalText(),
                                    key: const ValueKey('analysis-eval'),
                                    style: AppTypography.display(
                                      size: 38,
                                      color: p.textPrimary,
                                    ),
                                  ),
                                ),
                                Text(
                                  _evalCaption(s),
                                  style: AppTypography.body(
                                    size: 11,
                                    color: p.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: SparklineChart(
                              values: curve.length < 2 ? [0, ...curve] : curve,
                              lineColor: p.textPrimary,
                              fillUnder: true,
                              showGrid: true,
                              showDots: false,
                              height: 70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    ChessBoardWidget(
                      board: pos.board,
                      boardTheme: settings.boardTheme,
                      lastMoveFrom: shown?.move.from,
                      lastMoveTo: shown?.move.to,
                      checkSquare: pos.isInCheck()
                          ? pos.kingSquare(pos.sideToMove)
                          : null,
                      hintSquares: _showBest && best != null
                          ? {best.from, best.to}
                          : const <int>{},
                    ),
                    const SizedBox(height: 12),
                    BrutalistCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.suggestedMove,
                                  style: AppTypography.body(
                                    size: 10,
                                    weight: 700,
                                    letterSpacing: 0.8,
                                    color: p.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.star_border,
                                      size: 20,
                                      color: p.textPrimary,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        _analysing ? '…' : bestSan,
                                        key: const ValueKey('analysis-best'),
                                        style: AppTypography.display(
                                          size: 28,
                                          color: p.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  _analysing
                                      ? s.analysing
                                      : (pos.legalMoves.isEmpty
                                            ? s.gameIsOver
                                            : '${sideName(s, pos.sideToMove)} · ${s.goodMove}'),
                                  style: AppTypography.body(
                                    size: 11,
                                    color: p.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                BrutalistButton(
                                  label: s.showOnBoard,
                                  showArrow: false,
                                  height: 34,
                                  onPressed: best == null
                                      ? null
                                      : () => setState(
                                          () => _showBest = !_showBest,
                                        ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          const IsometricMiniBoard(size: 98),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    BrutalistCard(
                      padding: const EdgeInsets.all(14),
                      child: MoveHistoryTable(
                        game: _game,
                        currentPly: _ply,
                        onTapPly: _goTo,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            border: Border.all(color: p.border, width: 1),
                          ),
                          child: IconButton(
                            key: const ValueKey('analysis-prev'),
                            onPressed: _ply > 0 ? () => _goTo(_ply - 1) : null,
                            icon: Icon(
                              Icons.chevron_left,
                              color: p.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: BrutalistButton(
                            label: s.analysisBoard,
                            showArrow: false,
                            height: 44,
                            leadingWidget: Icon(
                              Icons.grid_view_sharp,
                              size: 16,
                              color: p.invertedText,
                            ),
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            border: Border.all(color: p.border, width: 1),
                          ),
                          child: IconButton(
                            key: const ValueKey('analysis-next'),
                            onPressed: _ply < _game.moves.length
                                ? () => _goTo(_ply + 1)
                                : null,
                            icon: Icon(
                              Icons.chevron_right,
                              color: p.textPrimary,
                            ),
                          ),
                        ),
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

/// Slide 5 — Screen 15: Match Finished with the real result.
class MatchFinishedScreen extends StatelessWidget {
  const MatchFinishedScreen({super.key, required this.summary});

  final MatchSummary summary;
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final MatchSummary sum = summary;
    final GameResult r = sum.result;
    final PieceSide? human = sum.humanSide;

    final String left;
    final String right;
    final String subtitle;
    if (r.isDraw) {
      left = s.drawLeft;
      right = s.drawRight;
      subtitle = s.drawSubtitle;
    } else if (human != null) {
      final bool won = r.winner == human;
      left = won ? s.youWinLeft : s.youLostLeft;
      right = won ? s.youWinRight : s.youLostRight;
      subtitle = won ? s.greatGameSubtitle : s.lostSubtitle;
    } else {
      left = r.winner == PieceSide.white ? s.whiteWinsLeft : s.blackWinsLeft;
      right = s.winsRight;
      subtitle = s.sideWonSubtitle;
    }
    final PieceSide kingSide = r.winner ?? PieceSide.white;

    int count(PieceSide side, bool Function(PlayedMove) test) =>
        sum.game.moves.where((m) => m.side == side && test(m)).length;
    String statusFor(PieceSide side) =>
        r.isDraw ? s.draw : (r.winner == side ? s.win : s.defeated);
    Color statusColor(PieceSide side) => r.isDraw
        ? p.textSecondary
        : (r.winner == side ? p.positive : p.negative);

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: AppColors.jetBlack,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(width: 36),
                        Flexible(
                          child: Text(
                            s.matchFinished,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.body(
                              size: 12,
                              weight: 600,
                              letterSpacing: 1.4,
                              color: AppColors.pureWhite,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(
                            Icons.close,
                            color: AppColors.pureWhite,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 170,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  left,
                                  style: AppTypography.display(
                                    size: 56,
                                    color: AppColors.pureWhite,
                                  ),
                                ),
                                const SizedBox(width: 90),
                                Text(
                                  right,
                                  style: AppTypography.display(
                                    size: 56,
                                    color: AppColors.pureWhite,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SculptedChessPiece(
                            type: ChessPieceType.king,
                            side: kingSide,
                            size: 124,
                            withConfetti:
                                !r.isDraw &&
                                (human == null || r.winner == human),
                          ),
                          Positioned(
                            left: 0,
                            bottom: 4,
                            child: Text(
                              subtitle,
                              style: AppTypography.body(
                                size: 10.5,
                                height: 1.35,
                                color: Colors.white70,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            label: s.resultLabel,
                            value: r.score,
                            caption: r.isDraw
                                ? s.draw
                                : '${sideName(s, r.winner!)} ${s.winsRight}',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            label: s.reasonLabel,
                            value: endReasonName(s, r.reason),
                            caption:
                                sum.caption ??
                                (sum.mode == GameModeType.ai ||
                                        sum.mode == GameModeType.online
                                    ? '${s.aiOpponent} · ${aiLevelName(s, sum.aiLevel)}'
                                    : s.localPassPlay),
                            valueSize: 20,
                          ),
                        ),
                      ],
                    ),
                    if (sum.ratingChange != null) ...[
                      const SizedBox(height: 10),
                      _StatCard(
                        key: const ValueKey('rating-change'),
                        label: s.online.ratingLabel,
                        value: s.online.ratingChange(sum.ratingChange!),
                        caption: s.online.onlinePlay,
                        valueSize: 20,
                      ),
                    ],
                    const SizedBox(height: 12),
                    BrutalistCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.gameSummary,
                            style: AppTypography.body(
                              size: 10,
                              weight: 700,
                              letterSpacing: 0.8,
                              color: p.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              PlayerAvatar(
                                initials: sum.whiteName.characters.first
                                    .toUpperCase(),
                                size: 34,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      sum.whiteName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.body(
                                        size: 12,
                                        weight: 600,
                                        color: p.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      s.whiteSide,
                                      style: AppTypography.body(
                                        size: 11,
                                        color: p.textSecondary,
                                      ),
                                    ),
                                    Text(
                                      statusFor(PieceSide.white),
                                      style: AppTypography.body(
                                        size: 9.5,
                                        weight: 700,
                                        color: statusColor(PieceSide.white),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                r.score,
                                style: AppTypography.display(
                                  size: 24,
                                  color: p.textPrimary,
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      sum.blackName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.body(
                                        size: 12,
                                        weight: 600,
                                        color: p.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      s.blackSide,
                                      style: AppTypography.body(
                                        size: 11,
                                        color: p.textSecondary,
                                      ),
                                    ),
                                    Text(
                                      statusFor(PieceSide.black),
                                      style: AppTypography.body(
                                        size: 9.5,
                                        weight: 700,
                                        color: statusColor(PieceSide.black),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              PlayerAvatar(
                                initials: sum.blackName.characters.first
                                    .toUpperCase(),
                                size: 34,
                              ),
                            ],
                          ),
                          const Divider(height: 20),
                          _SummaryRow(
                            left: '${count(PieceSide.white, (_) => true)}',
                            label: s.movesLabel,
                            right: '${count(PieceSide.black, (_) => true)}',
                          ),
                          _SummaryRow(
                            left:
                                '${count(PieceSide.white, (m) => m.move.isCapture)}',
                            label: s.capturesLabel,
                            right:
                                '${count(PieceSide.black, (m) => m.move.isCapture)}',
                          ),
                          _SummaryRow(
                            left:
                                '${count(PieceSide.white, (m) => m.san.contains('+') || m.san.contains('#'))}',
                            label: s.checksLabel,
                            right:
                                '${count(PieceSide.black, (m) => m.san.contains('+') || m.san.contains('#'))}',
                          ),
                          _SummaryRow(
                            left: formatClock(sum.whiteTimeLeft),
                            label: s.timeLeftLabel,
                            right: formatClock(sum.blackTimeLeft),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    BrutalistButton(
                      label: s.gameAnalysis,
                      outlined: true,
                      trailingIcon: Icons.analytics_outlined,
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => GameAnalysisScreen(game: sum.game),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    BrutalistButton(
                      label: s.shareResult,
                      trailingIcon: Icons.share_outlined,
                      onPressed: () async {
                        final String pgn =
                            '[White "${sum.whiteName}"]\n'
                            '[Black "${sum.blackName}"]\n'
                            '[Result "${r.score}"]\n\n${sum.game.pgn}\n';
                        await Clipboard.setData(ClipboardData(text: pgn));
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text(s.pgnCopied)));
                      },
                    ),
                    const SizedBox(height: 10),
                    BrutalistButton(
                      label: s.playAgain,
                      outlined: true,
                      trailingIcon: Icons.refresh,
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                sum.playAgainBuilder?.call() ??
                                LiveMatchScreen(
                                  mode: sum.mode,
                                  aiLevel: sum.aiLevel,
                                ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.caption,
    this.valueSize = 36,
  });

  final String label;
  final String value;
  final String caption;
  final double valueSize;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return BrutalistCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Text(
            label,
            style: AppTypography.body(
              size: 9.5,
              weight: 700,
              color: p.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 40,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: AppTypography.display(
                  size: valueSize,
                  color: p.textPrimary,
                ),
              ),
            ),
          ),
          Text(
            caption,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.body(size: 11, color: p.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.left,
    required this.label,
    required this.right,
  });

  final String left;
  final String label;
  final String right;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: Text(
              left,
              style: AppTypography.body(
                size: 12,
                weight: 600,
                tabular: true,
                color: p.textPrimary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppTypography.body(size: 11.5, color: p.textSecondary),
            ),
          ),
          SizedBox(
            width: 56,
            child: Text(
              right,
              textAlign: TextAlign.right,
              style: AppTypography.body(
                size: 12,
                weight: 600,
                tabular: true,
                color: p.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
