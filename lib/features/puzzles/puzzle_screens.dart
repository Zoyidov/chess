import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/chess/chess_game.dart';
import '../../core/chess/puzzles.dart';
import '../../core/localization/app_strings.dart';
import '../../core/localization/stats_strings.dart';
import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_icons.dart';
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
    final DateTime now = DateTime.now();
    final int dailyIdx = dailyPuzzleIndex(now);
    final ChessPuzzle daily = kPuzzles[dailyIdx];
    final int streak = settings.puzzleDayStreak(now);
    final List<DateTime> days = [
      for (int i = 6; i >= 0; i--) DateTime(now.year, now.month, now.day - i),
    ];
    final int? accuracy = settings.puzzleAccuracy;
    final Duration? avgTime = settings.puzzleAverageTime;
    void openDaily() => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ActivePuzzleScreen(puzzleIndex: dailyIdx),
      ),
    );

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

            // Today's puzzle: the same one for everyone on this date.
            BrutalistCard(
              key: const ValueKey('puzzle-of-day'),
              inverted: true,
              padding: const EdgeInsets.all(14),
              onTap: openDaily,
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.stats.monthShort(now),
                        style: AppTypography.body(
                          size: 10,
                          weight: 600,
                          color: p.heroTextSecondary,
                        ),
                      ),
                      Text(
                        '${now.day}',
                        style: AppTypography.display(
                          size: 46,
                          height: 0.92,
                          color: p.heroTextPrimary,
                        ),
                      ),
                      Text(
                        s.stats.weekday(now),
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
                          s.stats.mateIn(daily.mateIn),
                          style: AppTypography.body(
                            size: 10,
                            weight: 700,
                            color: p.heroTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.stats.mateInDesc(
                            daily.sideToMove == PieceSide.white,
                            daily.rating,
                          ),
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
                              puzzleDifficultyName(s, daily.difficulty),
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
                    board: ChessPosition.fromFen(daily.fen).board,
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
                          '$streak',
                          key: const ValueKey('puzzle-streak'),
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
                          streak > 0 ? s.keepItUp : s.stats.startStreak,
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
                            final bool checked = settings.solvedPuzzleOn(
                              days[i],
                            );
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
                                      color: checked
                                          ? p.invertedFill
                                          : p.border,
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
                                  s.stats.weekday(days[i]).substring(0, 1),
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
                  _PuzzleStatCell(
                    value: '${context.settings.puzzlesSolved}',
                    label: s.solved,
                  ),
                  _PuzzleStatCell(
                    value: accuracy == null ? '—' : '$accuracy%',
                    label: s.accuracy,
                  ),
                  _PuzzleStatCell(
                    value: avgTime == null ? '—' : _puzzleClock(avgTime),
                    label: s.avgTime,
                  ),
                  _PuzzleStatCell(
                    value: '${context.settings.puzzleRating}',
                    label: s.ratingLabel,
                  ),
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
            style: AppTypography.display(size: 24, color: p.textPrimary),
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
String _puzzleClock(Duration d) {
  final int t = d.inSeconds;
  return '${(t ~/ 60).toString().padLeft(2, '0')}:${(t % 60).toString().padLeft(2, '0')}';
}

String puzzleDifficultyName(AppStrings s, PuzzleDifficulty d) => switch (d) {
  PuzzleDifficulty.easy => s.easy,
  PuzzleDifficulty.medium => s.medium,
  PuzzleDifficulty.hard => s.hard,
};

/// Moves are checked by a mate solver,
/// so any move that keeps the forced mate is accepted.
class ActivePuzzleScreen extends StatefulWidget {
  const ActivePuzzleScreen({super.key, this.puzzleIndex});

  /// Index into [kPuzzles]; defaults to the next unsolved one in settings.
  final int? puzzleIndex;

  @override
  State<ActivePuzzleScreen> createState() => _ActivePuzzleScreenState();
}

class _ActivePuzzleScreenState extends State<ActivePuzzleScreen> {
  PuzzleSession? _session;
  late int _index;
  int? _selected;
  Set<int> _targets = <int>{};
  Set<int> _hint = <int>{};
  String? _message;
  bool _messageIsError = false;
  bool _busy = false;
  int _hintsLeft = 3;
  final Stopwatch _watch = Stopwatch();

  /// Ticks once a second so only the clock text rebuilds, not the board.
  final ValueNotifier<int> _clockTick = ValueNotifier<int>(0);
  Timer? _ticker;
  int _request = 0;

  PuzzleSession get _s => _session!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_session != null) return;
    _index =
        (widget.puzzleIndex ?? context.settings.puzzleIndex) % kPuzzles.length;
    _session = PuzzleSession(kPuzzles[_index]);
    _watch.start();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      _clockTick.value++;
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _clockTick.dispose();
    _request++;
    super.dispose();
  }

  void _say(String? text, {bool error = false}) {
    _message = text;
    _messageIsError = error;
  }

  void _onSquareTap(int sq) {
    if (_busy || _s.solved) return;
    final ChessPosition pos = _s.game.position;
    if (pos.sideToMove != _s.solverSide) return;
    if (_selected != null && _targets.contains(sq)) {
      final List<ChessMove> moves = pos
          .legalMovesFrom(_selected!)
          .where((m) => m.to == sq)
          .toList();
      // Puzzles promote to a queen unless a knight is the only mate.
      final ChessMove move = moves.firstWhere(
        (m) => m.promotion == null || m.promotion == ChessPieceType.queen,
        orElse: () => moves.first,
      );
      _submit(move);
      return;
    }
    setState(() {
      final BoardPiece? piece = pos[sq];
      if (piece != null && piece.side == pos.sideToMove && _selected != sq) {
        _selected = sq;
        _targets = pos.legalMovesFrom(sq).map((m) => m.to).toSet();
      } else {
        _selected = null;
        _targets = <int>{};
      }
    });
  }

  Future<void> _submit(ChessMove move) async {
    final AppStrings str = context.strings;
    final int req = ++_request;
    final String fen = _s.game.position.fen;
    final int remaining = _s.movesRemaining;
    final (bool, String?)? quick = _s.quickJudge(move.uci);
    // Show the move straight away; a wrong one slides back afterwards.
    setState(() {
      _busy = true;
      _selected = null;
      _targets = <int>{};
      _hint = <int>{};
      _say(null);
      _s.game.play(move);
    });
    final (bool, String?) verdict =
        quick ??
        (kIsWeb
            ? PuzzleSession.judge((fen, move.uci, remaining))
            : await compute(PuzzleSession.judge, (fen, move.uci, remaining)));
    if (!mounted || req != _request) return;
    if (!verdict.$1) {
      setState(() {
        _s.mistakes++;
        _say(str.wrongMove, error: true);
      });
      await Future<void>.delayed(const Duration(milliseconds: 550));
      if (!mounted || req != _request) return;
      setState(() {
        _s.game.undo();
        _busy = false;
      });
      return;
    }
    setState(() {
      _s.movesMade++;
      _say(str.correctMove);
    });
    if (_s.solved) {
      _finish();
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted || req != _request) return;
    final ChessMove? reply = verdict.$2 == null
        ? null
        : _s.game.position.parseMove(verdict.$2!);
    setState(() {
      if (reply != null) _s.game.play(reply);
      _busy = false;
    });
  }

  void _finish() {
    _watch.stop();
    _ticker?.cancel();
    final AppSettingsController settings = context.settings;
    final int gain = puzzleRatingGain(
      _s.puzzle,
      mistakes: _s.mistakes,
      hints: _s.hintsUsed,
    );
    final int ratingBefore = settings.puzzleRating;
    settings.recordPuzzleSolved(
      gain,
      time: _watch.elapsed,
      moves: _s.movesMade,
      mistakes: _s.mistakes,
    );
    settings.setPuzzleIndex((_index + 1) % kPuzzles.length);
    final PuzzleResult result = PuzzleResult(
      puzzle: _s.puzzle,
      time: _watch.elapsed,
      movesMade: _s.movesMade,
      mistakes: _s.mistakes,
      hintsUsed: _s.hintsUsed,
      firstMove: _s.solverMoves.first,
      ratingBefore: ratingBefore,
      ratingGain: gain,
      nextIndex: (_index + 1) % kPuzzles.length,
    );
    Future<void>.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => PuzzleCompleteScreen(result: result),
        ),
      );
    });
  }

  Future<void> _showHint() async {
    final AppStrings str = context.strings;
    if (_busy || _s.solved) return;
    if (_hintsLeft == 0) {
      setState(() => _say(str.noHintsLeft, error: true));
      return;
    }
    final int req = ++_request;
    setState(() => _busy = true);
    final String fen = _s.game.position.fen;
    final int remaining = _s.movesRemaining;
    final String? uci =
        _s.quickHint ??
        (kIsWeb
            ? PuzzleSession.hint((fen, remaining))
            : await compute(PuzzleSession.hint, (fen, remaining)));
    if (!mounted || req != _request) return;
    setState(() {
      _busy = false;
      final ChessMove? m = uci == null ? null : _s.game.position.parseMove(uci);
      if (m != null) {
        _hintsLeft--;
        _s.hintsUsed++;
        _hint = {m.from};
        _say(null);
      }
    });
  }

  void _undo() {
    // While a move is being checked or answered, let it finish first.
    if (_busy) return;
    _request++;
    setState(() {
      _busy = false;
      _s.undo();
      _selected = null;
      _targets = <int>{};
      _hint = <int>{};
      _say(null);
    });
  }

  void _reset() {
    _request++;
    setState(() {
      _busy = false;
      _s.reset();
      _selected = null;
      _targets = <int>{};
      _hint = <int>{};
      _say(null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;
    final ChessPuzzle puzzle = _s.puzzle;
    final ChessPosition pos = _s.game.position;
    final PlayedMove? last = _s.game.lastMove;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            BrutalistTopBar(
              title: s.puzzleNumber.replaceFirst(
                RegExp(r'#\d+'),
                '#${puzzle.id}',
              ),
              showBack: true,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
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
                                '${_s.movesMade} / ${puzzle.mateIn}',
                                key: const ValueKey('puzzle-moves'),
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
                                '${settings.puzzleRating}',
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
                              ValueListenableBuilder<int>(
                                valueListenable: _clockTick,
                                builder: (context, _, _) => Text(
                                  _puzzleClock(_watch.elapsed),
                                  style: AppTypography.display(
                                    size: 22,
                                    color: p.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    ChessBoardWidget(
                      key: const ValueKey('puzzle-board'),
                      board: pos.board,
                      boardTheme: settings.boardTheme,
                      selectedSquare: _selected,
                      legalTargets: _targets,
                      lastMoveFrom: last?.move.from,
                      lastMoveTo: last?.move.to,
                      checkSquare: pos.isInCheck()
                          ? pos.kingSquare(pos.sideToMove)
                          : null,
                      hintSquares: _hint,
                      flipped: _s.solverSide == PieceSide.black,
                      onSquareTap: _onSquareTap,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '${_s.solverSide == PieceSide.white ? s.whiteToMoveAndWin : s.blackToMoveAndWin} · '
                      '${s.mateInMoves(puzzle.mateIn)}',
                      textAlign: TextAlign.center,
                      style: AppTypography.body(
                        size: 12.5,
                        weight: 500,
                        color: p.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 18,
                      child: Text(
                        _message ?? '',
                        key: const ValueKey('puzzle-message'),
                        textAlign: TextAlign.center,
                        style: AppTypography.body(
                          size: 12,
                          weight: 700,
                          color: _messageIsError ? p.negative : p.positive,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: BrutalistCard(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            onTap: _showHint,
                            child: Column(
                              children: [
                                BrutalIcon(
                                  BrutalGlyph.bulb,
                                  size: 20,
                                  color: p.textPrimary,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${s.hint} ($_hintsLeft)',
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
                            onTap: _undo,
                            child: Column(
                              children: [
                                BrutalIcon(
                                  BrutalGlyph.undo,
                                  size: 20,
                                  color: p.textPrimary,
                                ),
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
                            onTap: _reset,
                            child: Column(
                              children: [
                                BrutalIcon(
                                  BrutalGlyph.reset,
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

/// What happened in a solved puzzle.
class PuzzleResult {
  const PuzzleResult({
    required this.puzzle,
    required this.time,
    required this.movesMade,
    required this.mistakes,
    required this.hintsUsed,
    required this.firstMove,
    required this.ratingBefore,
    required this.ratingGain,
    required this.nextIndex,
  });

  final ChessPuzzle puzzle;
  final Duration time;
  final int movesMade;
  final int mistakes;
  final int hintsUsed;
  final String firstMove;
  final int ratingBefore;
  final int ratingGain;
  final int nextIndex;

  int get accuracy => (movesMade * 100 / (movesMade + mistakes)).round();
}

/// Slide 7 — Screen 21: Puzzle Complete (`WELL DONE!`).
class PuzzleCompleteScreen extends StatelessWidget {
  const PuzzleCompleteScreen({super.key, required this.result});

  /// The solved puzzle.
  final PuzzleResult result;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;
    final PuzzleResult r = result;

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
                                  '${r.accuracy}%',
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
                                  _puzzleClock(r.time),
                                  style: AppTypography.display(
                                    size: 28,
                                    color: p.textPrimary,
                                  ),
                                ),
                                Text(
                                  s.mistakesCount(r.mistakes),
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
                                  '+${r.ratingGain}',
                                  style: AppTypography.display(
                                    size: 28,
                                    color: p.positive,
                                  ),
                                ),
                                Text(
                                  '${r.ratingBefore + r.ratingGain} (+${r.ratingGain})',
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
                                  '${r.movesMade}',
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
                                  r.firstMove,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.display(
                                    size: 22,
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
                                  puzzleDifficultyName(s, r.puzzle.difficulty),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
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
                                        builder: (_) => ActivePuzzleScreen(
                                          puzzleIndex: r.nextIndex,
                                        ),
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
