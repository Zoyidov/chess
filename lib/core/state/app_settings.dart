import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

export '../chess/ai_clock.dart';
export '../chess/side_choice.dart';

import '../chess/ai_clock.dart';
import '../chess/side_choice.dart';
import '../localization/app_strings.dart';
import '../online/online_models.dart';
import '../theme/app_colors.dart';

/// Board theme choices shown in Settings and used on all chessboards.
enum BoardThemeType {
  classic,
  wood,
  blue,
  green,
  marble,
  walnut,
  ocean,
  coral,
  purple,
  night;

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
    BoardThemeType.marble => (
      AppColors.marbleLightSquare,
      AppColors.marbleDarkSquare,
    ),
    BoardThemeType.walnut => (
      AppColors.walnutLightSquare,
      AppColors.walnutDarkSquare,
    ),
    BoardThemeType.ocean => (
      AppColors.oceanLightSquare,
      AppColors.oceanDarkSquare,
    ),
    BoardThemeType.coral => (
      AppColors.coralLightSquare,
      AppColors.coralDarkSquare,
    ),
    BoardThemeType.purple => (
      AppColors.purpleLightSquare,
      AppColors.purpleDarkSquare,
    ),
    BoardThemeType.night => (
      AppColors.nightLightSquare,
      AppColors.nightDarkSquare,
    ),
  };
}

/// How the pieces look. [classic] is drawn in code; the others are pictures
/// in assets/pieces (authors and licenses in assets/pieces/LICENSES.md).
/// [standard] is the default: Colin M.L. Burnett's set, as on lichess.
enum PieceSetType {
  standard('cburnett'),
  classic(null),
  chessnut('chessnut'),
  fantasy('fantasy'),
  spatial('spatial'),
  celtic('celtic'),
  pixel('pixel');

  const PieceSetType(this.folder);

  /// Folder under assets/pieces, or null for the drawn set.
  final String? folder;
}

enum ExperienceLevel { beginner, intermediate, professional }

enum GameModeType { online, friend, ai, localPassPlay }

enum AiDifficultyLevel { beginner, easy, medium, hard, expert, grandmaster }

/// Global reactive state for locale, theme mode, board theme, and preferences.
class AppSettingsController extends ChangeNotifier {
  AppLocale _locale = AppLocale.uz;
  ThemeMode _themeMode = ThemeMode.light;
  BoardThemeType _boardTheme = BoardThemeType.classic;
  PieceSetType _pieceSet = PieceSetType.standard;
  double _pieceScale = 1.0;
  SideChoice _sideChoice = SideChoice.white;
  AiClock _aiClock = AiClock.standard;
  ExperienceLevel _experienceLevel = ExperienceLevel.intermediate;
  GameModeType _gameMode = GameModeType.online;
  AiDifficultyLevel _aiDifficulty = AiDifficultyLevel.grandmaster;
  bool _soundEffects = true;
  bool _backgroundMusic = true;
  bool _vibration = true;
  bool _moveQuality = true;
  String? _aiOpening;
  int _mainTabIndex = 0;
  int _puzzleRating = 1201;
  int _puzzlesSolved = 0;
  int _puzzleIndex = 0;
  // Puzzle statistics kept on this device only.
  int _puzzleMoves = 0;
  int _puzzleMistakes = 0;
  int _puzzleSeconds = 0;
  int _puzzleTimed = 0;
  final Set<String> _puzzleDays = <String>{};

  /// Accounts already told about the help in rated games.
  final Set<String> _completedLessons = <String>{};
  int _lessonXp = 0;

  AppLocale get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  BoardThemeType get boardTheme => _boardTheme;
  PieceSetType get pieceSet => _pieceSet;

  /// Saved with the piece set; settings without it predate [PieceSetType.standard].
  static const int pieceSetVersion = 2;

  /// Size of the pieces on the board, from [minPieceScale] to [maxPieceScale].
  double get pieceScale => _pieceScale;
  static const double minPieceScale = 0.8;
  static const double maxPieceScale = 1.2;

  /// The colour asked for before a game against the AI or a friend.
  SideChoice get sideChoice => _sideChoice;

  /// The clock for games against the AI; [AiClock.none] plays untimed.
  AiClock get aiClock => _aiClock;
  ExperienceLevel get experienceLevel => _experienceLevel;
  GameModeType get gameMode => _gameMode;
  AiDifficultyLevel get aiDifficulty => _aiDifficulty;
  bool get soundEffects => _soundEffects;
  bool get backgroundMusic => _backgroundMusic;
  bool get vibration => _vibration;

  /// Icons on moved pieces that grade each move (best, mistake, ...).
  bool get showMoveQuality => _moveQuality;

