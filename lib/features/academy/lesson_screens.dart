import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/chess/chess_game.dart';
import '../../core/chess/lessons.dart';
import '../../core/localization/app_strings.dart';
import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chess_artwork.dart';
import 'academy_screens.dart';

String topicName(AppStrings s, LessonTopic topic) => switch (topic) {
  LessonTopic.opening => s.opening,
  LessonTopic.middlegame => s.middleGame,
  LessonTopic.endgame => s.endgame,
};

extension TriText on BuildContext {
  String tr(Tri t) => t.pick(settings.locale.code);
}

/// The first lesson not finished yet, or the first lesson when all are done.
Lesson nextLesson(AppSettingsController settings) => kLessons.firstWhere(
  (l) => !settings.isLessonDone(l.id),
  orElse: () => kLessons.first,
);

/// Lesson after [lesson] in course order, or null at the end.
Lesson? lessonAfter(Lesson lesson) {
  final int i = kLessons.indexOf(lesson);
  return i >= 0 && i + 1 < kLessons.length ? kLessons[i + 1] : null;
}

String lessonMetaText(BuildContext context, Lesson lesson) {
  final List<Lesson> inTopic = lessonsOf(lesson.topic);
  final AppStrings s = context.strings;
  final String topic = topicName(s, lesson.topic);
  return s.lessonMeta(
    topic.substring(0, 1) + topic.substring(1).toLowerCase(),
    inTopic.indexOf(lesson) + 1,
    inTopic.length,
  );
}

/// Opens [lesson] in the player.
void openLesson(BuildContext context, Lesson lesson, {bool replace = false}) {
  final Route<void> route = PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (_, _, _) => LessonPlayerScreen(lesson: lesson),
    transitionsBuilder: (_, animation, _, child) {
      final Animation<double> curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.06),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
  if (replace) {
    Navigator.of(context).pushReplacement(route);
  } else {
    Navigator.of(context).push(route);
  }
}

/// Lessons of one topic, with what is finished.
class LessonTopicScreen extends StatelessWidget {
  const LessonTopicScreen({super.key, required this.topic});

