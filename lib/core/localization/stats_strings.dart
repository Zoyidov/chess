import 'app_strings.dart';

/// Texts for real game history, statistics, ranks and achievements.
class StatsStrings {
  const StatsStrings(this.locale);

  final AppLocale locale;

  String _p({required String uz, required String ru, required String en}) =>
      switch (locale) {
        AppLocale.uz => uz,
        AppLocale.ru => ru,
        AppLocale.en => en,
      };

  // ---------------------------------------------------------------- dates
  static const List<String> _monthsUz = <String>[
    'YANVAR', 'FEVRAL', 'MART', 'APREL', 'MAY', 'IYUN', //
    'IYUL', 'AVGUST', 'SENTABR', 'OKTABR', 'NOYABR', 'DEKABR',
  ];
  static const List<String> _monthsRu = <String>[
    'ЯНВАРЬ', 'ФЕВРАЛЬ', 'МАРТ', 'АПРЕЛЬ', 'МАЙ', 'ИЮНЬ', //
    'ИЮЛЬ', 'АВГУСТ', 'СЕНТЯБРЬ', 'ОКТЯБРЬ', 'НОЯБРЬ', 'ДЕКАБРЬ',
  ];
  static const List<String> _monthsEn = <String>[
    'JANUARY', 'FEBRUARY', 'MARCH', 'APRIL', 'MAY', 'JUNE', //
    'JULY', 'AUGUST', 'SEPTEMBER', 'OCTOBER', 'NOVEMBER', 'DECEMBER',
  ];
  static const List<String> _daysUz = <String>[
    'DUSHANBA', 'SESHANBA', 'CHORSHANBA', 'PAYSHANBA', //
    'JUMA', 'SHANBA', 'YAKSHANBA',
  ];
  static const List<String> _daysRu = <String>[
    'ПОНЕДЕЛЬНИК', 'ВТОРНИК', 'СРЕДА', 'ЧЕТВЕРГ', //
    'ПЯТНИЦА', 'СУББОТА', 'ВОСКРЕСЕНЬЕ',
  ];
  static const List<String> _daysEn = <String>[
    'MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', //
    'FRIDAY', 'SATURDAY', 'SUNDAY',
  ];

  /// Full month name in capitals, e.g. `DEKABR`.
  String month(DateTime d) => switch (locale) {
    AppLocale.uz => _monthsUz,
    AppLocale.ru => _monthsRu,
    AppLocale.en => _monthsEn,
  }[d.month - 1];

  /// Short month, e.g. `DEK`.
  String monthShort(DateTime d) {
    final String m = month(d);
    return m.length <= 4 ? m : m.substring(0, 3);
  }

  /// Weekday in capitals, e.g. `SESHANBA`.
  String weekday(DateTime d) => switch (locale) {
    AppLocale.uz => _daysUz,
    AppLocale.ru => _daysRu,
    AppLocale.en => _daysEn,
  }[d.weekday - 1];

  /// `16 Dek 2026`.
  String date(DateTime d) {
    final String m = monthShort(d);
    final String mm = m[0] + m.substring(1).toLowerCase();
    return '${d.day} $mm ${d.year}';
  }

  /// "5 min ago", "yesterday" or a date.
  String ago(DateTime t, DateTime now) {
    final Duration d = now.difference(t);
    if (d.inMinutes < 1) {
      return _p(uz: 'hozirgina', ru: 'только что', en: 'just now');
    }
    if (d.inMinutes < 60) {
      final int n = d.inMinutes;
      return _p(uz: '$n daq oldin', ru: '$n мин назад', en: '$n min ago');
    }
    if (d.inHours < 24) {
      final int n = d.inHours;
      return _p(uz: '$n soat oldin', ru: '$n ч назад', en: '${n}h ago');
    }
    if (d.inDays < 2) return _p(uz: 'kecha', ru: 'вчера', en: 'yesterday');
    if (d.inDays < 7) {
      final int n = d.inDays;
      return _p(uz: '$n kun oldin', ru: '$n дн назад', en: '$n days ago');
    }
    return date(t);
  }

