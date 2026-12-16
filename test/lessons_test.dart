import 'package:chess/core/chess/chess_engine.dart';
import 'package:chess/core/chess/lessons.dart';
import 'package:chess/core/localization/app_strings.dart';
import 'package:chess/core/state/app_settings.dart';
import 'package:chess/core/theme/app_theme.dart';
import 'package:chess/features/academy/academy_screens.dart';
import 'package:chess/features/academy/lesson_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

int _square(String name) =>
    (8 - int.parse(name[1])) * 8 + name.codeUnitAt(0) - 'a'.codeUnitAt(0);

ChessMove? _find(ChessPosition pos, String uci) {
  for (final ChessMove m in pos.legalMoves) {
    if (lessonMoveMatches(m, uci)) return m;
  }
  return null;
}

void main() {
  test('lesson ids are unique and every topic has lessons', () {
    final Set<String> ids = kLessons.map((l) => l.id).toSet();
    expect(ids.length, kLessons.length);
    for (final LessonTopic t in LessonTopic.values) {
      expect(lessonsOf(t), isNotEmpty);
    }
  });

  for (final Lesson lesson in kLessons) {
    test('lesson ${lesson.id} is playable', () {
      expect(lesson.exerciseCount, greaterThan(0));
      for (final LessonStep step in lesson.steps) {
        final ChessPosition start = ChessPosition.fromFen(step.fen);
        for (final String sq in step.highlight) {
          expect(_square(sq), inInclusiveRange(0, 63));
        }
        if (step.kind == LessonStepKind.mate) {
          expect(findMateInOne(step.fen), isNotNull, reason: step.fen);
          continue;
        }
        if (step.kind != LessonStepKind.line) continue;
        ChessPosition pos = start;
        for (int ply = 0; ply < step.line.length; ply++) {
          final List<String> options = acceptedMoves(step, ply);
          expect(options, isNotEmpty);
          // Every accepted alternative is legal, and the scripted reply
          // after it is legal too.
          for (final String uci in options) {
            final ChessMove? m = _find(pos, uci);
            expect(m, isNotNull, reason: '${lesson.id} ply $ply $uci');
            if (ply + 1 < step.line.length && ply.isEven) {
              final ChessPosition next = pos.makeMove(m!);
              expect(
                _find(next, acceptedMoves(step, ply + 1).first),
                isNotNull,
                reason: '${lesson.id} reply after $uci',
              );
            }
          }
          pos = pos.makeMove(_find(pos, options.first)!);
        }
      }
    });
  }

  test('xp drops with mistakes and hints but never below a quarter', () {
    final Lesson l = kLessons.first;
    expect(lessonXp(l, mistakes: 0, hints: 0), l.xp);
    expect(lessonXp(l, mistakes: 1, hints: 1), l.xp - 10);
    expect(lessonXp(l, mistakes: 50, hints: 0), l.xp ~/ 4);
  });

  test('completing a lesson records progress and levels up', () {
    final AppSettingsController c = AppSettingsController();
    expect(c.academyLevel, 1);
    c.completeLesson('a', 60);
    c.completeLesson('b', 60);
    expect(c.isLessonDone('a'), isTrue);
    expect(c.lessonXp, 120);
    expect(c.academyLevel, 2);
    c.completeLesson('a', 60); // A replay earns half.
    expect(c.lessonXp, 150);
  });

  Widget host(AppSettingsController c, Widget home) => AppSettingsScope(
    controller: c,
    child: MaterialApp(theme: AppTheme.light(), home: home),
  );

  Future<void> tapSquare(WidgetTester tester, int sq, bool flipped) async {
    final Rect r = tester.getRect(find.byKey(const ValueKey('board-surface')));
    final double cell = (r.width - 3) / 8;
    final int i = flipped ? 63 - sq : sq;
    await tester.tapAt(
      r.topLeft +
          Offset(1.5 + (i % 8 + 0.5) * cell, 1.5 + (i ~/ 8 + 0.5) * cell),
    );
    await tester.pump();
  }

  for (final Lesson lesson in kLessons) {
    testWidgets('lesson ${lesson.id} can be played to the end', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      final AppSettingsController c = AppSettingsController();
      await tester.pumpWidget(host(c, LessonPlayerScreen(lesson: lesson)));
      await tester.pump();

      for (final LessonStep step in lesson.steps) {
        if (step.isExercise) {
          final bool flipped =
              ChessPosition.fromFen(step.fen).sideToMove == PieceSide.black;
          ChessPosition pos = ChessPosition.fromFen(step.fen);
          final List<String> plan = step.kind == LessonStepKind.mate
              ? <String>[findMateInOne(step.fen)!.uci]
              : <String>[
                  for (int i = 0; i < step.line.length; i++)
                    acceptedMoves(step, i).first,
                ];
          for (int ply = 0; ply < plan.length; ply++) {
            final ChessMove m = _find(pos, plan[ply])!;
            if (ply.isEven) {
              await tapSquare(tester, m.from, flipped);
              await tapSquare(tester, m.to, flipped);
            }
            pos = pos.makeMove(m);
            await tester.pump(const Duration(milliseconds: 700));
          }
        }
        await tester.pump(const Duration(milliseconds: 400));
        final Finder next = find.byKey(const ValueKey('lesson-next'));
        await tester.ensureVisible(next);
        await tester.tap(next);
        await tester.pumpAndSettle();
      }
      expect(find.byType(LessonCompleteScreen), findsOneWidget);
      expect(c.isLessonDone(lesson.id), isTrue);
      expect(c.lessonXp, lesson.xp);
      expect(tester.takeException(), isNull);
      await tester.binding.setSurfaceSize(null);
    });
  }

  testWidgets('a wrong move is taken back and counted', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    final Lesson lesson = kLessons.firstWhere((l) => l.id == 'opening-castle');
    final AppSettingsController c = AppSettingsController();
    await tester.pumpWidget(host(c, LessonPlayerScreen(lesson: lesson)));
    await tester.tap(find.byKey(const ValueKey('lesson-next')));
    await tester.pumpAndSettle();
    final LessonStep step = lesson.steps[1];
    final ChessPosition pos = ChessPosition.fromFen(step.fen);
    final ChessMove wrong = pos.legalMoves.firstWhere(
      (m) => !acceptedMoves(step, 0).any((u) => lessonMoveMatches(m, u)),
    );
    await tapSquare(tester, wrong.from, false);
    await tapSquare(tester, wrong.to, false);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(AppStrings.of(AppLocale.uz).notThisMove), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 800));
    expect(c.isLessonDone(lesson.id), isFalse);
    await tester.binding.setSurfaceSize(null);
  });
}