  final LessonTopic topic;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;
    final List<Lesson> lessons = lessonsOf(topic);
    final int done = lessons.where((l) => settings.isLessonDone(l.id)).length;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            BrutalistTopBar(title: topicName(s, topic), showBack: true),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
                children: [
                  Text(
                    s.lessonsDoneOf(done, lessons.length),
                    style: AppTypography.body(
                      size: 12,
                      weight: 600,
                      color: p.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _ProgressBar(
                    value: lessons.isEmpty ? 0 : done / lessons.length,
                    color: p.textPrimary,
                    background: p.border,
                  ),
                  const SizedBox(height: 16),
                  for (int i = 0; i < lessons.length; i++)
                    _AppearIn(
                      delay: Duration(milliseconds: 60 * i),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: BrutalistCard(
                          key: ValueKey<String>('lesson-${lessons[i].id}'),
                          padding: const EdgeInsets.all(14),
                          onTap: () => openLesson(context, lessons[i]),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: settings.isLessonDone(lessons[i].id)
                                      ? p.invertedFill
                                      : p.surface,
                                  border: Border.all(color: p.strongBorder),
                                ),
                                child: settings.isLessonDone(lessons[i].id)
                                    ? Icon(
                                        Icons.check,
                                        size: 18,
                                        color: p.invertedText,
                                      )
                                    : Text(
                                        '${i + 1}'.padLeft(2, '0'),
                                        style: AppTypography.body(
                                          size: 12,
                                          weight: 700,
                                          color: p.textPrimary,
                                        ),
                                      ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      context.tr(lessons[i].title),
                                      style: AppTypography.body(
                                        size: 14,
                                        weight: 700,
                                        color: p.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      context.tr(lessons[i].summary),
                                      style: AppTypography.body(
                                        size: 11,
                                        color: p.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '+${lessons[i].xp} XP',
                                style: AppTypography.body(
                                  size: 10.5,
                                  weight: 700,
                                  color: p.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.arrow_forward,
                                size: 16,
                                color: p.textPrimary,
                              ),
                            ],
                          ),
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
}

/// Plays one lesson: theory steps and board exercises checked by the engine.
class LessonPlayerScreen extends StatefulWidget {
  const LessonPlayerScreen({super.key, required this.lesson});

  final Lesson lesson;

  @override
  State<LessonPlayerScreen> createState() => _LessonPlayerScreenState();
}

class _LessonPlayerScreenState extends State<LessonPlayerScreen> {
  int _step = 0;
  late ChessGame _game;
  int _ply = 0;
  bool _stepDone = false;
  bool _busy = false;
  int? _selected;
  Set<int> _targets = <int>{};
  Set<int> _hint = <int>{};
  String? _message;
  bool _messageIsError = false;
  int _mistakes = 0;
  int _hints = 0;
  int _token = 0;
  final Stopwatch _watch = Stopwatch()..start();

  Lesson get lesson => widget.lesson;
  LessonStep get step => lesson.steps[_step];
  bool get _isLast => _step == lesson.steps.length - 1;

  @override
  void initState() {
    super.initState();
    _loadStep();
  }

  void _loadStep() {
    _token++;
    _game = ChessGame(fen: step.fen);
    _ply = 0;
    _stepDone = !step.isExercise;
    _busy = false;
    _selected = null;
    _targets = <int>{};
    _hint = <int>{};
    _message = null;
  }

  PieceSide get _studentSide => ChessPosition.fromFen(step.fen).sideToMove;

  void _onTap(int sq) {
    if (!step.isExercise || _stepDone || _busy) return;
    final ChessPosition pos = _game.position;
    if (pos.sideToMove != _studentSide) return;
    if (_selected != null && _targets.contains(sq)) {
      final List<ChessMove> moves = pos
          .legalMovesFrom(_selected!)
          .where((m) => m.to == sq)
          .toList();
      final ChessMove move = moves.firstWhere(
        (m) => m.promotion == null || m.promotion == ChessPieceType.queen,
        orElse: () => moves.first,
      );
      _play(move);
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

  Future<void> _play(ChessMove move) async {
    final AppStrings s = context.strings;
    final int token = ++_token;
    final ChessPosition before = _game.position;
    final ChessPosition after = before.makeMove(move);
    bool correct;
    String wrongText = s.notThisMove;
    if (step.kind == LessonStepKind.mate) {
      correct = after.isCheckmate;
      if (!correct) {
        wrongText = after.isStalemate ? s.thatIsStalemate : s.notMateYet;
      }
    } else {
      correct = acceptedMoves(
        step,
        _ply,
      ).any((String uci) => lessonMoveMatches(move, uci));
    }

    setState(() {
      _busy = true;
      _selected = null;
      _targets = <int>{};
      _hint = <int>{};
      _game.play(move);
    });

    if (!correct) {
      setState(() {
        _mistakes++;
        _say(wrongText, error: true);
      });
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (!mounted || token != _token) return;
      setState(() {
        _game.undo();
        _busy = false;
      });
      return;
    }

    _ply++;
    final bool lineDone =
        step.kind == LessonStepKind.mate || _ply >= step.line.length;
    if (lineDone) {
      setState(() {
        _stepDone = true;
        _busy = false;
        _say(s.exerciseDone);
      });
      return;
    }
    setState(() => _say(s.goodMoveKeepGoing));
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted || token != _token) return;
    final ChessMove? reply = _game.position.parseMove(step.line[_ply]);
    setState(() {
      if (reply != null) _game.play(reply);
      _ply++;
      _busy = false;
      if (_ply >= step.line.length) {
        _stepDone = true;
        _say(s.exerciseDone);
      }
    });
  }

  void _say(String? text, {bool error = false}) {
    _message = text;
    _messageIsError = error;
  }

  void _showHint() {
    if (!step.isExercise || _stepDone || _busy) return;
    final ChessPosition pos = _game.position;
    ChessMove? m;
    if (step.kind == LessonStepKind.mate) {
      m = findMateInOne(pos.fen);
    } else {
      for (final String uci in acceptedMoves(step, _ply)) {
        m = pos.parseMove(uci);
        if (m != null) break;
      }
    }
    if (m == null) return;
    setState(() {
      _hints++;
      _hint = <int>{m!.from, m.to};
    });
  }

  void _retry() {
    setState(_loadStep);
  }

  void _next() {
    if (!_stepDone) return;
    if (_isLast) {
      _finish();
      return;
    }
    setState(() {
      _step++;
      _loadStep();
    });
  }

  void _finish() {
    _watch.stop();
    final AppSettingsController settings = context.settings;
    final int xp = lessonXp(lesson, mistakes: _mistakes, hints: _hints);
    final int levelBefore = settings.academyLevel;
    settings.completeLesson(lesson.id, xp);
    final int earned = settings.lessonXp;
    final int exercises = lesson.exerciseCount;
    final LessonResult result = LessonResult(
      lesson: lesson,
      xpEarned: xp,
      totalXp: earned,
      accuracy: exercises == 0
          ? 100
          : (exercises * 100 / (exercises + _mistakes)).round(),
      mistakes: _mistakes,
      time: _watch.elapsed,
      levelUp: settings.academyLevel > levelBefore,
    );
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (_, _, _) => LessonCompleteScreen(result: result),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  Set<int> get _highlightSquares => <int>{
    for (final String name in step.highlight) squareFromName(name),
  };

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;
    final ChessPosition pos = _game.position;
    final PlayedMove? last = _game.lastMove;
    final bool exercise = step.isExercise;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            BrutalistTopBar(title: context.tr(lesson.title), showBack: true),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text(
                        s.stepOf(_step + 1, lesson.steps.length),
                        key: const ValueKey('lesson-step'),
                        style: AppTypography.body(
                          size: 10,
                          weight: 700,
                          color: p.textSecondary,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        exercise ? s.exerciseLabel : s.theoryLabel,
                        style: AppTypography.body(
                          size: 10,
                          weight: 700,
                          color: exercise ? p.positive : p.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _ProgressBar(
                    value: (_step + (_stepDone ? 1 : 0)) / lesson.steps.length,
                    color: p.textPrimary,
                    background: p.border,
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.04, 0),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: BrutalistCard(
                        key: ValueKey<int>(_step),
                        padding: const EdgeInsets.all(14),
                        child: Text(
                          context.tr(step.text),
                          key: const ValueKey('lesson-text'),
                          style: AppTypography.body(
                            size: 13,
                            height: 1.4,
                            color: p.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ChessBoardWidget(
                      key: const ValueKey('lesson-board'),
                      board: pos.board,
                      boardTheme: settings.boardTheme,
                      selectedSquare: _selected,
                      legalTargets: _targets,
                      lastMoveFrom: last?.move.from,
                      lastMoveTo: last?.move.to,
                      checkSquare: pos.isInCheck()
                          ? pos.kingSquare(pos.sideToMove)
                          : null,
                      hintSquares: _hint.isNotEmpty ? _hint : _highlightSquares,
                      flipped: _studentSide == PieceSide.black,
                      onSquareTap: exercise ? _onTap : null,
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 20,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Text(
                          _message ?? '',
                          key: ValueKey<String>(
                            'lesson-message-${_message ?? ''}',
                          ),
                          textAlign: TextAlign.center,
                          style: AppTypography.body(
                            size: 12.5,
                            weight: 700,
                            color: _messageIsError ? p.negative : p.positive,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (exercise)
                      Row(
                        children: [
                          Expanded(
                            child: BrutalistButton(
                              label: s.hint,
                              outlined: true,
                              showArrow: false,
                              height: 42,
                              trailingIcon: Icons.lightbulb_outline,
                              onPressed: _stepDone ? null : _showHint,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: BrutalistButton(
                              label: s.tryAgain,
                              outlined: true,
                              showArrow: false,
                              height: 42,
                              trailingIcon: Icons.refresh,
                              onPressed: _retry,
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 10),
                    AnimatedOpacity(
                      opacity: _stepDone ? 1 : 0.35,
                      duration: const Duration(milliseconds: 220),
                      child: AnimatedScale(
                        scale: _stepDone ? 1 : 0.97,
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutBack,
                        child: BrutalistButton(
                          key: const ValueKey('lesson-next'),
                          label: _isLast ? s.finishLesson : s.nextStep,
                          onPressed: _stepDone ? _next : null,
                        ),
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

/// What happened in a finished lesson.
class LessonResult {
  const LessonResult({
    required this.lesson,
    required this.xpEarned,
    required this.totalXp,
    required this.accuracy,
    required this.mistakes,
    required this.time,
    required this.levelUp,
  });

  final Lesson lesson;
  final int xpEarned;
  final int totalXp;
  final int accuracy;
  final int mistakes;
  final Duration time;
  final bool levelUp;
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({
    required this.value,
    required this.color,
    required this.background,
  });

  final double value;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 6,
      child: ColoredBox(
        color: background,
        child: Align(
          alignment: Alignment.centerLeft,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: value.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => FractionallySizedBox(
              widthFactor: v,
              heightFactor: 1,
              child: ColoredBox(color: color),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fades and lifts its child in once, after [delay].
class _AppearIn extends StatefulWidget {
  const _AppearIn({required this.child, this.delay = Duration.zero});

  final Widget child;
  final Duration delay;

  @override
  State<_AppearIn> createState() => _AppearInState();
}

class _AppearInState extends State<_AppearIn> {
  bool _shown = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.delay, () {
      if (mounted) setState(() => _shown = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _shown ? 1 : 0,
      duration: const Duration(milliseconds: 260),
      child: AnimatedSlide(
        offset: _shown ? Offset.zero : const Offset(0, 0.08),
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
