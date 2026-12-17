import 'dart:async';

import 'package:chess/core/chess/chess_game.dart';
import 'package:chess/core/chess/lessons.dart';
import 'package:chess/core/chess/move_quality.dart';
import 'package:chess/core/chess/openings.dart';
import 'package:chess/core/localization/app_strings.dart';
import 'package:chess/core/state/app_settings.dart';
import 'package:chess/core/theme/app_theme.dart';
import 'package:chess/core/widgets/chess_artwork.dart';
import 'package:chess/features/academy/academy_screens.dart';
import 'package:chess/features/academy/lesson_screens.dart';
import 'package:chess/features/academy/openings_screens.dart';
import 'package:chess/features/match/live_match_screens.dart';
import 'package:chess/features/match/match_controller.dart';
import 'package:chess/features/match/match_setup_screens.dart';
import 'package:chess/features/profile/profile_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

int sq(String name) => squareFromName(name);

void tap(MatchController c, String from, String to) {
  c.tapSquare(sq(from));
  c.tapSquare(sq(to));
}

Widget host(AppSettingsController c, Widget home) => AppSettingsScope(
  controller: c,
  child: AnimatedBuilder(
    animation: c,
    builder: (context, _) => MaterialApp(theme: AppTheme.light(), home: home),
  ),
);

Future<void> tapSquare(WidgetTester tester, int square, bool flipped) async {
  final Rect r = tester.getRect(find.byKey(const ValueKey('board-surface')));
  final double cell = (r.width - 3) / 8;
  final int i = flipped ? 63 - square : square;
  await tester.tapAt(
    r.topLeft + Offset(1.5 + (i % 8 + 0.5) * cell, 1.5 + (i ~/ 8 + 0.5) * cell),
  );
  await tester.pump();
}

