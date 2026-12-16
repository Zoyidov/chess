import 'package:flutter/material.dart';

import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chess_artwork.dart';

/// Slide 7 — Screen 19: Puzzle of the Day (`CHESS PUZZLES`, `12 DAY STREAK`, `PUZZLE STATISTICS`).
class PuzzleOfTheDayScreen extends StatelessWidget {
  const PuzzleOfTheDayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;

    const List<String> days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                BrandHeaderLogo(line1: s.puzzlesBrand1, line2: s.puzzlesBrand2),
                Row(
                  children: [
                    IconButton(
                      onPressed: () {},
                      icon: Icon(
                        Icons.notifications_none,
                        size: 22,
                        color: p.textPrimary,
                      ),
                    ),
                    InkWell(
                      onTap: () => showQuickSystemMenu(context),
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: BrutalistGridIcon(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.puzzleOfTheDay,
                        style: AppTypography.display(
                          size: 40,
                          height: 0.94,
                          color: p.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s.puzzleOfTheDaySub,
                        style: AppTypography.body(
                          size: 11.5,
                          color: p.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SculptedChessPiece(
                  type: ChessPieceType.king,
                  side: PieceSide.black,
                  size: 86,
                  withPlinth: true,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Dark Featured Card (`MAY 12 MONDAY`, `TODAY'S PUZZLE`, `Medium`, Mini Board)
            BrutalistCard(
              inverted: true,
              padding: const EdgeInsets.all(14),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ActivePuzzleScreen(),
                  ),
                );
              },
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.may,
                        style: AppTypography.body(
                          size: 10,
                          weight: 600,
                          color: p.heroTextSecondary,
                        ),
                      ),
                      Text(
                        '12',
                        style: AppTypography.display(
                          size: 46,
                          height: 0.92,
                          color: p.heroTextPrimary,
                        ),
                      ),
                      Text(
                        s.monday,
                        style: AppTypography.body(
                          size: 9,
                          color: p.heroTextSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.todaysPuzzle,
                          style: AppTypography.body(
                            size: 10,
                            weight: 700,
                            color: p.heroTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.todaysPuzzleDesc,
                          style: AppTypography.body(
                            size: 10.5,
                            color: p.heroTextSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.bar_chart,
                              size: 14,
                              color: Colors.white70,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              s.medium,
                              style: AppTypography.body(
                                size: 10.5,
                                weight: 600,
                                color: p.heroTextPrimary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  MiniChessBoard(
                    size: 74,
                    boardTheme: settings.boardTheme,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 12 DAY STREAK Card
            BrutalistCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: p.strongBorder, width: 2),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '12',
                          style: AppTypography.display(
                            size: 24,
                            height: 1.0,
                            color: p.textPrimary,
                          ),
                        ),
                        Text(
                          s.dayStreak,
                          textAlign: TextAlign.center,
                          style: AppTypography.body(
                            size: 6.5,
                            weight: 700,
                            color: p.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.keepItUp,
                          style: AppTypography.body(
                            size: 13.5,
                            weight: 700,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          s.keepStreakDesc,
                          style: AppTypography.body(
                            size: 10.5,
                            color: p.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(days.length, (i) {
                            final bool checked = i < 5;
                            return Column(
                              children: [
                                Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: checked
                                        ? p.invertedFill
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: checked ? p.invertedFill : p.border,
                                      width: 1,
                                    ),
                                  ),
                                  child: checked
                                      ? Icon(
                                          Icons.check,
                                          size: 10,
                                          color: p.invertedText,
                                        )
                                      : null,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  days[i],
                                  style: AppTypography.body(
                                    size: 8.5,
                                    color: p.textSecondary,
                                  ),
                                ),
                              ],
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            Text(
              s.puzzleStats,
              style: AppTypography.body(
                size: 10,
                weight: 700,
                letterSpacing: 0.9,
                color: p.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            BrutalistCard(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              child: Row(
                children: [
                  _PuzzleStatCell(value: '421', label: s.solved),
                  _PuzzleStatCell(value: '85%', label: s.accuracy),
                  _PuzzleStatCell(value: '12:45', label: s.avgTime),
                  _PuzzleStatCell(value: '1201', label: s.ratingLabel),
                ],
              ),
            ),
            const SizedBox(height: 14),
            BrutalistButton(
              label: s.startPuzzle,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ActivePuzzleScreen(),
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

class _PuzzleStatCell extends StatelessWidget {
  const _PuzzleStatCell({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: AppTypography.display(
              size: 24,
              color: p.textPrimary,
            ),
          ),
          Text(
            label,
            style: AppTypography.body(size: 9.5, color: p.textSecondary),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Slide 7 — Screen 20: Active Puzzle (`PUZZLE #421`).
class ActivePuzzleScreen extends StatefulWidget {
  const ActivePuzzleScreen({super.key});

  @override
  State<ActivePuzzleScreen> createState() => _ActivePuzzleScreenState();
}

class _ActivePuzzleScreenState extends State<ActivePuzzleScreen> {
  late List<BoardPiece?> _board;
  int? _selected;
  int _moveCount = 0;

  @override
  void initState() {
    super.initState();
    _board = italianMidgameBoard();
  }

  void _onSquareTap(int index) {
    setState(() {
      if (_selected == null) {
        if (_board[index] != null) _selected = index;
        return;
      }
      if (_selected == index) {
        _selected = null;
        return;
      }
      _board[index] = _board[_selected!];
      _board[_selected!] = null;
      _selected = null;
      _moveCount++;
      if (_moveCount >= 3) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => const PuzzleCompleteScreen(),
              ),
            );
          }
        });
      }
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
              title: s.puzzleNumber,
              showBack: true,
              trailing: IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const PuzzleCompleteScreen(),
                    ),
                  );
                },
                icon: Icon(Icons.more_vert, color: p.textPrimary, size: 20),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Top strip: MOVES 0/3 | RATING 1201 | TIME 00:12
                    BrutalistCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.movesCaps,
                                style: AppTypography.body(
                                  size: 8.5,
                                  color: p.textSecondary,
                                ),
                              ),
                              Text(
                                '$_moveCount / 3',
                                style: AppTypography.display(
                                  size: 22,
                                  color: p.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              Text(
                                s.ratingCaps,
                                style: AppTypography.body(
                                  size: 8.5,
                                  color: p.textSecondary,
                                ),
                              ),
                              Text(
                                '1201',
                                style: AppTypography.display(
                                  size: 22,
                                  color: p.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                s.timeCaps,
                                style: AppTypography.body(
                                  size: 8.5,
                                  color: p.textSecondary,
                                ),
                              ),
                              Text(
                                '00:12',
                                style: AppTypography.display(
                                  size: 22,
                                  color: p.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    ChessBoardWidget(
                      board: _board,
                      boardTheme: settings.boardTheme,
                      selectedSquare: _selected,
                      onSquareTap: _onSquareTap,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      s.whiteToMoveAndWin,
                      textAlign: TextAlign.center,
                      style: AppTypography.body(
                        size: 12.5,
                        weight: 500,
                        color: p.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 3-button bottom bar: HINT (3), UNDO, RESET
                    Row(
                      children: [
                        Expanded(
                          child: BrutalistCard(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            onTap: () {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute<void>(
                                  builder: (_) => const PuzzleCompleteScreen(),
                                ),
                              );
                            },
                            child: Column(
                              children: [
                                Icon(
                                  Icons.lightbulb_outline,
                                  size: 20,
                                  color: p.textPrimary,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${s.hint} (3)',
                                  style: AppTypography.body(
                                    size: 10,
                                    weight: 600,
                                    color: p.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: BrutalistCard(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            onTap: () => setState(() {
                              _selected = null;
                              if (_moveCount > 0) _moveCount--;
                            }),
                            child: Column(
                              children: [
                                Icon(Icons.undo, size: 20, color: p.textPrimary),
                                const SizedBox(height: 4),
                                Text(
                                  s.undo,
                                  style: AppTypography.body(
                                    size: 10,
                                    weight: 600,
                                    color: p.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: BrutalistCard(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            onTap: () => setState(() {
                              _board = italianMidgameBoard();
                              _selected = null;
                              _moveCount = 0;
                            }),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.refresh,
                                  size: 20,
                                  color: p.textPrimary,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  s.reset,
                                  style: AppTypography.body(
                                    size: 10,
                                    weight: 600,
                                    color: p.textPrimary,
                                  ),
                                ),
                              ],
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

/// Slide 7 — Screen 21: Puzzle Complete (`WELL DONE!`).
class PuzzleCompleteScreen extends StatelessWidget {
  const PuzzleCompleteScreen({super.key});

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
            BrutalistTopBar(title: s.puzzleComplete, showBack: true),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(
                      child: SculptedChessPiece(
                        type: ChessPieceType.king,
                        side: PieceSide.black,
                        size: 112,
                        withConfetti: true,
                      ),
                    ),
                    Text(
                      s.wellDone,
                      textAlign: TextAlign.center,
                      style: AppTypography.display(
                        size: 40,
                        color: p.textPrimary,
                      ),
                    ),
                    Text(
                      s.solvedPuzzleSub,
                      textAlign: TextAlign.center,
                      style: AppTypography.body(
                        size: 12,
                        color: p.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 3-stat cards
                    Row(
                      children: [
                        Expanded(
                          child: BrutalistCard(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              children: [
                                Text(
                                  s.accuracy.toUpperCase(),
                                  style: AppTypography.body(
                                    size: 8.5,
                                    color: p.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '92%',
                                  style: AppTypography.display(
                                    size: 28,
                                    color: p.textPrimary,
                                  ),
                                ),
                                Text(
                                  s.excellent,
                                  style: AppTypography.body(
                                    size: 9.5,
                                    color: p.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: BrutalistCard(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              children: [
                                Text(
                                  s.timeTaken,
                                  style: AppTypography.body(
                                    size: 8.5,
                                    color: p.textSecondary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '00:48',
                                  style: AppTypography.display(
                                    size: 28,
                                    color: p.textPrimary,
                                  ),
                                ),
                                Text(
                                  'Best: 00:38',
                                  style: AppTypography.body(
                                    size: 9.5,
                                    color: p.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: BrutalistCard(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              children: [
                                Text(
                                  s.ratingGained,
                                  style: AppTypography.body(
                                    size: 8.5,
                                    color: p.textSecondary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '+18',
                                  style: AppTypography.display(
                                    size: 28,
                                    color: p.positive,
                                  ),
                                ),
                                Text(
                                  '1219 (+18)',
                                  style: AppTypography.body(
                                    size: 9.5,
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

                    // Dark 3-column bar
                    BrutalistCard(
                      inverted: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.solvedMoves,
                                  style: AppTypography.body(
                                    size: 8.5,
                                    color: p.heroTextSecondary,
                                  ),
                                ),
                                Text(
                                  '3',
                                  style: AppTypography.display(
                                    size: 26,
                                    color: p.heroTextPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.bestMove,
                                  style: AppTypography.body(
                                    size: 8.5,
                                    color: p.heroTextSecondary,
                                  ),
                                ),
                                Text(
                                  '3 ★',
                                  style: AppTypography.display(
                                    size: 26,
                                    color: p.heroTextPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.difficultyCaps,
                                  style: AppTypography.body(
                                    size: 8.5,
                                    color: p.heroTextSecondary,
                                  ),
                                ),
                                Text(
                                  s.medium,
                                  style: AppTypography.display(
                                    size: 24,
                                    color: p.heroTextPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // NEXT PUZZLE Card
                    BrutalistCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.nextPuzzle,
                                  style: AppTypography.body(
                                    size: 11,
                                    weight: 700,
                                    color: p.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  s.nextPuzzleDesc,
                                  style: AppTypography.body(
                                    size: 11,
                                    color: p.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                BrutalistButton(
                                  label: s.nextPuzzle,
                                  height: 38,
                                  onPressed: () {
                                    Navigator.of(context).pushReplacement(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            const ActivePuzzleScreen(),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          MiniChessBoard(
                            size: 82,
                            boardTheme: settings.boardTheme,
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
    );
  }
}
