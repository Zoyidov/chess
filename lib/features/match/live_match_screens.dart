import 'package:flutter/material.dart';

import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chart_widgets.dart';
import '../../core/widgets/chess_artwork.dart';

/// Slide 5 — Screen 13: Live Match (`LIVE MATCH` with interactive 8x8 Neo-Brutalist board).
class LiveMatchScreen extends StatefulWidget {
  const LiveMatchScreen({super.key});

  @override
  State<LiveMatchScreen> createState() => _LiveMatchScreenState();
}

class _LiveMatchScreenState extends State<LiveMatchScreen> {
  late List<BoardPiece?> _board;
  final List<List<BoardPiece?>> _history = <List<BoardPiece?>>[];
  int? _selected;
  int? _lastFrom;
  int? _lastTo;

  @override
  void initState() {
    super.initState();
    _board = italianMidgameBoard();
  }

  void _onSquareTap(int index) {
    setState(() {
      if (_selected == null) {
        if (_board[index] != null) {
          _selected = index;
        }
        return;
      }
      if (_selected == index) {
        _selected = null;
        return;
      }
      // Save snapshot for Undo button and move piece
      _history.add(List<BoardPiece?>.from(_board));
      _board[index] = _board[_selected!];
      _board[_selected!] = null;
      _lastFrom = _selected;
      _lastTo = index;
      _selected = null;
    });
  }

  void _undoMove() {
    if (_history.isEmpty) return;
    setState(() {
      _board = _history.removeLast();
      _selected = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;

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
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const GameAnalysisScreen(),
                    ),
                  );
                },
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
                    // Opponent Bar (Daniel Kim 1450 | Clock 04:35)
                    _PlayerClockBar(
                      name: 'Daniel Kim',
                      elo: '1450',
                      initials: 'DK',
                      clock: '04:35',
                      clockInverted: true,
                      activeDot: true,
                    ),
                    const SizedBox(height: 10),

                    // Interactive 8x8 Chessboard
                    ChessBoardWidget(
                      board: _board,
                      boardTheme: settings.boardTheme,
                      selectedSquare: _selected,
                      lastMoveFrom: _lastFrom,
                      lastMoveTo: _lastTo,
                      onSquareTap: _onSquareTap,
                    ),
                    const SizedBox(height: 10),

                    // Player Bar (You 1460 | Clock 04:52)
                    _PlayerClockBar(
                      name: s.you,
                      elo: '1460',
                      initials: 'Y',
                      clock: '04:52',
                      clockInverted: false,
                      activeDot: true,
                    ),
                    const SizedBox(height: 12),

