import 'package:chess/core/chess/chess_game.dart';
import 'package:chess/core/chess/move_quality.dart';
import 'package:chess/core/state/app_settings.dart';
import 'package:chess/core/theme/app_theme.dart';
import 'package:chess/features/match/live_match_screens.dart';
import 'package:chess/features/match/match_controller.dart';
import 'package:chess/features/match/match_setup_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget host(AppSettingsController c, Widget home) => AppSettingsScope(
  controller: c,
  child: AnimatedBuilder(
    animation: c,
    builder: (context, _) => MaterialApp(theme: AppTheme.light(), home: home),
  ),
);

void tap(MatchController c, String from, String to) {
  c.tapSquare(squareFromName(from));
  c.tapSquare(squareFromName(to));
}

MatchController controllerOf(WidgetTester tester) {
  final dynamic state = tester.state(find.byType(LiveMatchScreen));
  return state.c as MatchController;
}

void main() {
  test('the clock choices and their times', () {
    expect(AiClock.standard, AiClock.min10);
    expect(AiClock.none.untimed, isTrue);
    expect(AiClock.none.base, isNull);
    expect(AiClock.min10.base, const Duration(minutes: 10));
    expect(AiClock.min15plus10.increment, const Duration(seconds: 10));
    expect(AiClock.min15plus10.shortLabel, '15+10');
    expect(AiClock.min5.shortLabel, '5');
  });

  testWidgets('an untimed game never runs out of time', (tester) async {
    final MatchController c = MatchController(
      mode: GameModeType.localPassPlay,
      timeControl: null,
    );
    expect(c.untimed, isTrue);
    tap(c, 'e2', 'e4');
    expect(c.clockRunning, isFalse);
    // An hour passes on one move: still nobody loses on time.
    await tester.pump(const Duration(hours: 1));
    c.debugSpendTime(const Duration(hours: 1));
    expect(c.isOver, isFalse);
    tap(c, 'e7', 'e5');
    expect(c.game.moves.length, 2);
    expect(c.clockRunning, isFalse);
    c.undo();
    expect(c.game.moves.length, 1);
    c.newGame();
    expect(c.game.moves, isEmpty);
    c.resign(PieceSide.white);
    expect(c.result!.reason, GameEndReason.resignation);
    c.dispose();
  });

  test('the clock choice is saved', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final AppSettingsController first = AppSettingsController()
      ..attachStorage(prefs);
    expect(first.aiClock, AiClock.min10);
    first.setAiClock(AiClock.none);
    final AppSettingsController again = AppSettingsController()
      ..attachStorage(prefs);
    expect(again.aiClock, AiClock.none);
  });

  testWidgets('choosing no clock plays the AI game without clocks', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final AppSettingsController settings = AppSettingsController();
    await tester.pumpWidget(host(settings, const AiDifficultyScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Vaqtsiz'), findsOneWidget);
    final Finder none = find.byKey(const ValueKey('ai-clock-none'));
    await tester.ensureVisible(none);
    await tester.tap(none);
    await tester.pumpAndSettle();
    expect(settings.aiClock, AiClock.none);

    final Finder start = find.byKey(const ValueKey('start-ai-game'));
    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final MatchController c = controllerOf(tester);
    expect(c.untimed, isTrue);
    expect(find.byKey(const ValueKey('player-clock')), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('a timed choice gives the game that clock', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final AppSettingsController settings = AppSettingsController()
      ..setAiClock(AiClock.min15plus10);
    await tester.pumpWidget(
      host(
        settings,
        LiveMatchScreen(
          mode: GameModeType.ai,
          humanSide: PieceSide.white,
          moveQuality: MoveQualityTracker(classifier: (_, _) async => null),
        ),
      ),
    );
    await tester.pump();
    final MatchController c = controllerOf(tester);
    expect(c.untimed, isFalse);
    expect(c.timeControl, const Duration(minutes: 15));
    expect(c.increment, const Duration(seconds: 10));
    expect(find.byKey(const ValueKey('player-clock')), findsNWidgets(2));
    expect(find.text('15:00'), findsNWidgets(2));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('pass and play keeps its 10 minutes', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final AppSettingsController settings = AppSettingsController()
      ..setAiClock(AiClock.none);
    await tester.pumpWidget(
      host(settings, const LiveMatchScreen(mode: GameModeType.localPassPlay)),
    );
    await tester.pump();
    expect(controllerOf(tester).timeControl, const Duration(minutes: 10));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('the result of an untimed game has no time row', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final ChessGame game = ChessGame.fromMoves(const [
      'f2f3',
      'e7e5',
      'g2g4',
      'd8h4',
    ]);
    MatchSummary summary({Duration? left}) => MatchSummary(
      result: game.result!,
      game: game,
      mode: GameModeType.ai,
      aiLevel: AiDifficultyLevel.medium,
      whiteName: 'Siz',
      blackName: 'AI',
      whiteTimeLeft: left,
      blackTimeLeft: left,
      humanSide: PieceSide.white,
      clock: left == null ? AiClock.none : AiClock.min10,
    );
    final AppSettingsController settings = AppSettingsController();
    await tester.pumpWidget(
      host(settings, MatchFinishedScreen(summary: summary())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Qolgan vaqt'), findsNothing);

    await tester.pumpWidget(
      host(
        settings,
        MatchFinishedScreen(
          key: const ValueKey('timed'),
          summary: summary(left: const Duration(minutes: 9)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Qolgan vaqt'), findsOneWidget);
  });
}