  String greeting(DateTime now, String? name) {
    final int h = now.hour;
    final String hello = h < 5
        ? _p(uz: 'Xayrli tun', ru: 'Доброй ночи', en: 'Good night')
        : h < 12
        ? _p(uz: 'Xayrli tong', ru: 'Доброе утро', en: 'Good morning')
        : h < 18
        ? _p(uz: 'Xayrli kun', ru: 'Добрый день', en: 'Good afternoon')
        : _p(uz: 'Xayrli kech', ru: 'Добрый вечер', en: 'Good evening');
    final String n = (name ?? '').trim();
    return n.isEmpty ? '$hello!' : '$hello, ${n.split(' ').first}!';
  }

  // -------------------------------------------------------------- general
  String get noGamesYet => _p(
    uz: 'Hali o‘yinlar yo‘q. Birinchi o‘yiningizni o‘ynang!',
    ru: 'Партий пока нет. Сыграйте первую!',
    en: 'No games yet. Play your first one!',
  );
  String get noRatingYet => _p(
    uz: 'Reyting olish uchun hisobga kiring va onlayn o‘ynang',
    ru: 'Войдите и сыграйте онлайн, чтобы получить рейтинг',
    en: 'Sign in and play online to get a rating',
  );
  String get ratingToday => _p(uz: 'bugun', ru: 'сегодня', en: 'today');
  String get notEnoughData => _p(
    uz: 'Grafik uchun kamida 2 ta reytingli o‘yin kerak',
    ru: 'Для графика нужно минимум 2 рейтинговые партии',
    en: 'Play at least 2 rated games to see the chart',
  );
  String get vsAi => _p(uz: 'AI ga qarshi', ru: 'Против ИИ', en: 'Vs AI');
  String get passAndPlay =>
      _p(uz: 'Bitta qurilmada', ru: 'На одном устройстве', en: 'Pass & play');
  String get online => _p(uz: 'Onlayn', ru: 'Онлайн', en: 'Online');
  String vs(String name) =>
      _p(uz: '$name bilan', ru: 'Против $name', en: 'Vs. $name');
  String get whiteWon =>
      _p(uz: 'Oqlar yutdi', ru: 'Белые выиграли', en: 'White won');
  String get blackWon =>
      _p(uz: 'Qoralar yutdi', ru: 'Чёрные выиграли', en: 'Black won');
  String get yourTurn =>
      _p(uz: 'Sizning navbatingiz', ru: 'Ваш ход', en: 'Your move');
  String get continueGame =>
      _p(uz: 'DAVOM ETISH', ru: 'ПРОДОЛЖИТЬ', en: 'CONTINUE');
  String get activeGames => _p(
    uz: 'DAVOM ETAYOTGAN O‘YINLAR',
    ru: 'ТЕКУЩИЕ ПАРТИИ',
    en: 'GAMES IN PROGRESS',
  );
  String get playNow => _p(uz: 'O‘YNASH', ru: 'ИГРАТЬ', en: 'PLAY NOW');
  String get last30Days =>
      _p(uz: 'So‘nggi 30 kun', ru: 'Последние 30 дней', en: 'Last 30 days');
  String get allTime => _p(uz: 'Hammasi', ru: 'За всё время', en: 'All time');
  String get currentStreak =>
      _p(uz: 'Joriy seriya', ru: 'Текущая серия', en: 'Current streak');
  String get bestStreak =>
      _p(uz: 'Eng uzun seriya', ru: 'Лучшая серия', en: 'Best streak');
  String get opponents => _p(uz: 'RAQIBLAR', ru: 'СОПЕРНИКИ', en: 'OPPONENTS');
  String get byMode =>
      _p(uz: 'REJIMLAR BO‘YICHA', ru: 'ПО РЕЖИМАМ', en: 'BY MODE');
  String get asWhite => _p(uz: 'Oq bilan', ru: 'Белыми', en: 'As white');
  String get asBlack => _p(uz: 'Qora bilan', ru: 'Чёрными', en: 'As black');
  String get endings =>
      _p(uz: 'O‘YIN TUGASHI', ru: 'ЗАВЕРШЕНИЕ ПАРТИЙ', en: 'HOW GAMES END');
  String get avgMoves => _p(
    uz: 'O‘rtacha yurishlar',
    ru: 'Среднее число ходов',
    en: 'Average moves',
  );
  String get noOpening => _p(uz: 'Hali yo‘q', ru: 'Пока нет', en: 'None yet');
  String get favoriteOpeningHint => _p(
    uz: 'O‘ynagan o‘yinlaringizdan aniqlanadi',
    ru: 'Определяется по вашим партиям',
    en: 'Found from your games',
  );
  String get puzzleOfToday =>
      _p(uz: 'BUGUNGI MASALA', ru: 'ЗАДАЧА ДНЯ', en: "TODAY'S PUZZLE");
  String mateIn(int n) => _p(
    uz: '$n YURISHDA MOT',
    ru: 'МАТ В $n ${n == 1 ? 'ХОД' : 'ХОДА'}',
    en: 'MATE IN $n',
  );
  String mateInDesc(bool whiteToMove, int rating) => _p(
    uz: '${whiteToMove ? 'Oqlar' : 'Qoralar'} yuradi · reyting $rating',
    ru: 'Ход ${whiteToMove ? 'белых' : 'чёрных'} · рейтинг $rating',
    en: '${whiteToMove ? 'White' : 'Black'} to move · rating $rating',
  );
  String appVersion(String v) => _p(
    uz: 'ILOVA VERSIYASI $v',
    ru: 'ВЕРСИЯ ПРИЛОЖЕНИЯ $v',
    en: 'APP VERSION $v',
  );
  String get startStreak =>
      _p(uz: 'Seriyani boshlang!', ru: 'Начните серию!', en: 'Start a streak!');
  String get solvedToday =>
      _p(uz: 'Bugun yechildi', ru: 'Решено сегодня', en: 'Solved today');
  String get timeWaiting =>
      _p(uz: 'Kutish vaqti', ru: 'Время поиска', en: 'Time searching');
  String get anyRating => _p(uz: 'Istalgan', ru: 'Любой', en: 'Any');
  String get signInForRating =>
      _p(uz: 'HISOBGA KIRISH', ru: 'ВОЙТИ', en: 'SIGN IN');