                    // CAPTURED PIECES Strip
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
                              Text(
                                '♜ ♞ ♟ ♟  +2',
                                style: AppTypography.body(
                                  size: 13,
                                  weight: 600,
                                  color: p.textPrimary,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '♗ ♘ ♙ ♙',
                                style: AppTypography.body(
                                  size: 13,
                                  color: p.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom 5-icon game toolbar
            _GameBottomToolbar(
              onAnalysis: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const GameAnalysisScreen(),
                  ),
                );
              },
              onUndo: _undoMove,
              onFinish: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const MatchFinishedScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PlayerClockBar extends StatelessWidget {
  const _PlayerClockBar({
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
                style: AppTypography.body(
                  size: 13,
                  weight: 600,
                  color: p.textPrimary,
                ),
              ),
              Text(
                elo,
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
    required this.onAnalysis,
    required this.onUndo,
    required this.onFinish,
  });

  final VoidCallback onAnalysis;
  final VoidCallback onUndo;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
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
              onPressed: onAnalysis,
              icon: Icon(Icons.menu, color: p.textPrimary, size: 20),
            ),
          ),
          Expanded(
            child: IconButton(
              onPressed: onAnalysis,
              icon: Icon(
                Icons.chat_bubble_outline,
                color: p.textPrimary,
                size: 19,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Container(
                width: 44,
                height: 44,
                color: p.navActiveFill,
                child: Icon(
                  Icons.grid_view_sharp,
                  color: p.navActiveIcon,
                  size: 20,
                ),
              ),
            ),
          ),
          Expanded(
            child: IconButton(
              onPressed: onUndo,
              icon: Icon(Icons.undo, color: p.textPrimary, size: 20),
            ),
          ),
          Expanded(
            child: IconButton(
              onPressed: onFinish,
              icon: Icon(Icons.outlined_flag, color: p.textPrimary, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

/// Slide 5 — Screen 14: Game Analysis (`EVALUATION +1.35`, `SUGGESTED MOVE`, `MOVE HISTORY`).
class GameAnalysisScreen extends StatelessWidget {
  const GameAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;

    const List<({int num, String white, String black, bool starBlack})> moves = [
      (num: 1, white: 'e4', black: 'e5', starBlack: false),
      (num: 2, white: 'Nf3', black: 'Nc6', starBlack: false),
      (num: 3, white: 'Bc4', black: 'Nf6', starBlack: true),
      (num: 4, white: 'd3', black: 'd6', starBlack: false),
      (num: 5, white: 'c3', black: 'Be7', starBlack: false),
      (num: 6, white: 'O-O', black: 'O-O', starBlack: false),
      (num: 7, white: 'Re1', black: 'a6', starBlack: false),
      (num: 8, white: 'Bb3', black: 'b5', starBlack: true),
      (num: 9, white: 'Nbd2', black: 'Re8', starBlack: false),
    ];

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            BrutalistTopBar(
              title: s.gameAnalysis,
              showBack: true,
              trailing: IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const MatchFinishedScreen(),
                    ),
                  );
                },
                icon: Icon(Icons.more_vert, color: p.textPrimary, size: 20),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // EVALUATION Card (`+1.35 Advantage White`)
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
                                Text(
                                  '+1.35',
                                  style: AppTypography.display(
                                    size: 38,
                                    color: p.textPrimary,
                                  ),
                                ),
                                Text(
                                  s.advantageWhite,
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
                              values: const [0.1, 0.4, 0.2, 0.8, 1.1, 0.9, 1.35],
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

                    // SUGGESTED MOVE Card (`★ Bc4 Good Move` + Isometric board)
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
                                    Text(
                                      'Bc4',
                                      style: AppTypography.display(
                                        size: 28,
                                        color: p.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  s.goodMove,
                                  style: AppTypography.body(
                                    size: 11,
                                    color: p.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                BrutalistButton(
                                  label: s.viewAllSuggestions,
                                  showArrow: false,
                                  height: 34,
                                  onPressed: () {},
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

                    // MOVE HISTORY 2-column table
                    BrutalistCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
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
                          ...moves.map(
                            (m) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 24,
                                    child: Text(
                                      '${m.num}.',
                                      style: AppTypography.body(
                                        size: 12,
                                        tabular: true,
                                        color: p.textSecondary,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      m.white,
                                      style: AppTypography.body(
                                        size: 12.5,
                                        weight: 600,
                                        color: p.textPrimary,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Row(
                                      children: [
                                        if (m.starBlack) ...[
                                          Icon(
                                            Icons.star_border,
                                            size: 13,
                                            color: p.textPrimary,
                                          ),
                                          const SizedBox(width: 4),
                                        ],
                                        Text(
                                          m.black,
                                          style: AppTypography.body(
                                            size: 12.5,
                                            weight: 500,
                                            color: p.textPrimary,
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
                    ),
                    const SizedBox(height: 12),

                    // `<` | ANALYSIS BOARD | `>` Bar
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            border: Border.all(color: p.border, width: 1),
                          ),
                          child: IconButton(
                            onPressed: () {},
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
                            onPressed: () => Navigator.of(context).pop(),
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
                            onPressed: () {},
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
            _GameBottomToolbar(
              onAnalysis: () {},
              onUndo: () {},
              onFinish: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const MatchFinishedScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Slide 5 — Screen 15: Match Finished (`YOU WIN!`, `RATING EARNED +18`, `GAME SUMMARY`).
class MatchFinishedScreen extends StatelessWidget {
  const MatchFinishedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Dark hero victory banner
              Container(
                color: AppColors.jetBlack,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(width: 36),
                        Text(
                          s.matchFinished,
                          style: AppTypography.body(
                            size: 12,
                            weight: 600,
                            letterSpacing: 1.4,
                            color: AppColors.pureWhite,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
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
                                  s.youWinLeft,
                                  style: AppTypography.display(
                                    size: 56,
                                    color: AppColors.pureWhite,
                                  ),
                                ),
                                const SizedBox(width: 90),
                                Text(
                                  s.youWinRight,
                                  style: AppTypography.display(
                                    size: 56,
                                    color: AppColors.pureWhite,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SculptedChessPiece(
                            type: ChessPieceType.king,
                            side: PieceSide.white,
                            size: 124,
                            withConfetti: true,
                          ),
                          Positioned(
                            left: 0,
                            bottom: 4,
                            child: Text(
                              s.greatGameSubtitle,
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
                    // 2 stat cards: RATING EARNED | PERFORMANCE
                    Row(
                      children: [
                        Expanded(
                          child: BrutalistCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              children: [
                                Text(
                                  s.ratingEarned,
                                  style: AppTypography.body(
                                    size: 9.5,
                                    weight: 700,
                                    color: p.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '+18',
                                  style: AppTypography.display(
                                    size: 36,
                                    color: p.textPrimary,
                                  ),
                                ),
                                Text(
                                  '1460 → 1478',
                                  style: AppTypography.body(
                                    size: 11,
                                    tabular: true,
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
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              children: [
                                Text(
                                  s.performanceLabel,
                                  style: AppTypography.body(
                                    size: 9.5,
                                    weight: 700,
                                    color: p.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '92.4%',
                                  style: AppTypography.display(
                                    size: 36,
                                    color: p.textPrimary,
                                  ),
                                ),
                                Text(
                                  s.excellent,
                                  style: AppTypography.body(
                                    size: 11,
                                    color: p.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // GAME SUMMARY comparison table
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
                              const PlayerAvatar(initials: 'Y', size: 34),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.you,
                                    style: AppTypography.body(
                                      size: 12,
                                      weight: 600,
                                      color: p.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    '1478',
                                    style: AppTypography.body(
                                      size: 11,
                                      tabular: true,
                                      color: p.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    s.win,
                                    style: AppTypography.body(
                                      size: 9.5,
                                      weight: 700,
                                      color: p.positive,
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Column(
                                children: [
                                  Text(
                                    '1 - 0',
                                    style: AppTypography.display(
                                      size: 26,
                                      color: p.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    s.win,
                                    style: AppTypography.body(
                                      size: 9,
                                      weight: 700,
                                      color: p.positive,
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'Daniel Kim',
                                    style: AppTypography.body(
                                      size: 12,
                                      weight: 600,
                                      color: p.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    '1450',
                                    style: AppTypography.body(
                                      size: 11,
                                      tabular: true,
                                      color: p.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    s.defeated,
                                    style: AppTypography.body(
                                      size: 9.5,
                                      weight: 700,
                                      color: p.negative,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 8),
                              const PlayerAvatar(initials: 'DK', size: 34),
                            ],
                          ),
                          const Divider(height: 20),
                          _SummaryRow(
                            left: '92.4%',
                            label: s.accuracy,
                            right: '78.6%',
                          ),
                          _SummaryRow(
                            left: '3',
                            label: s.brilliantMoves,
                            right: '1',
                          ),
                          _SummaryRow(
                            left: '1',
                            label: s.blunders,
                            right: '2',
                          ),
                          _SummaryRow(
                            left: '36',
                            label: s.movesLabel,
                            right: '36',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    BrutalistButton(
                      label: s.shareResult,
                      trailingIcon: Icons.share_outlined,
                      onPressed: () {},
                    ),
                    const SizedBox(height: 10),
                    BrutalistButton(
                      label: s.playAgain,
                      outlined: true,
                      trailingIcon: Icons.refresh,
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute<void>(
                            builder: (_) => const LiveMatchScreen(),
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