  /// Opening the AI plays when it can, by id; null lets it choose.
  String? get aiOpening => _aiOpening;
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

  void setPieceSet(PieceSetType set) {
    if (_pieceSet == set) return;
    _pieceSet = set;
    notifyListeners();
  }

  void setPieceScale(double scale) {
    final double v = double.parse(
      scale.clamp(minPieceScale, maxPieceScale).toStringAsFixed(2),
    );
    if (_pieceScale == v) return;
    _pieceScale = v;
    notifyListeners();
  }

  void setSideChoice(SideChoice choice) {
    if (_sideChoice == choice) return;
    _sideChoice = choice;
    notifyListeners();
  }

  void setAiClock(AiClock clock) {
    if (_aiClock == clock) return;
    _aiClock = clock;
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

  void setShowMoveQuality(bool value) {
    if (_moveQuality == value) return;
    _moveQuality = value;
    notifyListeners();
  }

  void setAiOpening(String? id) {
    if (_aiOpening == id) return;
    _aiOpening = id;
    notifyListeners();
  }

  /// Records a solved puzzle and, when given, how it went.
  void recordPuzzleSolved(
    int ratingGain, {
    Duration? time,
    int moves = 0,
    int mistakes = 0,
    DateTime? at,
  }) {
    _puzzleRating += ratingGain;
    _puzzlesSolved++;
    _puzzleMoves += moves;
    _puzzleMistakes += mistakes;
    if (time != null) {
      _puzzleSeconds += time.inSeconds;
      _puzzleTimed++;
    }
    _puzzleDays.add(_dayKey(at ?? DateTime.now()));
    notifyListeners();
  }

  static String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// Share of correct moves in solved puzzles, or null before the first one.
  int? get puzzleAccuracy {
    final int all = _puzzleMoves + _puzzleMistakes;
    return all == 0 ? null : (_puzzleMoves * 100 / all).round();
  }

  /// Average time to solve a puzzle, or null before the first one.
  Duration? get puzzleAverageTime => _puzzleTimed == 0
      ? null
      : Duration(seconds: (_puzzleSeconds / _puzzleTimed).round());

  /// Whether a puzzle was solved on [day].
  bool solvedPuzzleOn(DateTime day) => _puzzleDays.contains(_dayKey(day));

  /// Days in a row with a solved puzzle, counting today or yesterday.
  int puzzleDayStreak(DateTime now) {
    DateTime d = DateTime(now.year, now.month, now.day);
    if (!solvedPuzzleOn(d)) d = d.subtract(const Duration(days: 1));
    int n = 0;
    while (solvedPuzzleOn(d)) {
      n++;
      d = DateTime(d.year, d.month, d.day - 1);
    }
    return n;
  }

  /// Records a finished lesson. Replaying a lesson earns XP again, at half.
  void completeLesson(String id, int xp) {
    final bool first = _completedLessons.add(id);
    _lessonXp += first ? xp : xp ~/ 2;
    notifyListeners();
  }

  /// Lessons, XP and puzzle progress, for syncing with the account.
  SyncedProgress get progress => SyncedProgress(
    lessonXp: _lessonXp,
    completedLessons: Set<String>.of(_completedLessons),
    puzzleRating: _puzzleRating,
    puzzlesSolved: _puzzlesSolved,
    puzzleIndex: _puzzleIndex,
  );

  /// Replaces local progress with [p] (after merging with the account).
  void applyProgress(SyncedProgress p) {
    if (p == progress) return;
    _lessonXp = p.lessonXp;
    _completedLessons
      ..clear()
      ..addAll(p.completedLessons);
    _puzzleRating = p.puzzleRating;
    _puzzlesSolved = p.puzzlesSolved;
    _puzzleIndex = p.puzzleIndex;
    notifyListeners();
  }

  // ---------------------------------------------------------- persistence

  static const String _prefsKey = 'app_settings_v1';
  SharedPreferences? _prefs;

  /// Loads saved settings and saves every later change on this device.
  Future<void> attachStorage(SharedPreferences prefs) async {
    _prefs = prefs;
    final String? raw = prefs.getString(_prefsKey);
    if (raw != null) {
      try {
        _restore(jsonDecode(raw) as Map<String, dynamic>);
      } catch (e) {
        debugPrint('Saved settings unreadable: $e');
      }
    }
    addListener(_save);
    notifyListeners();
  }

  T _enum<T extends Enum>(List<T> values, Object? name, T fallback) =>
      values.where((v) => v.name == name).firstOrNull ?? fallback;

  void _restore(Map<String, dynamic> m) {
    _locale = _enum(AppLocale.values, m['locale'], _locale);
    _themeMode = _enum(ThemeMode.values, m['themeMode'], _themeMode);
    _boardTheme = _enum(BoardThemeType.values, m['boardTheme'], _boardTheme);
    _pieceSet = _enum(PieceSetType.values, m['pieceSet'], _pieceSet);
    // Settings saved before the standard set came always say "classic",
    // chosen or not, so those players get the new default once.
    if (m['pieceSetVersion'] != pieceSetVersion &&
        _pieceSet == PieceSetType.classic) {
      _pieceSet = PieceSetType.standard;
    }
    final Object? scale = m['pieceScale'];
    if (scale is num) {
      _pieceScale = scale.toDouble().clamp(minPieceScale, maxPieceScale);
    }
    _sideChoice = _enum(SideChoice.values, m['sideChoice'], _sideChoice);
    _aiClock = _enum(AiClock.values, m['aiClock'], _aiClock);
    _experienceLevel = _enum(
      ExperienceLevel.values,
      m['experience'],
      _experienceLevel,
    );
    _aiDifficulty = _enum(
      AiDifficultyLevel.values,
      m['aiDifficulty'],
      _aiDifficulty,
    );
    _soundEffects = (m['sound'] as bool?) ?? _soundEffects;
    _backgroundMusic = (m['music'] as bool?) ?? _backgroundMusic;
    _vibration = (m['vibration'] as bool?) ?? _vibration;
    _moveQuality = (m['moveQuality'] as bool?) ?? _moveQuality;
    _aiOpening = m['aiOpening'] as String?;
    _onboarded = (m['onboarded'] as bool?) ?? _onboarded;
    _notificationsEnabled =
        (m['notifications'] as bool?) ?? _notificationsEnabled;
    if (m['puzzleStats'] is Map) {
      final Map<dynamic, dynamic> ps = m['puzzleStats'] as Map;
      _puzzleMoves = (ps['moves'] as num?)?.toInt() ?? 0;
      _puzzleMistakes = (ps['mistakes'] as num?)?.toInt() ?? 0;
      _puzzleSeconds = (ps['seconds'] as num?)?.toInt() ?? 0;
      _puzzleTimed = (ps['timed'] as num?)?.toInt() ?? 0;
      _puzzleDays
        ..clear()
        ..addAll(
          ((ps['days'] as List?) ?? const <Object>[]).whereType<String>(),
        );
    }
    if (m['progress'] is Map) {
      final SyncedProgress p = SyncedProgress.fromMap(
        (m['progress'] as Map).cast<String, dynamic>(),
      );
      _lessonXp = p.lessonXp;
      _completedLessons
        ..clear()
        ..addAll(p.completedLessons);
      _puzzleRating = p.puzzleRating;
      _puzzlesSolved = p.puzzlesSolved;
      _puzzleIndex = p.puzzleIndex;
    }
  }

  void _save() {
    final SharedPreferences? prefs = _prefs;
    if (prefs == null) return;
    prefs.setString(
      _prefsKey,
      jsonEncode(<String, dynamic>{
        'locale': _locale.name,
        'themeMode': _themeMode.name,
        'boardTheme': _boardTheme.name,
        'pieceSet': _pieceSet.name,
        'pieceSetVersion': pieceSetVersion,
        'pieceScale': _pieceScale,
        'sideChoice': _sideChoice.name,
        'aiClock': _aiClock.name,
        'experience': _experienceLevel.name,
        'aiDifficulty': _aiDifficulty.name,
        'sound': _soundEffects,
        'music': _backgroundMusic,
        'vibration': _vibration,
        'moveQuality': _moveQuality,
        'aiOpening': _aiOpening,
        'onboarded': _onboarded,
        'notifications': _notificationsEnabled,
        'progress': progress.toMap(),
        'puzzleStats': <String, dynamic>{
          'moves': _puzzleMoves,
          'mistakes': _puzzleMistakes,
          'seconds': _puzzleSeconds,
          'timed': _puzzleTimed,
          'days': _puzzleDays.toList(),
        },
      }),
    );
  }

  bool _onboarded = false;

  /// The player went through the welcome screens once.
  bool get onboarded => _onboarded;

  void setOnboarded(bool value) {
    if (_onboarded == value) return;
    _onboarded = value;
    notifyListeners();
  }

  bool _notificationsEnabled = true;
  bool get notificationsEnabled => _notificationsEnabled;

  void setNotificationsEnabled(bool value) {
    if (_notificationsEnabled == value) return;
    _notificationsEnabled = value;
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

  /// The settings, or null where the tree has none (e.g. a bare test).
  static AppSettingsController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppSettingsScope>()?.notifier;
}

extension AppStringsBuildContext on BuildContext {
  AppStrings get strings => AppStrings.of(AppSettingsScope.of(this).locale);
  AppSettingsController get settings => AppSettingsScope.of(this);
}