  String bestRatingIs(int n) => _p(
    uz: 'Eng yuqori reyting: $n',
    ru: 'Лучший рейтинг: $n',
    en: 'Best rating: $n',
  );
  String get ratingChange30 => _p(
    uz: '30 KUNDAGI O‘ZGARISH',
    ru: 'ИЗМЕНЕНИЕ ЗА 30 ДНЕЙ',
    en: '30-DAY CHANGE',
  );
  String get last8Weeks =>
      _p(uz: 'So‘nggi 8 hafta', ru: 'Последние 8 недель', en: 'Last 8 weeks');
  String get openingsTitle => _p(uz: 'DEBYUTLAR', ru: 'ДЕБЮТЫ', en: 'OPENINGS');
  String get sidesTitle =>
      _p(uz: 'RANGLAR BO‘YICHA', ru: 'ПО ЦВЕТУ', en: 'BY COLOUR');
  String get streaksTitle =>
      _p(uz: 'G‘ALABA SERIYALARI', ru: 'СЕРИИ ПОБЕД', en: 'WIN STREAKS');
  String wdl(int w, int d, int l) => _p(
    uz: '$w G · $d D · $l M',
    ru: '$w В · $d Н · $l П',
    en: '$w W · $d D · $l L',
  );
  String gamesCount(int n) =>
      _p(uz: '$n ta o‘yin', ru: 'Партий: $n', en: '$n games');
  String winRateOf(int pct) =>
      _p(uz: '$pct% g‘alaba', ru: '$pct% побед', en: '$pct% won');

