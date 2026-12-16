import 'package:chess/core/localization/app_strings.dart';
import 'package:chess/core/state/app_settings.dart';
import 'package:chess/core/theme/app_theme.dart';
import 'package:chess/core/chess/chess_game.dart';
import 'package:chess/core/chess/lessons.dart';
import 'package:chess/core/chess/piece.dart';
import 'package:chess/core/chess/puzzles.dart';
import 'package:chess/features/academy/academy_screens.dart';
import 'package:chess/features/academy/lesson_screens.dart';
import 'package:chess/features/auth/auth_screens.dart';
import 'package:chess/features/home/home_hub_screens.dart';
import 'package:chess/features/match/live_match_screens.dart';
import 'package:chess/features/match/match_setup_screens.dart';
import 'package:chess/features/onboarding/choose_experience_screen.dart';
import 'package:chess/features/onboarding/splash_screen.dart';
import 'package:chess/features/onboarding/welcome_screen.dart';
import 'package:chess/features/profile/profile_screens.dart';
import 'package:chess/features/puzzles/puzzle_screens.dart';
import 'package:chess/features/shell/main_shell.dart';
import 'package:chess/features/social/social_screens.dart';
import 'package:chess/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Splash screen supports uz/ru/en and navigates to MainShell', (
    WidgetTester tester,
  ) async {
    final AppSettingsController controller = AppSettingsController();
    await tester.pumpWidget(StrategicChessApp(controller: controller));
    await tester.pumpAndSettle();

    // Default locale is Uzbek ('uz')
    expect(find.text('SHAXMAT'), findsOneWidget);
    expect(find.text('SAYOHATNI BOSHLASH'), findsOneWidget);

    // Switch to Russian ('ru')
    await tester.tap(find.text('RU'));
    await tester.pumpAndSettle();
    expect(find.text('ШАХМАТЫ'), findsOneWidget);

    // Switch to English ('en')
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('CHESS'), findsNWidgets(2));
    expect(find.text('START YOUR JOURNEY'), findsOneWidget);

    // Navigate: Splash -> Welcome -> Choose Experience -> Sign In -> MainShell
    await tester.tap(find.text('START YOUR JOURNEY'));
    await tester.pumpAndSettle();
    expect(find.text('NEXT'), findsOneWidget);

    await tester.tap(find.text('NEXT'));
    await tester.pumpAndSettle();
    expect(find.text('BEGINNER'), findsOneWidget);

    await tester.tap(find.text('SKIP'));
    await tester.pumpAndSettle();
    expect(find.text('SIGN IN'), findsWidgets);

    // Without Firebase the app plays offline.
    await tester.ensureVisible(find.byKey(const ValueKey('play-offline')));
    await tester.tap(find.byKey(const ValueKey('play-offline')));
    await tester.pumpAndSettle();
    expect(find.text('DASHBOARD'), findsOneWidget);
    expect(controller.onboarded, isTrue);
  });

  testWidgets(
    'All 30 screens render cleanly in Light & Dark mode across locales',
    (WidgetTester tester) async {
      final AppSettingsController controller = AppSettingsController();

      final ChessGame sampleGame = ChessGame.fromMoves(const [
        'e4',
        'e5',
        'Bc4',
        'Nc6',
        'Qh5',
        'Nf6',
        'Qxf7#',
      ]);
      final List<Widget> screens = [
        const SplashScreen(),
        const WelcomeScreen(),
        const ChooseExperienceScreen(),
        const SignInScreen(),
        const CreateAccountScreen(),
        const ForgotPasswordScreen(),
        const MainShell(),
        const QuickActionsScreen(),
        const HighlightsScreen(),
        const ChooseGameModeScreen(),
        const AiDifficultyScreen(),
        const MatchmakingScreen(),
        const LiveMatchScreen(),
        GameAnalysisScreen(game: sampleGame),
        MatchFinishedScreen(
          summary: MatchSummary(
            result: sampleGame.result!,
            game: sampleGame,
            mode: GameModeType.ai,
            aiLevel: AiDifficultyLevel.medium,
            whiteName: 'You',
            blackName: 'AI',
            whiteTimeLeft: const Duration(minutes: 9),
            blackTimeLeft: const Duration(minutes: 9),
            humanSide: PieceSide.white,
          ),
        ),
        const AcademyHomeScreen(),
        const LessonsScreen(),
        const LessonCompleteScreen(),
        const LessonTopicScreen(topic: LessonTopic.middlegame),
        LessonPlayerScreen(lesson: kLessons[5]),
        const ActivePuzzleScreen(),
        PuzzleCompleteScreen(
          result: PuzzleResult(
            puzzle: kPuzzles.first,
            time: const Duration(seconds: 48),
            movesMade: 1,
            mistakes: 0,
            hintsUsed: 0,
            firstMove: 'Qxf7#',
            ratingBefore: 1200,
            ratingGain: 18,
            nextIndex: 1,
          ),
        ),
        const LeaderboardScreen(),
        const AchievementsScreen(),
        const SettingsScreen(),
      ];

      for (final Size viewport in const [Size(390, 844), Size(800, 600)]) {
        await tester.binding.setSurfaceSize(viewport);
        for (final AppLocale loc in AppLocale.values) {
          controller.setLocale(loc);
          controller.setDarkMode(loc == AppLocale.ru);
          for (final Widget screen in screens) {
            await tester.pumpWidget(
              AppSettingsScope(
                controller: controller,
                child: AnimatedBuilder(
                  animation: controller,
                  builder: (context, _) => MaterialApp(
                    theme: AppTheme.light(),
                    darkTheme: AppTheme.dark(),
                    themeMode: controller.themeMode,
                    home: screen,
                  ),
                ),
              ),
            );
            await tester.pump(const Duration(milliseconds: 50));
            expect(
              tester.takeException(),
              isNull,
              reason: 'Layout/render exception on $viewport $loc -> $screen',
            );
          }
        }
      }
      await tester.binding.setSurfaceSize(null);
    },
  );

  testWidgets('All 5 MainShell tabs and Analytics sub-tabs render cleanly', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    final AppSettingsController controller = AppSettingsController();
    await tester.pumpWidget(
      AppSettingsScope(
        controller: controller,
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, _) => MaterialApp(
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: controller.themeMode,
            home: const MainShell(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (int tab = 0; tab < 5; tab++) {
      controller.setMainTabIndex(tab);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'MainShell tab $tab');
    }

    // Check Analytics sub-tabs (Overview, Game History, Performance)
    controller.setMainTabIndex(2);
    await tester.pumpAndSettle();
    final uz = AppStrings.of(AppLocale.uz);
    await tester.tap(find.text(uz.gameHistory).first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text(uz.performanceCaps).first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });
}
