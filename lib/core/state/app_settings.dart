import 'package:flutter/material.dart';

import '../localization/app_strings.dart';
import '../theme/app_colors.dart';

/// Board theme choices shown in Settings and used on all chessboards.
enum BoardThemeType {
  classic,
  wood,
  blue,
  green;

  (Color light, Color dark) get colors => switch (this) {
    BoardThemeType.classic => (
      AppColors.classicLightSquare,
      AppColors.classicDarkSquare,
    ),
    BoardThemeType.wood => (
      AppColors.woodLightSquare,
      AppColors.woodDarkSquare,
    ),
    BoardThemeType.blue => (
      AppColors.slateLightSquare,
      AppColors.slateDarkSquare,
    ),
    BoardThemeType.green => (
      AppColors.tournamentLightSquare,
      AppColors.tournamentDarkSquare,
    ),
  };
}

enum ExperienceLevel { beginner, intermediate, professional }

enum GameModeType { online, friend, ai, localPassPlay }

enum AiDifficultyLevel { beginner, easy, medium, hard, expert, grandmaster }

/// Global reactive state for locale, theme mode, board theme, and preferences.
class AppSettingsController extends ChangeNotifier {
  AppLocale _locale = AppLocale.uz;
  ThemeMode _themeMode = ThemeMode.light;
  BoardThemeType _boardTheme = BoardThemeType.classic;
  ExperienceLevel _experienceLevel = ExperienceLevel.intermediate;
  GameModeType _gameMode = GameModeType.online;
  AiDifficultyLevel _aiDifficulty = AiDifficultyLevel.grandmaster;
  bool _soundEffects = true;
  bool _backgroundMusic = true;
  bool _vibration = true;
  int _mainTabIndex = 0;
  int _puzzleRating = 1201;
  int _puzzlesSolved = 0;
  int _puzzleIndex = 0;
  final Set<String> _completedLessons = <String>{};
  int _lessonXp = 0;

  AppLocale get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  BoardThemeType get boardTheme => _boardTheme;
  ExperienceLevel get experienceLevel => _experienceLevel;
  GameModeType get gameMode => _gameMode;
  AiDifficultyLevel get aiDifficulty => _aiDifficulty;
  bool get soundEffects => _soundEffects;
  bool get backgroundMusic => _backgroundMusic;
  bool get vibration => _vibration;
  int get mainTabIndex => _mainTabIndex;
  int get puzzleRating => _puzzleRating;
  int get puzzlesSolved => _puzzlesSolved;

  /// Index of the next puzzle to play in the built-in puzzle set.
  int get puzzleIndex => _puzzleIndex;

  /// Ids of finished lessons.
  Set<String> get completedLessons =>
      Set<String>.unmodifiable(_completedLessons);
  bool isLessonDone(String id) => _completedLessons.contains(id);

  /// XP earned in the academy. Every [xpPerLevel] XP is one level.
  int get lessonXp => _lessonXp;
  static const int xpPerLevel = 100;
  int get academyLevel => 1 + _lessonXp ~/ xpPerLevel;

  void setLocale(AppLocale locale) {
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners();
  }

  void setDarkMode(bool enabled) {
    final ThemeMode next = enabled ? ThemeMode.dark : ThemeMode.light;
    if (_themeMode == next) return;
    _themeMode = next;
    notifyListeners();
  }

  void toggleThemeMode() {
    setDarkMode(!isDarkMode);
  }

  void setBoardTheme(BoardThemeType theme) {
    if (_boardTheme == theme) return;
    _boardTheme = theme;
    notifyListeners();
  }

  void setExperienceLevel(ExperienceLevel level) {
    if (_experienceLevel == level) return;
    _experienceLevel = level;
    notifyListeners();
  }

  void setGameMode(GameModeType mode) {
    if (_gameMode == mode) return;
    _gameMode = mode;
    notifyListeners();
  }

  void setAiDifficulty(AiDifficultyLevel level) {
    if (_aiDifficulty == level) return;
    _aiDifficulty = level;
    notifyListeners();
  }

  void setSoundEffects(bool value) {
    _soundEffects = value;
    notifyListeners();
  }

  void setBackgroundMusic(bool value) {
    _backgroundMusic = value;
    notifyListeners();
  }

  void setVibration(bool value) {
    _vibration = value;
    notifyListeners();
  }

  void recordPuzzleSolved(int ratingGain) {
    _puzzleRating += ratingGain;
    _puzzlesSolved++;
    notifyListeners();
  }

  /// Records a finished lesson. Replaying a lesson earns XP again, at half.
  void completeLesson(String id, int xp) {
    final bool first = _completedLessons.add(id);
    _lessonXp += first ? xp : xp ~/ 2;
    notifyListeners();
  }

  void setPuzzleIndex(int index) {
    if (_puzzleIndex == index) return;
    _puzzleIndex = index;
    notifyListeners();
  }

  void setMainTabIndex(int index) {
    if (_mainTabIndex == index) return;
    _mainTabIndex = index;
    notifyListeners();
  }
}

/// Provides [AppSettingsController] down the widget tree without external packages.
class AppSettingsScope extends InheritedNotifier<AppSettingsController> {
  const AppSettingsScope({
    super.key,
    required AppSettingsController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppSettingsController of(BuildContext context) {
    final AppSettingsScope? scope = context
        .dependOnInheritedWidgetOfExactType<AppSettingsScope>();
    assert(scope != null, 'AppSettingsScope not found in widget tree');
    return scope!.notifier!;
  }
}

extension AppStringsBuildContext on BuildContext {
  AppStrings get strings => AppStrings.of(AppSettingsScope.of(this).locale);
  AppSettingsController get settings => AppSettingsScope.of(this);
}