  // ---------------------------------------------------------------- ranks
  String rankName(int tier) => switch (tier) {
    0 => _p(uz: 'PIYODA', ru: 'ПЕШКА', en: 'PAWN'),
    1 => _p(uz: 'OT', ru: 'КОНЬ', en: 'KNIGHT'),
    2 => _p(uz: 'FIL', ru: 'СЛОН', en: 'BISHOP'),
    3 => _p(uz: 'RUX', ru: 'ЛАДЬЯ', en: 'ROOK'),
    4 => _p(uz: 'FARZIN', ru: 'ФЕРЗЬ', en: 'QUEEN'),
    _ => _p(uz: 'SHOH', ru: 'КОРОЛЬ', en: 'KING'),
  };
  String get maxRank =>
      _p(uz: 'Eng yuqori daraja', ru: 'Высший ранг', en: 'Top rank');

  // --------------------------------------------------------- achievements
  String get combat => _p(uz: 'O‘YINLAR', ru: 'ПАРТИИ', en: 'GAMES');
  String get puzzlesCategory =>
      _p(uz: 'MASALALAR', ru: 'ЗАДАЧИ', en: 'PUZZLES');
  String get learningCategory =>
      _p(uz: 'O‘QISH', ru: 'ОБУЧЕНИЕ', en: 'LEARNING');

  String achievementName(String id) => switch (id) {
    'first_game' => _p(
      uz: 'Birinchi o‘yin',
      ru: 'Первая партия',
      en: 'First game',
    ),
    'first_win' => _p(
      uz: 'Birinchi g‘alaba',
      ru: 'Первая победа',
      en: 'First win',
    ),
    'streak_3' => _p(uz: '3 ta ketma-ket', ru: '3 подряд', en: '3 in a row'),
    'streak_5' => _p(uz: '5 ta ketma-ket', ru: '5 подряд', en: '5 in a row'),
    'games_10' => _p(uz: '10 ta o‘yin', ru: '10 партий', en: '10 games'),
    'games_50' => _p(uz: '50 ta o‘yin', ru: '50 партий', en: '50 games'),
    'checkmate' => _p(
      uz: 'Mot bilan yutish',
      ru: 'Победа матом',
      en: 'Checkmate win',
    ),
    'beat_hard' => _p(
      uz: 'Kuchli AI ni yutish',
      ru: 'Победа над сильным ИИ',
      en: 'Beat a strong AI',
    ),
    'online_win' => _p(
      uz: 'Onlayn g‘alaba',
      ru: 'Победа онлайн',
      en: 'Online win',
    ),
    'rating_1400' => _p(
      uz: 'Reyting 1400',
      ru: 'Рейтинг 1400',
      en: 'Rating 1400',
    ),
    'puzzles_1' => _p(
      uz: 'Birinchi masala',
      ru: 'Первая задача',
      en: 'First puzzle',
    ),
    'puzzles_10' => _p(uz: '10 ta masala', ru: '10 задач', en: '10 puzzles'),
    'puzzles_50' => _p(uz: '50 ta masala', ru: '50 задач', en: '50 puzzles'),
    'puzzle_1500' => _p(
      uz: 'Masala reytingi 1500',
      ru: 'Рейтинг задач 1500',
      en: 'Puzzle rating 1500',
    ),
    'lesson_1' => _p(
      uz: 'Birinchi dars',
      ru: 'Первый урок',
      en: 'First lesson',
    ),
    'lessons_5' => _p(uz: '5 ta dars', ru: '5 уроков', en: '5 lessons'),
    'xp_500' => _p(uz: '500 XP', ru: '500 XP', en: '500 XP'),
    _ => id,
  };
}

extension StatsStringsX on AppStrings {
  StatsStrings get stats => StatsStrings(locale);
}