void main() {
  group('openings data', () {
    test('ids are unique and the five classics are there', () {
      final Set<String> ids = kOpenings.map((o) => o.id).toSet();
      expect(ids.length, kOpenings.length);
      expect(
        ids,
        containsAll(<String>[
          'italian',
          'ruy-lopez',
          'sicilian',
          'french',
          'queens-gambit',
        ]),
      );
      expect(kOpenings.length, greaterThanOrEqualTo(8));
    });

    for (final ChessOpening o in kOpenings) {
      test('${o.id}: every move is legal and has a note', () {
        final ChessGame game = ChessGame.fromMoves(o.moves);
        expect(game.moves.length, o.moves.length);
        expect(o.notes.length, o.moves.length);
        for (final Tri note in o.notes) {
          expect(note.uz, isNotEmpty);
          expect(note.ru, isNotEmpty);
          expect(note.en, isNotEmpty);
        }
        // Practice starts on the opening's own side.
        final Lesson lesson = o.toLesson();
        final ChessPosition start = ChessPosition.fromFen(
          lesson.steps.single.fen,
        );
        expect(start.sideToMove, o.side);
      });
    }

    test('the book move follows the line and stops after a deviation', () {
      final ChessOpening italian = openingById('italian')!;
      expect(openingBookMove(italian, const <String>[]), 'e2e4');
      expect(openingBookMove(italian, const <String>['e2e4']), 'e7e5');
      expect(openingBookMove(italian, const <String>['d2d4']), isNull);
      expect(openingBookMove(italian, italian.moves), isNull);
      expect(openingBookMove(null, const <String>[]), isNull);
      expect(openingById('nope'), isNull);
    });
  });

  group('AI opening', () {
    testWidgets('the AI plays the chosen opening, then searches', (
      tester,
    ) async {
      final List<String> asked = <String>[];
      final MatchController c = MatchController(
        mode: GameModeType.ai,
        humanSide: PieceSide.black,
        opening: openingById('italian'),
        aiMoveFinder: (fen, level) async {
          asked.add(fen);
          return 'a2a3';
        },
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(c.game.moves.single.move.uci, 'e2e4');
      tap(c, 'e7', 'e5');
      await tester.pump(const Duration(milliseconds: 400));
      expect(c.game.lastMove!.move.uci, 'g1f3');
      // Black leaves the book, so the AI thinks for itself.
      tap(c, 'd7', 'd6');
      await tester.pump(const Duration(milliseconds: 400));
      expect(c.game.lastMove!.move.uci, 'a2a3');
      expect(asked, hasLength(1));
      c.dispose();
    });

    testWidgets('with no opening the AI searches from the first move', (
      tester,
    ) async {
      final MatchController c = MatchController(
        mode: GameModeType.ai,
        humanSide: PieceSide.black,
        aiMoveFinder: (fen, level) async => 'd2d4',
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(c.game.moves.single.move.uci, 'd2d4');
      c.dispose();
    });

    testWidgets('the opening is picked on the AI screen and used', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      final AppSettingsController settings = AppSettingsController();
      await tester.pumpWidget(host(settings, const AiDifficultyScreen()));
      await tester.pumpAndSettle();
      final Finder picker = find.byKey(const ValueKey('ai-opening-picker'));
      await tester.ensureVisible(picker);
      await tester.tap(picker);
      await tester.pumpAndSettle();
      final Finder sicilian = find.byKey(const ValueKey('ai-opening-sicilian'));
      await tester.ensureVisible(sicilian);
      await tester.tap(sicilian);
      await tester.pumpAndSettle();
      expect(settings.aiOpening, 'sicilian');
      expect(find.text('Sitsiliya himoyasi'), findsOneWidget);

      await tester.pumpWidget(
        host(
          settings,
          LiveMatchScreen(
            mode: GameModeType.ai,
            moveQuality: MoveQualityTracker(classifier: (_, _) async => null),
          ),
        ),
      );
      await tester.pump();
      final dynamic state = tester.state(find.byType(LiveMatchScreen));
      expect((state.c as MatchController).opening?.id, 'sicilian');
      await tester.pumpWidget(const SizedBox());

      // Back to none: the AI plays as before.
      settings.setAiOpening(null);
      expect(settings.aiOpening, isNull);
      await tester.binding.setSurfaceSize(null);
    });
  });

  group('openings screens', () {
    testWidgets('the lessons page leads to the openings', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      final AppSettingsController settings = AppSettingsController();
      await tester.pumpWidget(host(settings, const LessonsScreen()));
      await tester.pumpAndSettle();
      final Finder entry = find.byKey(const ValueKey('openings-entry'));
      await tester.ensureVisible(entry);
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(find.byType(OpeningsScreen), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('opening-italian')));
      await tester.pumpAndSettle();
      expect(find.byType(OpeningViewerScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.binding.setSurfaceSize(null);
    });

    testWidgets('the viewer steps through the moves with notes', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 900));
      final AppSettingsController settings = AppSettingsController();
      final ChessOpening o = openingById('ruy-lopez')!;
      await tester.pumpWidget(host(settings, OpeningViewerScreen(opening: o)));
      await tester.pumpAndSettle();
      String note() =>
          tester.widget<Text>(find.byKey(const ValueKey('opening-note'))).data!;
      expect(note(), AppStrings.of(settings.locale).startPosition);
      final Finder next = find.byKey(const ValueKey('opening-next'));
      for (int i = 0; i < o.moves.length; i++) {
        await tester.ensureVisible(next);
        await tester.tap(next);
        await tester.pumpAndSettle();
        expect(note(), o.notes[i].uz);
      }
      final ChessBoardWidget board = tester.widget(
        find.byKey(const ValueKey('opening-board')),
      );
      expect(board.board, ChessPosition.fromFen(o.fenAt(o.moves.length)).board);
      await tester.ensureVisible(find.byKey(const ValueKey('opening-move-4')));
      await tester.tap(find.byKey(const ValueKey('opening-move-4')));
      await tester.pumpAndSettle();
      expect(note(), o.notes[4].uz);
      await tester.ensureVisible(find.byKey(const ValueKey('opening-prev')));
      await tester.tap(find.byKey(const ValueKey('opening-prev')));
      await tester.pumpAndSettle();
      expect(note(), o.notes[3].uz);
      final Finder practice = find.byKey(const ValueKey('opening-practice'));
      await tester.ensureVisible(practice);
      await tester.tap(practice);
      await tester.pumpAndSettle();
      expect(find.byType(LessonPlayerScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.binding.setSurfaceSize(null);
    });

    for (final ChessOpening o in kOpenings) {
      testWidgets('practice of ${o.id} can be played to the end', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        final AppSettingsController c = AppSettingsController();
        final Lesson lesson = o.toLesson();
        await tester.pumpWidget(host(c, LessonPlayerScreen(lesson: lesson)));
        await tester.pump();
        final LessonStep step = lesson.steps.single;
        final bool flipped = o.side == PieceSide.black;
        ChessPosition pos = ChessPosition.fromFen(step.fen);
        for (int ply = 0; ply < step.line.length; ply++) {
          final ChessMove m = pos.parseMove(step.line[ply])!;
          if (ply.isEven) {
            await tapSquare(tester, m.from, flipped);
            await tapSquare(tester, m.to, flipped);
          }
          pos = pos.makeMove(m);
          await tester.pump(const Duration(milliseconds: 700));
        }
        await tester.pump(const Duration(milliseconds: 400));
        final Finder next = find.byKey(const ValueKey('lesson-next'));
        await tester.ensureVisible(next);
        await tester.tap(next);
        await tester.pumpAndSettle();
        expect(find.byType(LessonCompleteScreen), findsOneWidget);
        expect(c.isLessonDone(lesson.id), isTrue);
        expect(tester.takeException(), isNull);
        await tester.binding.setSurfaceSize(null);
      });
    }
  });

  group('move quality', () {
    test('grades by how much the move gave away', () {
      MoveQuality g(int best, int played, {bool isBest = false}) =>
          gradeMove(bestScore: best, playedScore: played, playedBest: isBest);
      expect(g(50, 50, isBest: true), MoveQuality.best);
      expect(g(50, 45), MoveQuality.best);
      expect(g(50, 20), MoveQuality.good);
      expect(g(50, -30), MoveQuality.inaccuracy);
      expect(g(50, -150), MoveQuality.mistake);
      expect(g(50, -600), MoveQuality.blunder);
      // A sacrifice that still holds is brilliant.
      expect(
        gradeMove(
          bestScore: 80,
          playedScore: 80,
          playedBest: true,
          sacrifice: true,
        ),
        MoveQuality.brilliant,
      );
      // Mate scores are clamped, so a slower win is not a blunder.
      expect(g(100000, 1600), MoveQuality.best);
    });

    test('book moves and sacrifices are recognised', () {
      final ChessPosition start = ChessPosition.fromFen(kStartFen);
      expect(isBookMove(start.fen, 'e2e4'), isTrue);
      expect(isBookMove(start.fen, 'a2a4'), isFalse);
      // 1.e4 e5 2.Nf3 d6 3.Bc4 Bg4: Bxf7+ gives the bishop for a pawn.
      final ChessPosition pos = ChessGame.fromMoves(const <String>[
        'e2e4',
        'e7e5',
        'g1f3',
        'd7d6',
        'f1c4',
        'c8g4',
      ]).position;
      final ChessMove bxf7 = pos.parseMove('c4f7')!;
      expect(isSacrifice(pos, bxf7, pos.makeMove(bxf7)), isTrue);
      final ChessMove nc3 = pos.parseMove('b1c3')!;
      expect(isSacrifice(pos, nc3, pos.makeMove(nc3)), isFalse);
    });

    test('the engine calls a hanging move a blunder and mate best', () {
      // 1.e4 e5 2.Qh5 Nc6 3.Bc4: now ...Nf6?? allows Qxf7 mate.
      final ChessPosition pos = ChessGame.fromMoves(const <String>[
        'e2e4',
        'e7e5',
        'd1h5',
        'b8c6',
        'f1c4',
      ]).position;
      expect(
        MoveQuality.values[classifyMoveSync((pos.fen, 'g8f6'))!],
        MoveQuality.blunder,
      );
      final ChessPosition after = pos.makeMove(pos.parseMove('g8f6')!);
      expect(
        MoveQuality.values[classifyMoveSync((after.fen, 'h5f7'))!],
        MoveQuality.best,
      );
      expect(
        MoveQuality.values[classifyMoveSync((kStartFen, 'e2e4'))!],
        MoveQuality.book,
      );
    });

    test('the tracker grades each move once', () async {
      int calls = 0;
      final Completer<MoveQuality?> done = Completer<MoveQuality?>();
      final MoveQualityTracker t = MoveQualityTracker(
        classifier: (fen, uci) {
          calls++;
          return done.future;
        },
      );
      int notified = 0;
      t.addListener(() => notified++);
      t.request(kStartFen, 'e2e4');
      t.request(kStartFen, 'e2e4');
      expect(t.qualityOf(kStartFen, 'e2e4'), isNull);
      done.complete(MoveQuality.best);
      await Future<void>.delayed(Duration.zero);
      expect(t.qualityOf(kStartFen, 'e2e4'), MoveQuality.best);
      expect(calls, 1);
      expect(notified, 1);
      t.dispose();
    });

    testWidgets('the icon sits on the moved piece and can be turned off', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 900));
      final AppSettingsController settings = AppSettingsController();
      final MatchController c = MatchController(
        mode: GameModeType.localPassPlay,
      );
      await tester.pumpWidget(
        host(
          settings,
          LiveMatchScreen(
            controller: c,
            moveQuality: MoveQualityTracker(
              classifier: (fen, uci) async => MoveQuality.blunder,
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(MoveQualityIcon), findsNothing);
      tap(c, 'a2', 'a3');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        find.byKey(const ValueKey('move-quality-icon-blunder')),
        findsOneWidget,
      );
      // The icon sits inside the square the piece moved to.
      final Rect icon = tester.getRect(find.byType(MoveQualityIcon));
      final Rect board = tester.getRect(
        find.byKey(const ValueKey('board-surface')),
      );
      final double cell = (board.width - 3) / 8;
      final Rect a3 = Rect.fromLTWH(
        board.left + 1.5,
        board.top + 1.5 + 5 * cell,
        cell,
        cell,
      );
      expect(a3.contains(icon.center), isTrue);

      settings.setShowMoveQuality(false);
      await tester.pump();
      expect(find.byType(MoveQualityIcon), findsNothing);
      await tester.pumpWidget(const SizedBox());
      c.dispose();
      await tester.binding.setSurfaceSize(null);
    });
  });

  test('the new board themes have their own colours', () {
    final Set<(Color, Color)> colors = <(Color, Color)>{
      for (final BoardThemeType t in BoardThemeType.values) t.colors,
    };
    expect(colors.length, BoardThemeType.values.length);
    expect(BoardThemeType.values.length, greaterThanOrEqualTo(10));
  });

  testWidgets('settings show every board theme and the icon switch', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1400));
    final AppSettingsController settings = AppSettingsController();
    await tester.pumpWidget(host(settings, const SettingsScreen()));
    await tester.pumpAndSettle();
    // One row shows; the rest open with View more.
    expect(find.byKey(const ValueKey('board-theme-ocean')), findsNothing);
    await tester.ensureVisible(find.byKey(const ValueKey('board-themes-more')));
    await tester.tap(find.byKey(const ValueKey('board-themes-more')));
    await tester.pumpAndSettle();
    for (final BoardThemeType t in BoardThemeType.values) {
      expect(
        find.byKey(ValueKey<String>('board-theme-${t.name}')),
        findsOneWidget,
      );
    }
    final Finder ocean = find.byKey(const ValueKey('board-theme-ocean'));
    await tester.ensureVisible(ocean);
    await tester.tap(ocean);
    await tester.pumpAndSettle();
    expect(settings.boardTheme, BoardThemeType.ocean);
    final Finder sw = find.byKey(const ValueKey('move-quality-switch'));
    await tester.ensureVisible(sw);
    await tester.tap(find.descendant(of: sw, matching: find.byType(Switch)));
    await tester.pumpAndSettle();
    expect(settings.showMoveQuality, isFalse);
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });
}
