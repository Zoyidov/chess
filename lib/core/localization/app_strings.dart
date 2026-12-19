import 'package:flutter/material.dart';

/// Supported application languages: Uzbek, Russian, and English.
enum AppLocale {
  uz('uz', "O'Z", 'O‘zbekcha'),
  ru('ru', 'RU', 'Русский'),
  en('en', 'EN', 'English');

  const AppLocale(this.code, this.shortLabel, this.nativeName);

  final String code;
  final String shortLabel;
  final String nativeName;

  Locale toLocale() => Locale(code);
}

/// Dedicated, immutable trilingual string registry (`uz` / `ru` / `en`).
///
/// Mirrors every screen and widget from the Strategic Chess Dribbble design.
class AppStrings {
  const AppStrings._(this.locale);

  final AppLocale locale;

  static AppStrings of(AppLocale locale) => AppStrings._(locale);

  String _pick({required String uz, required String ru, required String en}) {
    return switch (locale) {
      AppLocale.uz => uz,
      AppLocale.ru => ru,
      AppLocale.en => en,
    };
  }

  // Brand & common
  String get brandLine1 => 'JS';
  String get brandLine2 => 'CHESS';
  String get academyBrand1 => 'CHESS';
  String get academyBrand2 => 'ACADEMY';
  String get puzzlesBrand1 => 'CHESS';
  String get puzzlesBrand2 => 'PUZZLES';

  String get languageLabel => _pick(uz: 'TIL', ru: 'ЯЗЫК', en: 'LANGUAGE');
  String get darkMode =>
      _pick(uz: 'Tungi rejim', ru: 'Тёмная тема', en: 'Dark Mode');
  String get lightMode =>
      _pick(uz: 'Kunduzgi rejim', ru: 'Светлая тема', en: 'Light Mode');
  String get viewAll => _pick(uz: 'BARCHASI', ru: 'ВСЕ', en: 'VIEW ALL');
  String get viewMore => _pick(uz: 'Ko‘proq', ru: 'Ещё', en: 'View More');
  String get viewLess => _pick(uz: 'Kamroq', ru: 'Свернуть', en: 'View Less');
  String get skip =>
      _pick(uz: 'O‘TKAZIB YUBORISH', ru: 'ПРОПУСТИТЬ', en: 'SKIP');
  String get next => _pick(uz: 'KEYINGI', ru: 'ДАЛЕЕ', en: 'NEXT');
  String get help => _pick(uz: 'YORDAM?', ru: 'ПОМОЩЬ?', en: 'HELP?');
  String get or => _pick(uz: 'YOKI', ru: 'ИЛИ', en: 'OR');
  String get orContinueWith => _pick(
    uz: 'YOKI DAVOM ETING',
    ru: 'ИЛИ ПРОДОЛЖИТЬ ЧЕРЕЗ',
    en: 'OR CONTINUE WITH',
  );
  String get continueWithGoogle => _pick(
    uz: 'Google orqali davom etish',
    ru: 'Продолжить с Google',
    en: 'Continue with Google',
  );
  String get continueWithApple => _pick(
    uz: 'Apple orqali davom etish',
    ru: 'Продолжить с Apple',
    en: 'Continue with Apple',
  );
  String get continueWithEmail => _pick(
    uz: 'Email orqali davom etish',
    ru: 'Продолжить по Email',
    en: 'Continue with Email',
  );

  // Slide 1: Splash, Welcome, Choose Experience
  String get splashTitle => _pick(uz: 'SHAXMAT', ru: 'ШАХМАТЫ', en: 'CHESS');
  String get splashMotto => _pick(
    uz: 'MANTIQ.\nDIQQAT.\nG‘ALABA.',
    ru: 'ЛОГИКА.\nФОКУС.\nПОБЕДА.',
    en: 'LOGIC.\nFOCUS.\nVICTORY.',
  );
  String get splashSubMotto => _pick(
    uz: 'Har bir yurish\nongingizni charxlaydi.',
    ru: 'Каждый ход\nформирует ваш ум.',
    en: 'Every Move\nShapes Your Mind.',
  );
  String get startYourJourney => _pick(
    uz: 'SAYOHATNI BOSHLASH',
    ru: 'НАЧАТЬ ПУТЬ',
    en: 'START YOUR JOURNEY',
  );

  String get welcomeTitle => _pick(
    uz: 'JS CHESSGA\nXUSH\nKELIBSIZ',
    ru: 'ДОБРО\nПОЖАЛОВАТЬ\nВ JS CHESS',
    en: 'WELCOME\nTO\nJS CHESS',
  );
  String get playLearnCompete => _pick(
    uz: 'O‘YNA • O‘RGAN • BELLASH',
    ru: 'ИГРАЙ • УЧИСЬ • ПОБЕЖДАЙ',
    en: 'PLAY • LEARN • COMPETE',
  );
  String get welcomeSubtitle => _pick(
    uz: 'Aqlingizni charxlang, raqiblarni yenging va haqiqiy shaxmat ustasiga aylaning.',
    ru: 'Оттачивайте разум, бросайте вызов соперникам и станьте мастером шахмат.',
    en: 'Sharpen your mind, challenge opponents, and become a true chess master.',
  );

  String get chooseExperienceTitle => _pick(
    uz: 'TAJRIBANGIZNI\nTANLANG',
    ru: 'ВЫБЕРИТЕ\nСВОЙ УРОВЕНЬ',
    en: 'CHOOSE YOUR\nEXPERIENCE',
  );
  String get chooseExperienceSubtitle => _pick(
    uz: 'Shaxmat darajangizga mos keladigan tajribani tanlang.',
    ru: 'Выберите уровень, соответствующий вашим навыкам в шахматах.',
    en: 'Select the experience that matches your chess level.',
  );
  String get beginner =>
      _pick(uz: 'BOSHLANG‘ICH', ru: 'НОВИЧОК', en: 'BEGINNER');
  String get beginnerDesc => _pick(
    uz: 'Shaxmatda yangimisiz?\nSayohatni shu yerdan boshlang.',
    ru: 'Новичок в шахматах?\nНачните свой путь здесь.',
    en: 'New to chess?\nStart your journey here.',
  );
  String get intermediate =>
      _pick(uz: 'O‘RTA DARAJA', ru: 'СРЕДНИЙ', en: 'INTERMEDIATE');
  String get intermediateDesc => _pick(
    uz: 'Asoslarni bilasizmi?\nMahoratingizni oshiring.',
    ru: 'Знаете основы?\nПовысьте своё мастерство.',
    en: 'You know the basics?\nLevel up your skills.',
  );
  String get professional =>
      _pick(uz: 'PROFESSIONAL', ru: 'ПРОФИ', en: 'PROFESSIONAL');
  String get professionalDesc => _pick(
    uz: 'Kuchli raqobat izlayotgan\ntajribali o‘yinchilar uchun.',
    ru: 'Для опытных игроков,\nищущих реальный вызов.',
    en: 'For advanced players\nseeking real challenge.',
  );

  // Slide 2: Authentication
  String get signInTitle => _pick(uz: 'KIRISH', ru: 'ВХОД', en: 'SIGN IN');
  String get signInSubtitle => _pick(
    uz: 'Xush kelibsiz! Shaxmat sayohatingizni davom ettirish uchun kiring.',
    ru: 'С возвращением! Войдите, чтобы продолжить шахматный путь.',
    en: 'Welcome back! Please sign in to continue your chess journey.',
  );
  String get emailLabel => _pick(uz: 'EMAIL', ru: 'EMAIL', en: 'EMAIL');
  String get emailHint => _pick(
    uz: 'Emailingizni kiriting',
    ru: 'Введите ваш email',
    en: 'Enter your email',
  );
  String get emailAddressHint => _pick(
    uz: 'Email manzilingizni kiriting',
    ru: 'Введите адрес электронной почты',
    en: 'Enter your email address',
  );
  String get passwordLabel => _pick(uz: 'PAROL', ru: 'ПАРОЛЬ', en: 'PASSWORD');
  String get passwordHint => _pick(
    uz: 'Parolingizni kiriting',
    ru: 'Введите пароль',
    en: 'Enter your password',
  );
  String get createPasswordHint => _pick(
    uz: 'Parol yarating',
    ru: 'Создайте пароль',
    en: 'Create a password',
  );
  String get forgotPasswordLink => _pick(
    uz: 'Parolni unutdingizmi?',
    ru: 'Забыли пароль?',
    en: 'Forgot Password?',
  );

  String get createAccountTitle => _pick(
    uz: 'HISOB\nYARATISH',
    ru: 'СОЗДАТЬ\nАККАУНТ',
    en: 'CREATE\nACCOUNT',
  );
  String get createAccountCta =>
      _pick(uz: 'HISOB YARATISH', ru: 'СОЗДАТЬ АККАУНТ', en: 'CREATE ACCOUNT');
  String get createAccountSubtitle => _pick(
    uz: 'JS Chessga qo‘shiling va bugunoq mahoratingizni oshiring.',
    ru: 'Присоединяйтесь к JS Chess и развивайте навыки уже сегодня.',
    en: 'Join JS Chess and start improving your skills today.',
  );
  String get fullNameLabel =>
      _pick(uz: 'TO‘LIQ ISM', ru: 'ПОЛНОЕ ИМЯ', en: 'FULL NAME');
  String get fullNameHint => _pick(
    uz: 'To‘liq ismingizni kiriting',
    ru: 'Введите полное имя',
    en: 'Enter your full name',
  );
  String get agreeTermsPrefix =>
      _pick(uz: 'Men ', ru: 'Я согласен с ', en: 'I agree to the ');
  String get termsOfService => _pick(
    uz: 'Foydalanish shartlari',
    ru: 'Условиями сервиса',
    en: 'Terms of Service',
  );
  String get andWord => _pick(uz: ' va ', ru: ' и ', en: ' and ');
  String get privacyPolicy => _pick(
    uz: 'Maxfiylik siyosati',
    ru: 'Политикой конфиденциальности',
    en: 'Privacy Policy',
  );
  String get agreeTermsSuffix => _pick(uz: 'ga roziman', ru: '', en: '');
  String get alreadyHaveAccount => _pick(
    uz: 'HISOBINGIZ BORMI? ',
    ru: 'УЖЕ ЕСТЬ АККАУНТ? ',
    en: 'ALREADY HAVE AN ACCOUNT? ',
  );

  String get forgotPasswordTitle => _pick(
    uz: 'PAROLNI\nUNUTDINGIZMI?',
    ru: 'ЗАБЫЛИ\nПАРОЛЬ?',
    en: 'FORGOT\nPASSWORD?',
  );
  String get forgotPasswordSubtitle => _pick(
    uz: 'Xavotir olmang! Emailingizni kiriting, parolni tiklash yo‘riqnomasini yuboramiz.',
    ru: 'Не волнуйтесь! Введите email, и мы отправим инструкцию по сбросу пароля.',
    en: "No worries! Enter your email and we'll send you instructions to reset your password.",
  );
  String get sendResetLink => _pick(
    uz: 'TIKLASH HAVOLASINI YUBORISH',
    ru: 'ОТПРАВИТЬ ССЫЛКУ',
    en: 'SEND RESET LINK',
  );
  String get resetLinkSent => _pick(
    uz: 'Tiklash havolasi emailingizga yuborildi!',
    ru: 'Ссылка для сброса отправлена на ваш email!',
    en: 'Reset link sent to your email!',
  );
  String get backToSignIn =>
      _pick(uz: 'KIRISHGA QAYTISH ', ru: 'НАЗАД КО ВХОДУ ', en: 'BACK TO ');

  // Slide 3: Home & Hub
  String get navHome => _pick(uz: 'Asosiy', ru: 'Главная', en: 'Home');
  String get navPlay => _pick(uz: 'O‘yin', ru: 'Игра', en: 'Play');
  String get navLearn => _pick(uz: 'Ta’lim', ru: 'Учёба', en: 'Learn');
  String get navPuzzles => _pick(uz: 'Masalalar', ru: 'Задачи', en: 'Puzzles');
  String get navAnalytics => _pick(uz: 'Tahlil', ru: 'Стат.', en: 'Stats');
  String get navSocial => _pick(uz: 'Jamoa', ru: 'Клуб', en: 'Social');
  String get navProfile => _pick(uz: 'Profil', ru: 'Профиль', en: 'Profile');

  String get dashboardTitle =>
      _pick(uz: 'BOSHQARUV', ru: 'ДАШБОРД', en: 'DASHBOARD');
  String get goodMorningAlex => _pick(
    uz: 'Xayrli tong, Alex 👋',
    ru: 'Доброе утро, Алекс 👋',
    en: 'Good Morning, Alex 👋',
  );
  String get may => _pick(uz: 'MAY', ru: 'МАЙ', en: 'MAY');
  String get monday => _pick(uz: 'DUSHANBA', ru: 'ПОНЕДЕЛЬНИК', en: 'MONDAY');
  String get dailyRating =>
      _pick(uz: 'KUNLIK REYTING', ru: 'ДНЕВНОЙ РЕЙТИНГ', en: 'DAILY RATING');
  String get yourRating =>
      _pick(uz: 'Sizning reytingingiz', ru: 'Ваш рейтинг', en: 'Your Rating');
  String get currentRank =>
      _pick(uz: 'JORIY DARAJA', ru: 'ТЕКУЩИЙ РАНГ', en: 'CURRENT RANK');
  String get knightRank =>
      _pick(uz: 'OT (KNIGHT)', ru: 'КОНЬ (KNIGHT)', en: 'KNIGHT');
  String get todaysChallenge =>
      _pick(uz: 'BUGUNGI TOPSHIRIQ', ru: 'ЗАДАЧА ДНЯ', en: "TODAY'S CHALLENGE");
  String get mateIn2 => _pick(
    uz: '2 YURISHDA MOT',
    ru: 'МАТ В 2 ХОДА',
    en: 'CHECKMATE IN 2 MOVES',
  );
  String get mateIn2Desc => _pick(
    uz: 'Masalani yeching va\nreytingingizni oshiring!',
    ru: 'Решите задачу и\nповысьте свой рейтинг!',
    en: 'Solve the puzzle and\nboost your rating!',
  );
  String get startChallenge =>
      _pick(uz: 'BOSHLASH', ru: 'НАЧАТЬ ЗАДАЧУ', en: 'START CHALLENGE');

  String get quickActionsTitle =>
      _pick(uz: 'TEZKOR AMALLAR', ru: 'БЫСТРЫЕ ДЕЙСТВИЯ', en: 'QUICK ACTIONS');
  String get playOnline =>
      _pick(uz: 'ONLAYN O‘YNASH', ru: 'ИГРАТЬ ОНЛАЙН', en: 'PLAY ONLINE');
  String get playOnlineDesc => _pick(
    uz: 'Dunyo bo‘ylab o‘yinchilar\nbilan kuch sinashing',
    ru: 'Сразитесь с игроками\nсо всего мира',
    en: 'Challenge players\naround the world',
  );
  String get playAi =>
      _pick(uz: 'AI BILAN O‘YNASH', ru: 'ИГРАТЬ С ИИ', en: 'PLAY AI');
  String get playAiDesc => _pick(
    uz: 'Aqlli AI raqiblariga qarshi\nmahoratingizni sinang',
    ru: 'Проверьте навыки против\nумных ИИ-соперников',
    en: 'Test your skills against\nAI opponents',
  );
  String get dailyPuzzle =>
      _pick(uz: 'KUNLIK MASALA', ru: 'ЗАДАЧА ДНЯ', en: 'DAILY PUZZLE');
  String get dailyPuzzleDesc => _pick(
    uz: 'Masalalar yechib\ntaktikangizni kuchaytiring',
    ru: 'Решайте задачи и\nулучшайте тактику',
    en: 'Solve puzzles and\nimprove your tactics',
  );
  String get learnTitle => _pick(uz: 'O‘RGANISH', ru: 'ОБУЧЕНИЕ', en: 'LEARN');
  String get learnDesc => _pick(
    uz: 'Darslar, debyutlar\nva strategiya qo‘llanmalari',
    ru: 'Уроки, дебюты\nи руководства по стратегии',
    en: 'Lessons, openings\nand strategy guides',
  );
  String get motivationBanner => _pick(
    uz: 'O‘RGANISHDA DAVOM ETING.\nO‘SISHDA DAVOM ETING.\nG‘ALABADA DAVOM ETING.',
    ru: 'УЧИТЕСЬ ДАЛЬШЕ.\nРАСТИТЕ ДАЛЬШЕ.\nПОБЕЖДАЙТЕ ДАЛЬШЕ.',
    en: 'KEEP LEARNING.\nKEEP GROWING.\nKEEP WINNING.',
  );

  String get highlightsTitle =>
      _pick(uz: 'ASOSIY VOQEALAR', ru: 'ГЛАВНОЕ', en: 'HIGHLIGHTS');
  String get featuredTournament => _pick(
    uz: 'ASOSIY TURNIR',
    ru: 'ГЛАВНЫЙ ТУРНИР',
    en: 'FEATURED TOURNAMENT',
  );
  String get globalChampionship => _pick(
    uz: 'GLOBAL SHAXMAT\nCHEMPIONATI',
    ru: 'ГЛОБАЛЬНЫЙ\nЧЕМПИОНАТ',
    en: 'GLOBAL CHESS\nCHAMPIONSHIP',
  );
  String get prizePool =>
      _pick(uz: 'Mukofot fondi', ru: 'Призовой фонд', en: 'Prize Pool');
  String get players => _pick(uz: 'O‘yinchilar', ru: 'Игроки', en: 'Players');
  String get viewTournament => _pick(
    uz: 'TURNIRNI KO‘RISH',
    ru: 'СМОТРЕТЬ ТУРНИР',
    en: 'VIEW TOURNAMENT',
  );
  String get recentGames =>
      _pick(uz: 'SO‘NGGI O‘YINLAR', ru: 'НЕДАВНИЕ ИГРЫ', en: 'RECENT GAMES');
  String get win => _pick(uz: 'G‘ALABA', ru: 'ПОБЕДА', en: 'WIN');
  String get loss => _pick(uz: 'MAG‘LUBIYAT', ru: 'ПОРАЖЕНИЕ', en: 'LOSS');
  String get draw => _pick(uz: 'DURANG', ru: 'НИЧЬЯ', en: 'DRAW');
  String get continueLastMatch => _pick(
    uz: 'OXIRGI O‘YINNI DAVOM ETTIRISH',
    ru: 'ПРОДОЛЖИТЬ ПОСЛЕДНИЙ МАТЧ',
    en: 'CONTINUE LAST MATCH',
  );
  String get onlineMatchLabel =>
      _pick(uz: 'Onlayn o‘yin', ru: 'Онлайн-матч', en: 'Online Match');
  String get continueBtn =>
      _pick(uz: 'DAVOM ETISH', ru: 'ПРОДОЛЖИТЬ', en: 'CONTINUE');

  // Slide 4: Match Setup & Matchmaking
  String get chooseGameModeTitle => _pick(
    uz: 'O‘YIN REJIMINI\nTANLANG',
    ru: 'ВЫБЕРИТЕ\nРЕЖИМ ИГРЫ',
    en: 'CHOOSE\nGAME MODE',
  );
  String get chooseGameModeSub => _pick(
    uz: 'Qanday o‘ynashni tanlang va shaxmat sayohatingizni boshlang.',
    ru: 'Выберите формат игры и начните шахматное сражение.',
    en: 'Pick how you want to play and start your chess journey.',
  );
  String get onlineMatch =>
      _pick(uz: 'ONLAYN O‘YIN', ru: 'ОНЛАЙН-МАТЧ', en: 'ONLINE MATCH');
  String get onlineMatchDesc => _pick(
    uz: 'Dunyo bo‘ylab tasodifiy\no‘yinchilar bilan o‘ynang.',
    ru: 'Играйте со случайными\nсоперниками по всему миру.',
    en: 'Play with random players\naround the world.',
  );
  String get playWithFriend => _pick(
    uz: 'DO‘ST BILAN O‘YNASH',
    ru: 'ИГРА С ДРУГОМ',
    en: 'PLAY WITH FRIEND',
  );
  String get playWithFriendDesc => _pick(
    uz: 'Do‘stlaringizni taklif qiling\nva bellashuvga chorlang.',
    ru: 'Пригласите друзей и\nбросьте им вызов.',
    en: 'Invite your friends and\nchallenge them.',
  );
  String get aiMatch => _pick(uz: 'AI O‘YIN', ru: 'МАТЧ С ИИ', en: 'AI MATCH');
  String get aiMatchDesc => _pick(
    uz: 'Kuchli sun’iy intellekt\nraqiblariga qarshi o‘ynang.',
    ru: 'Сразитесь против\nпродвинутых ИИ-ботов.',
    en: 'Play against advanced\nAI opponents.',
  );
  String get localPassPlay => _pick(
    uz: 'BITTA QURILMADA (2 KISHI)',
    ru: 'ЛОКАЛЬНО (2 ИГРОКА)',
    en: 'LOCAL PASS & PLAY',
  );
  String get localPassPlayDesc => _pick(
    uz: 'Do‘stingiz bilan bitta\nqurilmada navbatma-navbat.',
    ru: 'Играйте с другом на\nодном устройстве.',
    en: 'Play with a friend on\nthe same device.',
  );

  String get aiDifficultyTitle =>
      _pick(uz: 'AI\nQABILIYATI', ru: 'СЛОЖНОСТЬ\nИИ', en: 'AI\nDIFFICULTY');
  String get aiDifficultySub => _pick(
    uz: 'Mahoratingizga mos qiyinchilik darajasini tanlang.',
    ru: 'Выберите уровень сложности, подходящий вашему опыту.',
    en: 'Select the difficulty level that matches your skills.',
  );
  String get easy => _pick(uz: 'OSON', ru: 'ЛЁГКИЙ', en: 'EASY');
  String get easyDesc => _pick(
    uz: 'Asoslarni bilasizmi?',
    ru: 'Знаете базовые ходы?',
    en: 'Know the basics?',
  );
  String get medium => _pick(uz: 'O‘RTACHA', ru: 'СРЕДНИЙ', en: 'MEDIUM');
  String get mediumDesc => _pick(
    uz: 'Sinovga tayyormisiz?',
    ru: 'Готовы к испытанию?',
    en: 'Ready for a challenge?',
  );
  String get hard => _pick(uz: 'QIYIN', ru: 'СЛОЖНЫЙ', en: 'HARD');
  String get hardDesc => _pick(
    uz: 'Tajribali o‘yinchilar uchun.',
    ru: 'Для опытных игроков.',
    en: 'For experienced players.',
  );
  String get expert => _pick(uz: 'EKSPERT', ru: 'ЭКСПЕРТ', en: 'EXPERT');
  String get expertDesc => _pick(
    uz: 'Chuqur fikrlovchilar uchun.',
    ru: 'Для сильных стратегов.',
    en: 'For advanced thinkers.',
  );
  String get grandmaster =>
      _pick(uz: 'GROSSMEYSTER', ru: 'ГРОССМЕЙСТЕР', en: 'GRANDMASTER');
  String get grandmasterDesc => _pick(
    uz: 'Faqat eng kuchlilar uchun.',
    ru: 'Только для сильнейших.',
    en: 'Only for the best.',
  );
  String get confirmSelection => _pick(
    uz: 'TANLOVNI TASDIQLASH',
    ru: 'ПОДТВЕРДИТЬ ВЫБОР',
    en: 'CONFIRM SELECTION',
  );

  String get matchmakingTitle =>
      _pick(uz: 'RAQIB QIDIRUVI', ru: 'ПОИСК МАТЧА', en: 'MATCHMAKING');
  String get searchingOpponent => _pick(
    uz: 'RAQIB QIDIRILMOQDA',
    ru: 'ПОИСК СОПЕРНИКА',
    en: 'SEARCHING FOR OPPONENT',
  );
  String get searchingDesc => _pick(
    uz: 'Sizga eng mos raqibni topmoqdamiz...\nBu ko‘p vaqt olmaydi!',
    ru: 'Подбираем лучшего соперника для вас...\nЭто не займёт много времени!',
    en: "Finding the best opponent for you...\nThis won't take long!",
  );
  String get estimatedWait => _pick(
    uz: 'Taxminiy kutish vaqti ~ 00:45',
    ru: 'Ожидаемое время ~ 00:45',
    en: 'Estimated wait time ~ 00:45',
  );
  String get searchRange =>
      _pick(uz: 'QIDIRUV ORALIG‘I', ru: 'ДИАПАЗОН ПОИСКА', en: 'SEARCH RANGE');
  String get cancelSearch => _pick(
    uz: 'QIDIRUVNI BEKOR QILISH',
    ru: 'ОТМЕНИТЬ ПОИСК',
    en: 'CANCEL SEARCH',
  );

  // Slide 5: Live Gameplay, Analysis, Match Finished
  String get liveMatch =>
      _pick(uz: 'JONLI O‘YIN', ru: 'ЖИВОЙ МАТЧ', en: 'LIVE MATCH');
  String get you => _pick(uz: 'Siz', ru: 'Вы', en: 'You');
  String get capturedPieces => _pick(
    uz: 'OLINGAN FIGURALAR',
    ru: 'СЪЕДЕННЫЕ ФИГУРЫ',
    en: 'CAPTURED PIECES',
  );
  String get gameAnalysis =>
      _pick(uz: 'O‘YIN TAHLILI', ru: 'АНАЛИЗ ПАРТИИ', en: 'GAME ANALYSIS');
  String get evaluation =>
      _pick(uz: 'BAHOLASH', ru: 'ОЦЕНКА', en: 'EVALUATION');
  String get advantageWhite =>
      _pick(uz: 'Oqlar ustunligi', ru: 'Перевес белых', en: 'Advantage White');
  String get suggestedMove => _pick(
    uz: 'TAVSIYA ETILGAN YURISH',
    ru: 'ЛУЧШИЙ ХОД',
    en: 'SUGGESTED MOVE',
  );
  String get goodMove =>
      _pick(uz: 'Yaxshi yurish', ru: 'Хороший ход', en: 'Good Move');
  String get viewAllSuggestions => _pick(
    uz: 'BARCHA TAVSIYALAR',
    ru: 'ВСЕ ПОДСКАЗКИ',
    en: 'VIEW ALL SUGGESTIONS',
  );
  String get moveHistory =>
      _pick(uz: 'YURISHLAR TARIXI', ru: 'ИСТОРИЯ ХОДОВ', en: 'MOVE HISTORY');
  String get analysisBoard =>
      _pick(uz: 'TAHLIL TAXTASI', ru: 'ДОСКА АНАЛИЗА', en: 'ANALYSIS BOARD');

  String get matchFinished =>
      _pick(uz: 'O‘YIN YAKUNLANDI', ru: 'МАТЧ ЗАВЕРШЁН', en: 'MATCH FINISHED');
  String get youWinTitle =>
      _pick(uz: 'G‘ALABA!', ru: 'ПОБЕДА!', en: 'YOU WIN!');
  String get youWinLeft => _pick(uz: 'SIZ', ru: 'ВЫ', en: 'YOU');
  String get youWinRight =>
      _pick(uz: 'YUTDINGIZ!', ru: 'ПОБЕДИЛИ!', en: 'WIN!');
  String get greatGameSubtitle => _pick(
    uz: 'Ajoyib o‘yin!\nStrategik o‘ynab g‘alabani\nqo‘lga kiritdingiz.',
    ru: 'Отличная игра!\nВы сыграли стратегически\nи одержали победу.',
    en: 'Great Game!\nYou played strategically\nand claimed victory.',
  );
  String get ratingEarned =>
      _pick(uz: 'OLINGAN REYTING', ru: 'ПРИРОСТ РЕЙТИНГА', en: 'RATING EARNED');
  String get performanceLabel =>
      _pick(uz: 'SAMARADORLIK', ru: 'ЭФФЕКТИВНОСТЬ', en: 'PERFORMANCE');
  String get excellent => _pick(uz: 'A’lo', ru: 'Отлично', en: 'Excellent');
  String get gameSummary =>
      _pick(uz: 'O‘YIN XULOSASI', ru: 'ИТОГИ ПАРТИИ', en: 'GAME SUMMARY');
  String get defeated => _pick(uz: 'MAG‘LUB', ru: 'ПОРАЖЕНИЕ', en: 'DEFEATED');
  String get accuracy => _pick(uz: 'Aniqlik', ru: 'Точность', en: 'Accuracy');
  String get brilliantMoves => _pick(
    uz: 'Ajoyib yurishlar',
    ru: 'Блестящие ходы',
    en: 'Brilliant Moves',
  );
  String get blunders =>
      _pick(uz: 'Qo‘pol xatolar', ru: 'Зевки', en: 'Blunders');
  String get movesLabel => _pick(uz: 'Yurishlar', ru: 'Ходы', en: 'Moves');
  String get shareResult =>
      _pick(uz: 'NATIJANI ULASHISH', ru: 'ПОДЕЛИТЬСЯ', en: 'SHARE RESULT');
  String get playAgain =>
      _pick(uz: 'QAYTA O‘YNASH', ru: 'ИГРАТЬ СНОВА', en: 'PLAY AGAIN');

  // Game logic: live match, results, analysis
  String get whiteSide => _pick(uz: 'Oqlar', ru: 'Белые', en: 'White');
  String get blackSide => _pick(uz: 'Qoralar', ru: 'Чёрные', en: 'Black');
  String get aiOpponent =>
      _pick(uz: 'Kompyuter (AI)', ru: 'Компьютер (ИИ)', en: 'Computer (AI)');
  String get checkLabel => _pick(uz: 'SHAX!', ru: 'ШАХ!', en: 'CHECK!');
  String get aiThinking => _pick(
    uz: 'AI o‘ylamoqda...',
    ru: 'ИИ думает...',
    en: 'AI is thinking...',
  );
  String get yourMove =>
      _pick(uz: 'Sizning navbatingiz', ru: 'Ваш ход', en: 'Your move');
  String get whiteToMove =>
      _pick(uz: 'Oqlar yuradi', ru: 'Ход белых', en: 'White to move');
  String get blackToMove =>
      _pick(uz: 'Qoralar yuradi', ru: 'Ход чёрных', en: 'Black to move');
  String get choosePromotion => _pick(
    uz: 'FIGURANI TANLANG',
    ru: 'ВЫБЕРИТЕ ФИГУРУ',
    en: 'CHOOSE A PIECE',
  );
  String get newGame =>
      _pick(uz: 'Yangi o‘yin', ru: 'Новая игра', en: 'New game');
  String get flipBoard => _pick(
    uz: 'Taxtani aylantirish',
    ru: 'Перевернуть доску',
    en: 'Flip board',
  );
  String get offerDraw => _pick(
    uz: 'Durang taklif qilish',
    ru: 'Предложить ничью',
    en: 'Offer draw',
  );
  String get resign => _pick(uz: 'Taslim bo‘lish', ru: 'Сдаться', en: 'Resign');
  String get resignConfirm => _pick(
    uz: 'Rostdan ham taslim bo‘lasizmi?',
    ru: 'Вы действительно хотите сдаться?',
    en: 'Are you sure you want to resign?',
  );
  String get cancel => _pick(uz: 'Bekor qilish', ru: 'Отмена', en: 'Cancel');
  String get accept => _pick(uz: 'Qabul qilish', ru: 'Принять', en: 'Accept');
  String get decline => _pick(uz: 'Rad etish', ru: 'Отклонить', en: 'Decline');
  String drawOfferFrom(String side) => _pick(
    uz: '$side durang taklif qilmoqda. Qabul qilasizmi?',
    ru: '$side предлагают ничью. Принять?',
    en: '$side offers a draw. Accept?',
  );
  String get aiDeclinedDraw => _pick(
    uz: 'AI durangni rad etdi',
    ru: 'ИИ отклонил ничью',
    en: 'The AI declined the draw',
  );
  String get gameOver =>
      _pick(uz: 'O‘YIN TUGADI', ru: 'ИГРА ОКОНЧЕНА', en: 'GAME OVER');
  String get reasonCheckmate => _pick(uz: 'Mat', ru: 'Мат', en: 'Checkmate');
  String get reasonStalemate => _pick(uz: 'Pat', ru: 'Пат', en: 'Stalemate');
  String get reasonFiftyMove => _pick(
    uz: '50 yurish qoidasi',
    ru: 'Правило 50 ходов',
    en: '50-move rule',
  );
  String get reasonThreefold => _pick(
    uz: 'Uch marta takrorlanish',
    ru: 'Троекратное повторение',
    en: 'Threefold repetition',
  );
  String get reasonInsufficient => _pick(
    uz: 'Mat uchun figura yetarli emas',
    ru: 'Недостаточно материала',
    en: 'Insufficient material',
  );
  String get reasonTimeout =>
      _pick(uz: 'Vaqt tugadi', ru: 'Время истекло', en: 'Time out');
  String get reasonResignation =>
      _pick(uz: 'Taslim bo‘lish', ru: 'Сдача', en: 'Resignation');
  String get reasonAgreement =>
      _pick(uz: 'Kelishuv bo‘yicha', ru: 'По соглашению', en: 'By agreement');
  String get youLostLeft => _pick(uz: 'SIZ', ru: 'ВЫ', en: 'YOU');
  String get youLostRight =>
      _pick(uz: 'YUTQAZDINGIZ', ru: 'ПРОИГРАЛИ', en: 'LOST');
  String get drawLeft => _pick(uz: 'DURANG', ru: 'НИЧЬЯ', en: 'DRAW');
  String get drawRight => '½ - ½';
  String get whiteWinsLeft => _pick(uz: 'OQLAR', ru: 'БЕЛЫЕ', en: 'WHITE');
  String get blackWinsLeft => _pick(uz: 'QORALAR', ru: 'ЧЁРНЫЕ', en: 'BLACK');
  String get winsRight => _pick(uz: 'YUTDI!', ru: 'ПОБЕДИЛИ!', en: 'WINS!');
  String get lostSubtitle => _pick(
    uz: 'Bu safar omad kulmadi.\nO‘yinni tahlil qilib,\nqayta urinib ko‘ring.',
    ru: 'В этот раз не повезло.\nРазберите партию\nи попробуйте снова.',
    en: 'Not this time.\nReview the game\nand try again.',
  );
  String get drawSubtitle => _pick(
    uz: 'Teng kurash!\nBu safar g‘olib\naniqlanmadi.',
    ru: 'Равная борьба!\nВ этот раз\nникто не победил.',
    en: 'Hard-fought!\nNobody won\nthis one.',
  );
  String get sideWonSubtitle => _pick(
    uz: 'Ajoyib o‘yin!\nIkkala o‘yinchiga\nrahmat.',
    ru: 'Отличная партия!\nСпасибо обоим\nигрокам.',
    en: 'Great game!\nWell played,\nboth of you.',
  );
  String get resultLabel => _pick(uz: 'NATIJA', ru: 'РЕЗУЛЬТАТ', en: 'RESULT');
  String get reasonLabel => _pick(uz: 'SABAB', ru: 'ПРИЧИНА', en: 'REASON');
  String get capturesLabel =>
      _pick(uz: 'Olishlar', ru: 'Взятия', en: 'Captures');
  String get checksLabel => _pick(uz: 'Shaxlar', ru: 'Шахи', en: 'Checks');
  String get timeLeftLabel =>
      _pick(uz: 'Qolgan vaqt', ru: 'Остаток времени', en: 'Time left');
  String get pgnCopied => _pick(
    uz: 'O‘yin yozuvi (PGN) nusxalandi',
    ru: 'Запись партии (PGN) скопирована',
    en: 'Game record (PGN) copied',
  );
  String get advantageBlack => _pick(
    uz: 'Qoralar ustunligi',
    ru: 'Перевес чёрных',
    en: 'Advantage Black',
  );
  String get equalPosition =>
      _pick(uz: 'Teng pozitsiya', ru: 'Равная позиция', en: 'Equal position');
  String mateIn(int n) =>
      _pick(uz: '$n yurishda mat', ru: 'Мат в $n ход.', en: 'Mate in $n');
  String get analysing =>
      _pick(uz: 'Tahlil qilinmoqda...', ru: 'Анализ...', en: 'Analysing...');
  String get showOnBoard => _pick(
    uz: 'TAXTADA KO‘RSATISH',
    ru: 'ПОКАЗАТЬ НА ДОСКЕ',
    en: 'SHOW ON BOARD',
  );
  String get noMovesYet => _pick(
    uz: 'Hali yurish qilinmagan',
    ru: 'Ходов пока нет',
    en: 'No moves yet',
  );
  String get gameIsOver =>
      _pick(uz: 'O‘yin tugagan', ru: 'Игра окончена', en: 'The game is over');
  String get blackToMoveAndWin => _pick(
    uz: 'Qoralar yuradi va yutadi',
    ru: 'Чёрные начинают и выигрывают',
    en: 'Black to move and win',
  );
  String mateInMoves(int n) => _pick(
    uz: '$n yurishda mat qiling',
    ru: 'Поставьте мат в $n ход.',
    en: 'Find mate in $n',
  );
  String get wrongMove => _pick(
    uz: 'Noto‘g‘ri yurish. Qayta urinib ko‘ring',
    ru: 'Неверный ход. Попробуйте ещё',
    en: 'Wrong move. Try again',
  );
  String get correctMove => _pick(uz: 'To‘g‘ri!', ru: 'Верно!', en: 'Correct!');
  String get noHintsLeft => _pick(
    uz: 'Yordamlar tugadi',
    ru: 'Подсказки закончились',
    en: 'No hints left',
  );
  String mistakesCount(int n) =>
      _pick(uz: 'Xatolar: $n', ru: 'Ошибки: $n', en: 'Mistakes: $n');

  // Slide 6: Chess Academy
  String get masterTheGame => _pick(
    uz: 'O‘YINNI\nEGALLANG.',
    ru: 'ОСВОЙТЕ\nИГРУ.',
    en: 'MASTER\nTHE GAME.',
  );
  String get academySub => _pick(
    uz: 'Shaxmat mahoratingizni qadamma-qadam o‘rganing va mashq qiling.',
    ru: 'Изучайте, практикуйтесь и улучшайте шахматы шаг за шагом.',
    en: 'Learn, practice and improve your chess skills step by step.',
  );
  String get yourProgress =>
      _pick(uz: 'SIZNING RIVOJINGIZ', ru: 'ВАШ ПРОГРЕСС', en: 'YOUR PROGRESS');
  String get level12 =>
      _pick(uz: '12-DARAJA', ru: 'УРОВЕНЬ 12', en: 'LEVEL 12');
  String get advancedLearner => _pick(
    uz: 'Ilg‘or o‘rganuvchi',
    ru: 'Продвинутый ученик',
    en: 'Advanced Learner',
  );
  String get continueLearning => _pick(
    uz: 'O‘QISHNI DAVOM ETTIRISH',
    ru: 'ПРОДОЛЖИТЬ ОБУЧЕНИЕ',
    en: 'CONTINUE LEARNING',
  );
  String get italianGame => _pick(
    uz: 'Italyancha partiya',
    ru: 'Итальянская партия',
    en: 'The Italian Game',
  );
  String get italianGameMeta => _pick(
    uz: 'Debyut • 8 tadan 4-dars',
    ru: 'Дебют • Урок 4 из 8',
    en: 'Opening • Lesson 4 of 8',
  );
  String get italianGameDesc => _pick(
    uz: 'Klassik Italyancha partiyani o‘rganing va markazni nazorat qiling.',
    ru: 'Изучите классический дебют и контролируйте центр.',
    en: 'Learn the classic Italian Game and control the center.',
  );
  String get resumeLesson =>
      _pick(uz: 'DARSNI DAVOM ETISH', ru: 'К УРОКУ', en: 'RESUME LESSON');
  String get dailyLesson =>
      _pick(uz: 'KUNLIK DARS', ru: 'УРОК ДНЯ', en: 'DAILY LESSON');
  String get tacticalAwareness => _pick(
    uz: 'Taktik hushyorlik',
    ru: 'Тактическое видение',
    en: 'Tactical Awareness',
  );
  String get tacticalAwarenessDesc => _pick(
    uz: 'Muhim vaziyatlarda eng yaxshi yurishni toping.',
    ru: 'Находите лучший ход в критических позициях.',
    en: 'Find the best move in critical positions.',
  );

  String get lessonsTitle => _pick(uz: 'DARSLAR', ru: 'УРОКИ', en: 'LESSONS');
  String get lessonsSub => _pick(
    uz: 'O‘rganishni boshlash va o‘yiningizni yaxshilash uchun mavzuni tanlang.',
    ru: 'Выберите тему, чтобы начать обучение и улучшить свою игру.',
    en: 'Choose a topic to start learning and improve your game.',
  );
  String get opening => _pick(uz: 'DEBYUT', ru: 'ДЕБЮТ', en: 'OPENING');
  String get openingDesc => _pick(
    uz: 'Debyut tamoyillari va strategiyalari bilan kuchli asos quring.',
    ru: 'Постройте прочный фундамент на принципах дебюта.',
    en: 'Build strong foundations with opening principles and strategies.',
  );
  String get middleGame =>
      _pick(uz: 'MITTELSHPIL', ru: 'МИТТЕЛЬШПИЛЬ', en: 'MIDDLE GAME');
  String get middleGameDesc => _pick(
    uz: 'Ustunlikka erishish uchun taktika va pozitsion o‘yinni o‘rganing.',
    ru: 'Изучайте тактику и позиционную игру для перевеса.',
    en: 'Learn tactics, positional play and strategy to gain the advantage.',
  );
  String get endgame => _pick(uz: 'ENDSHPIL', ru: 'ЭНДШПИЛЬ', en: 'ENDGAME');
  String get endgameDesc => _pick(
    uz: 'Endshpil texnikasini egallab, ustunlikni g‘alabaga aylantiring.',
    ru: 'Освойте технику эндшпиля и доводите перевес до победы.',
    en: 'Master the endgame techniques and convert your advantage.',
  );
  String levelN(int n) =>
      _pick(uz: '$n-DARAJA', ru: 'УРОВЕНЬ $n', en: 'LEVEL $n');
  String lessonsDoneOf(int done, int total) => _pick(
    uz: '$total tadan $done ta dars tugatildi',
    ru: 'Пройдено уроков: $done из $total',
    en: '$done of $total lessons done',
  );
  String lessonMeta(String topic, int index, int total) => _pick(
    uz: '$topic • $total tadan $index-dars',
    ru: '$topic • Урок $index из $total',
    en: '$topic • Lesson $index of $total',
  );
  String stepOf(int step, int total) => _pick(
    uz: 'QADAM $step / $total',
    ru: 'ШАГ $step / $total',
    en: 'STEP $step / $total',
  );
  String get nextStep => _pick(uz: 'KEYINGISI', ru: 'ДАЛЕЕ', en: 'NEXT');
  String get finishLesson =>
      _pick(uz: 'DARSNI TUGATISH', ru: 'ЗАВЕРШИТЬ УРОК', en: 'FINISH LESSON');
  String get startLesson =>
      _pick(uz: 'DARSNI BOSHLASH', ru: 'НАЧАТЬ УРОК', en: 'START LESSON');
  String get exerciseLabel =>
      _pick(uz: 'MASHQ', ru: 'УПРАЖНЕНИЕ', en: 'EXERCISE');
  String get theoryLabel => _pick(uz: 'NAZARIYA', ru: 'ТЕОРИЯ', en: 'THEORY');
  String get tryAgain => _pick(uz: 'Qaytadan', ru: 'Заново', en: 'Try again');
  String get exerciseDone => _pick(
    uz: 'Barakalla, to‘g‘ri!',
    ru: 'Отлично, верно!',
    en: 'Well done, that’s right!',
  );
  String get goodMoveKeepGoing => _pick(
    uz: 'To‘g‘ri, davom eting',
    ru: 'Верно, продолжайте',
    en: 'Right, keep going',
  );
  String get notThisMove => _pick(
    uz: 'Bu yurish emas, yana urinib ko‘ring',
    ru: 'Не этот ход, попробуйте ещё',
    en: 'Not that move, try again',
  );
  String get thatIsStalemate => _pick(
    uz: 'Bu pat – durang! Boshqa yurishni toping',
    ru: 'Это пат, ничья! Найдите другой ход',
    en: 'That’s stalemate, a draw! Find another move',
  );
  String get notMateYet => _pick(
    uz: 'Bu mat emas, yana urinib ko‘ring',
    ru: 'Это не мат, попробуйте ещё',
    en: 'That’s not mate, try again',
  );
  String get completedLabel =>
      _pick(uz: 'Tugatilgan', ru: 'Пройден', en: 'Completed');
  String get allLessonsDone => _pick(
    uz: 'Barcha darslar tugatildi! Istalganini qayta o‘tishingiz mumkin.',
    ru: 'Все уроки пройдены! Любой можно пройти заново.',
    en: 'All lessons done! You can replay any of them.',
  );
  String get learnerBeginner => _pick(
    uz: 'Boshlovchi o‘rganuvchi',
    ru: 'Начинающий ученик',
    en: 'Beginner Learner',
  );
  String get learnerIntermediate => _pick(
    uz: 'O‘rta darajadagi o‘rganuvchi',
    ru: 'Ученик среднего уровня',
    en: 'Intermediate Learner',
  );
  String get learnerAdvanced => advancedLearner;
  String get mistakesLabel =>
      _pick(uz: 'Xatolar', ru: 'Ошибки', en: 'Mistakes');

  String lessonsCount(int count) =>
      _pick(uz: '$count dars', ru: '$count уроков', en: '$count Lessons');

  String get lessonComplete => _pick(
    uz: 'DARS\nYAKUNLANDI!',
    ru: 'УРОК\nЗАВЕРШЁН!',
    en: 'LESSON\nCOMPLETE!',
  );
  String get lessonCompleteSub => _pick(
    uz: 'Barakalla! Darsni muvaffaqiyatli yakunladingiz.',
    ru: 'Отличная работа! Вы успешно завершили урок.',
    en: "Great job! You've completed the lesson successfully.",
  );
  String get xpEarned =>
      _pick(uz: 'OLINGAN XP', ru: 'ПОЛУЧЕНО XP', en: 'XP EARNED');
  String get xpPoints =>
      _pick(uz: 'Tajriba ballari', ru: 'Очки опыта', en: 'Experience Points');
  String get timeTaken =>
      _pick(uz: 'SARFLANGAN VAQT', ru: 'ЗАТРАЧЕННОЕ ВРЕМЯ', en: 'TIME TAKEN');
  String get minutes => _pick(uz: 'Daqiqa', ru: 'Минуты', en: 'Minutes');
  String get greatPerformance => _pick(
    uz: 'A’lo natija',
    ru: 'Отличный результат',
    en: 'Great Performance',
  );
  String get totalXp => _pick(uz: 'JAMI XP', ru: 'ВСЕГО XP', en: 'TOTAL XP');
  String get nextLesson =>
      _pick(uz: 'KEYINGI DARS', ru: 'СЛЕДУЮЩИЙ УРОК', en: 'NEXT LESSON');
  String get defendingEndgame => _pick(
    uz: 'Endshpilda himoyalanish',
    ru: 'Защита в эндшпиле',
    en: 'Defending in Endgame',
  );
  String get defendingEndgameDesc => _pick(
    uz: 'Asosiy himoya usullari va qutqaruv strategiyalarini o‘rganing.',
    ru: 'Изучите ключевые методы защиты и спасения партий.',
    en: 'Learn key defending techniques and saving strategies.',
  );
  String get backToLessons => _pick(
    uz: 'DARSLARGA QAYTISH',
    ru: 'НАЗАД К УРОКАМ',
    en: 'BACK TO LESSONS',
  );

  // Slide 7: Chess Puzzles
  String get puzzleOfTheDay =>
      _pick(uz: 'KUN\nMASALASI', ru: 'ЗАДАЧА\nДНЯ', en: 'PUZZLE\nOF THE DAY');
  String get puzzleOfTheDaySub => _pick(
    uz: 'Har kuni yangi masala bilan mahoratingizni charxlang.',
    ru: 'Оттачивайте навыки новой задачей каждый день.',
    en: 'Sharpen your skills with a new puzzle every day.',
  );
  String get todaysPuzzle => _pick(
    uz: 'BUGUNGI MASALA',
    ru: 'СЕГОДНЯШНЯЯ ЗАДАЧА',
    en: "TODAY'S PUZZLE",
  );
  String get todaysPuzzleDesc => _pick(
    uz: 'Oqlar yutishi uchun eng yaxshi yurishni toping.',
    ru: 'Найдите лучший ход за белых для победы.',
    en: 'Find the best move for White to win.',
  );
  String get dayStreak =>
      _pick(uz: 'KUNLIK SERIYA', ru: 'ДНЕЙ ПОДРЯД', en: 'DAY STREAK');
  String get keepItUp =>
      _pick(uz: 'Shunday davom eting!', ru: 'Так держать!', en: 'Keep it up!');
  String get keepStreakDesc => _pick(
    uz: 'Seriyangiz uzilmasligi uchun har kuni masala yeching.',
    ru: 'Решайте задачи каждый день, чтобы сохранить серию.',
    en: 'Solve puzzles daily to keep your streak alive.',
  );
  String get puzzleStats => _pick(
    uz: 'MASALA STATISTIKASI',
    ru: 'СТАТИСТИКА ЗАДАЧ',
    en: 'PUZZLE STATISTICS',
  );
  String get solved => _pick(uz: 'Yechilgan', ru: 'Решено', en: 'Solved');
  String get avgTime =>
      _pick(uz: 'O‘rt. vaqt', ru: 'Сред. время', en: 'Avg. Time');
  String get ratingLabel => _pick(uz: 'Reyting', ru: 'Рейтинг', en: 'Rating');
  String get startPuzzle =>
      _pick(uz: 'MASALANI BOSHLASH', ru: 'НАЧАТЬ ЗАДАЧУ', en: 'START PUZZLE');

  String get puzzleNumber =>
      _pick(uz: 'MASALA #421', ru: 'ЗАДАЧА #421', en: 'PUZZLE #421');
  String get movesCaps => _pick(uz: 'YURISHLAR', ru: 'ХОДЫ', en: 'MOVES');
  String get ratingCaps => _pick(uz: 'REYTING', ru: 'РЕЙТИНГ', en: 'RATING');
  String get timeCaps => _pick(uz: 'VAQT', ru: 'ВРЕМЯ', en: 'TIME');
  String get whiteToMoveAndWin => _pick(
    uz: 'Oqlar yuradi va yutadi',
    ru: 'Ход белых, выигрыш',
    en: 'White to move and win',
  );
  String get hint => _pick(uz: 'YORDAM', ru: 'ПОДСКАЗКА', en: 'HINT');
  String get undo => _pick(uz: 'ORQAGA', ru: 'ОТМЕНА', en: 'UNDO');
  String get reset => _pick(uz: 'QAYTA', ru: 'СБРОС', en: 'RESET');

  String get puzzleComplete =>
      _pick(uz: 'MASALA YECHILDI', ru: 'ЗАДАЧА РЕШЕНА', en: 'PUZZLE COMPLETE');
  String get wellDone =>
      _pick(uz: 'BARAKALLA!', ru: 'ОТЛИЧНО!', en: 'WELL DONE!');
  String get solvedPuzzleSub => _pick(
    uz: 'Siz masalani to‘g‘ri yechdingiz.',
    ru: 'Вы успешно решили задачу.',
    en: 'You solved the puzzle.',
  );
  String get ratingGained =>
      _pick(uz: 'REYTING O‘SISHI', ru: 'ПРИРОСТ РЕЙТИНГА', en: 'RATING GAINED');
  String get solvedMoves =>
      _pick(uz: 'YECHILGAN YURISHLAR', ru: 'РЕШЁННЫЕ ХОДЫ', en: 'SOLVED MOVES');
  String get bestMove =>
      _pick(uz: 'ENG YAXSHI YURISH', ru: 'ЛУЧШИЙ ХОД', en: 'BEST MOVE');
  String get difficultyCaps =>
      _pick(uz: 'QIYINCHILIK', ru: 'СЛОЖНОСТЬ', en: 'DIFFICULTY');
  String get nextPuzzle =>
      _pick(uz: 'KEYINGI MASALA', ru: 'СЛЕДУЮЩАЯ ЗАДАЧА', en: 'NEXT PUZZLE');
  String get nextPuzzleDesc => _pick(
    uz: 'Oldinga siljiganingiz sari masalalar murakkablashadi.',
    ru: 'По мере роста задачи становятся сложнее.',
    en: 'Puzzles get harder as you improve.',
  );

  // Slide 8: Analytics, Game History, Performance
  String get analyticsTitle =>
      _pick(uz: 'ANALITIKA', ru: 'АНАЛИТИКА', en: 'ANALYTICS');
  String get overview => _pick(uz: 'UMUMIY', ru: 'ОБЗОР', en: 'OVERVIEW');
  String get growth => _pick(uz: 'O‘SISH', ru: 'РОСТ', en: 'GROWTH');
  String get performanceCaps =>
      _pick(uz: 'SAMARADORLIK', ru: 'ЭФФЕКТ.', en: 'PERFORMANCE');
  String get currentRating =>
      _pick(uz: 'JORIY REYTING', ru: 'ТЕКУЩИЙ РЕЙТИНГ', en: 'CURRENT RATING');
  String get bestRating => _pick(
    uz: 'Eng yuqori reyting: 1520',
    ru: 'Лучший рейтинг: 1520',
    en: 'Best Rating: 1520',
  );
  String get days30 => _pick(uz: '30 kun', ru: '30 дней', en: '30 Days');
  String get winRate =>
      _pick(uz: 'G‘ALABA FOIZI', ru: 'ПРОЦЕНТ ПОБЕД', en: 'WIN RATE');
  String get gamesPlayed =>
      _pick(uz: 'O‘YNALGAN O‘YINLAR', ru: 'СЫГРАНО ПАРТИЙ', en: 'GAMES PLAYED');
  String get thisMonth =>
      _pick(uz: 'Shu oy', ru: 'В этом месяце', en: 'This Month');
  String get eloGrowth =>
      _pick(uz: 'ELO O‘SISHI', ru: 'РОСТ ELO', en: 'ELO GROWTH');
  String get ratingPoints =>
      _pick(uz: 'Reyting ballari', ru: 'Очков рейтинга', en: 'Rating Points');

  String get gameHistory =>
      _pick(uz: 'O‘YINLAR TARIXI', ru: 'ИСТОРИЯ ИГР', en: 'GAME HISTORY');
  String get allGames => _pick(uz: 'BARCHASI', ru: 'ВСЕ ИГРЫ', en: 'ALL GAMES');
  String get winsTab => _pick(uz: 'G‘ALABALAR', ru: 'ПОБЕДЫ', en: 'WINS');
  String get lossesTab =>
      _pick(uz: 'MAG‘LUBIYAT', ru: 'ПОРАЖЕНИЯ', en: 'LOSSES');
  String get drawsTab => _pick(uz: 'DURANGLAR', ru: 'НИЧЬИ', en: 'DRAWS');

  String get performanceTitle =>
      _pick(uz: 'SAMARADORLIK', ru: 'ПОКАЗАТЕЛИ', en: 'PERFORMANCE');
  String get analysisTab => _pick(uz: 'TAHLIL', ru: 'АНАЛИЗ', en: 'ANALYSIS');
  String get trendsTab => _pick(uz: 'TRENDLAR', ru: 'ТРЕНДЫ', en: 'TRENDS');
  String get breakdownTab =>
      _pick(uz: 'TAFSILOT', ru: 'РАЗБОР', en: 'BREAKDOWN');
  String get overallAccuracy =>
      _pick(uz: 'UMUMIY ANIQLIK', ru: 'ОБЩАЯ ТОЧНОСТЬ', en: 'OVERALL ACCURACY');
  String get moveQuality =>
      _pick(uz: 'YURISHLAR SIFATI', ru: 'КАЧЕСТВО ХОДОВ', en: 'MOVE QUALITY');
  String get brilliant => _pick(uz: 'AJOYIB', ru: 'БЛЕСТЯЩИЕ', en: 'BRILLIANT');
  String get great => _pick(uz: 'ZO‘R', ru: 'ОТЛИЧНЫЕ', en: 'GREAT');
  String get good => _pick(uz: 'YAXSHI', ru: 'ХОРОШИЕ', en: 'GOOD');
  String get inaccuracy =>
      _pick(uz: 'NOANIQLIK', ru: 'НЕТОЧНОСТИ', en: 'INACCURACY');
  String get mistakes => _pick(uz: 'XATOLAR', ru: 'ОШИБКИ', en: 'MISTAKES');
  String get accuracyOverTime => _pick(
    uz: 'VAQT BO‘YICHA ANIQLIK',
    ru: 'ТОЧНОСТЬ ПО ВРЕМЕНИ',
    en: 'ACCURACY OVER TIME',
  );

  // Slide 9: Leaderboard, Tournament, Community
  String get leaderboard =>
      _pick(uz: 'REYTING JADVALI', ru: 'ЛИДЕРБОРД', en: 'LEADERBOARD');
  String get globalLeaderboard => _pick(
    uz: 'GLOBAL\nREYTING',
    ru: 'МИРОВОЙ\nРЕЙТИНГ',
    en: 'GLOBAL\nLEADERBOARD',
  );
  String get globalLeaderboardSub => _pick(
    uz: 'Dunyo bo‘ylab eng kuchli shaxmatchilar.',
    ru: 'Лучшие шахматисты со всего мира.',
    en: 'Top players from around the world.',
  );
  String get globalScope => _pick(uz: 'GLOBAL', ru: 'МИР', en: 'GLOBAL');
  String get countryScope => _pick(uz: 'MAMLAKAT', ru: 'СТРАНА', en: 'COUNTRY');
  String get weekly => _pick(uz: 'HAFTALIK', ru: 'НЕДЕЛЯ', en: 'WEEKLY');
  String get monthly => _pick(uz: 'OYLIK', ru: 'МЕСЯЦ', en: 'MONTHLY');
  String get allTime =>
      _pick(uz: 'BARCHA VAQT', ru: 'ВСЁ ВРЕМЯ', en: 'ALL TIME');
  String get yourRank =>
      _pick(uz: 'SIZNING O‘RNINGIZ', ru: 'ВАШЕ МЕСТО', en: 'YOUR RANK');

  String get tournamentTitle =>
      _pick(uz: 'TURNIR', ru: 'ТУРНИР', en: 'TOURNAMENT');
  String get ongoing => _pick(uz: 'DAVOM ETMOQDA', ru: 'ИДЁТ', en: 'ONGOING');
  String get roundsSwiss => _pick(
    uz: '9 TUR SHVEYTSAR',
    ru: '9 ТУРОВ ШВЕЙЦАРКА',
    en: '9 ROUNDS SWISS',
  );
  String get totalPrize =>
      _pick(uz: 'Umumiy mukofot', ru: 'Общий приз', en: 'Total Prize');
  String get schedule => _pick(uz: 'JADVAL', ru: 'РАСПИСАНИЕ', en: 'SCHEDULE');
  String get standings =>
      _pick(uz: 'NATIJALAR', ru: 'ТАБЛИЦА', en: 'STANDINGS');
  String get details => _pick(uz: 'TAFSILOTLAR', ru: 'ДЕТАЛИ', en: 'DETAILS');
  String get viewLiveGames => _pick(
    uz: 'JONLI O‘YINLARNI KO‘RISH',
    ru: 'СМОТРЕТЬ ИГРЫ',
    en: 'VIEW LIVE GAMES',
  );

  String get communityTitle =>
      _pick(uz: 'JAMOA', ru: 'СООБЩЕСТВО', en: 'COMMUNITY');
  String get friendsActivity => _pick(
    uz: 'DO‘STLAR FAOLLIGI',
    ru: 'АКТИВНОСТЬ ДРУЗЕЙ',
    en: 'FRIENDS ACTIVITY',
  );
  String get challengeAFriend => _pick(
    uz: 'DO‘STNI BELLASHUVGA CHORLASH',
    ru: 'ВЫЗВАТЬ ДРУГА',
    en: 'CHALLENGE A FRIEND',
  );
  String get challengeBtn =>
      _pick(uz: 'CHORLASH', ru: 'ВЫЗОВ', en: 'CHALLENGE');
  String get liveMatches =>
      _pick(uz: 'JONLI O‘YINLAR', ru: 'ЖИВЫЕ МАТЧИ', en: 'LIVE MATCHES');
  String get liveBadge => _pick(uz: 'JONLI', ru: 'LIVE', en: 'LIVE');
  String get spectate => _pick(uz: 'KUZATISH', ru: 'СМОТРЕТЬ', en: 'SPECTATE');

  // Slide 10: Profile, Achievements, Settings
  String get profileTitle => _pick(uz: 'PROFIL', ru: 'ПРОФИЛЬ', en: 'PROFILE');
  String get proMember =>
      _pick(uz: 'Pro A’zo', ru: 'Pro Подписка', en: 'Pro Member');
  String get memberSince => _pick(
    uz: '2024-yil yanvardan beri a’zo',
    ru: 'В клубе с янв. 2024',
    en: 'Member since Jan 2024',
  );
  String get rapidRating =>
      _pick(uz: 'RAPID REYTING', ru: 'РАПИД РЕЙТИНГ', en: 'RAPID RATING');
  String get gamesCaps => _pick(uz: 'O‘YINLAR', ru: 'ПАРТИИ', en: 'GAMES');
  String get playStyle =>
      _pick(uz: 'O‘YIN USLUBI', ru: 'СТИЛЬ ИГРЫ', en: 'PLAY STYLE');
  String get aggressive =>
      _pick(uz: 'Tajovuzkor', ru: 'Агрессивный', en: 'Aggressive');
  String get strategic =>
      _pick(uz: 'Strategik', ru: 'Стратегический', en: 'Strategic');
  String get defensive =>
      _pick(uz: 'Himoyaviy', ru: 'Оборонительный', en: 'Defensive');
  String get favoriteOpening =>
      _pick(uz: 'SEVIMLI DEBYUT', ru: 'ЛЮБИМЫЙ ДЕБЮТ', en: 'FAVORITE OPENING');
  String get sicilianDefense => _pick(
    uz: 'Sitsiliya himoyasi',
    ru: 'Сицилианская защита',
    en: 'Sicilian Defense',
  );
  String get achievementsTitle =>
      _pick(uz: 'YUTUQLAR', ru: 'ДОСТИЖЕНИЯ', en: 'ACHIEVEMENTS');
  String get badgesTab => _pick(uz: 'NISHONLAR', ru: 'ЗНАЧКИ', en: 'BADGES');
  String get titlesTab => _pick(uz: 'UNVONLAR', ru: 'ТИТУЛЫ', en: 'TITLES');
  String get milestonesTab =>
      _pick(uz: 'BOSQICHLAR', ru: 'ЭТАПЫ', en: 'MILESTONES');
  String get totalAchievements => _pick(
    uz: 'JAMI YUTUQLAR',
    ru: 'ВСЕГО ДОСТИЖЕНИЙ',
    en: 'TOTAL ACHIEVEMENTS',
  );
  String get earned => _pick(uz: 'Olingan', ru: 'Получено', en: 'Earned');
  String get locked => _pick(uz: 'Qulflangan', ru: 'Закрыто', en: 'Locked');

  String get settingsTitle =>
      _pick(uz: 'SOZLAMALAR', ru: 'НАСТРОЙКИ', en: 'SETTINGS');
  String get preferences =>
      _pick(uz: 'AFZALLIKLAR', ru: 'НАСТРОЙКИ', en: 'PREFERENCES');
  String get soundEffects => _pick(
    uz: 'Tovush effektlari',
    ru: 'Звуковые эффекты',
    en: 'Sound Effects',
  );
  String get backgroundMusic =>
      _pick(uz: 'Fon musiqasi', ru: 'Фоновая музыка', en: 'Background Music');
  String get notifications =>
      _pick(uz: 'Bildirishnomalar', ru: 'Уведомления', en: 'Notifications');
  String get piecesTaken => _pick(uz: 'Olingan', ru: 'Взято', en: 'Taken');
  String get piecesLost => _pick(uz: 'Berilgan', ru: 'Отдано', en: 'Lost');
  String get gameMenu =>
      _pick(uz: 'O‘yin menyusi', ru: 'Меню партии', en: 'Game menu');
  String premoveSet(String from, String to) => _pick(
    uz: 'Oldindan yurish: $from → $to',
    ru: 'Предход: $from → $to',
    en: 'Premove: $from → $to',
  );
  String get vibration =>
      _pick(uz: 'Tebranish', ru: 'Вибрация', en: 'Vibration');
  String get boardTheme =>
      _pick(uz: 'TAXTA MAVZUSI', ru: 'ТЕМА ДОСКИ', en: 'BOARD THEME');
  String get pieceSet =>
      _pick(uz: 'DONALAR USLUBI', ru: 'СТИЛЬ ФИГУР', en: 'PIECE STYLE');
  String get pixelPieces => _pick(uz: 'Piksel', ru: 'Пиксель', en: 'Pixel');
  String get pieceSize =>
      _pick(uz: 'DONALAR O‘LCHAMI', ru: 'РАЗМЕР ФИГУР', en: 'PIECE SIZE');
  String get boardLook =>
      _pick(uz: 'Taxta ko‘rinishi', ru: 'Вид доски', en: 'Board look');
  String get playAs =>
      _pick(uz: 'QAYSI RANGDA O‘YNAYSIZ', ru: 'ЗА КОГО ИГРАЕТЕ', en: 'PLAY AS');
  String get sideWhite => _pick(uz: 'Oq', ru: 'Белые', en: 'White');
  String get sideBlack => _pick(uz: 'Qora', ru: 'Чёрные', en: 'Black');
  String get sideRandom => _pick(uz: 'Tasodifiy', ru: 'Случайно', en: 'Random');
  String get gameClock => _pick(
    uz: 'VAQT (HAR TOMONGA, DAQIQA)',
    ru: 'ВРЕМЯ (НА СТОРОНУ, МИН)',
    en: 'TIME (PER SIDE, MIN)',
  );
  String get untimed => _pick(uz: 'Vaqtsiz', ru: 'Без часов', en: 'No clock');
  String get standardPieces =>
      _pick(uz: 'Standart', ru: 'Стандарт', en: 'Standard');
  String get classicTheme =>
      _pick(uz: 'Klassik', ru: 'Классика', en: 'Classic');
  String get woodTheme => _pick(uz: 'Yog‘och', ru: 'Дерево', en: 'Wood');
  String get blueTheme => _pick(uz: 'Moviy', ru: 'Синяя', en: 'Blue');
  String get greenTheme => _pick(uz: 'Yashil', ru: 'Зелёная', en: 'Green');
  String get marbleTheme => _pick(uz: 'Marmar', ru: 'Мрамор', en: 'Marble');
  String get walnutTheme => _pick(uz: 'Yong‘oq', ru: 'Орех', en: 'Walnut');
  String get oceanTheme => _pick(uz: 'Okean', ru: 'Океан', en: 'Ocean');
  String get coralTheme => _pick(uz: 'Marjon', ru: 'Коралл', en: 'Coral');
  String get purpleTheme =>
      _pick(uz: 'Binafsha', ru: 'Фиолетовая', en: 'Purple');
  String get nightTheme => _pick(uz: 'Tun', ru: 'Ночь', en: 'Night');
  String get moveQualityIcons => _pick(
    uz: 'Yurish baholari ikonkasi',
    ru: 'Значки оценки ходов',
    en: 'Move quality icons',
  );
  String get openingsTitle =>
      _pick(uz: 'DEBYUTLAR', ru: 'ДЕБЮТЫ', en: 'OPENINGS');
  String get openingsDesc => _pick(
    uz: 'Mashhur debyutlarni yurishma-yurish izoh bilan o‘rganing.',
    ru: 'Изучайте популярные дебюты ход за ходом с пояснениями.',
    en: 'Learn popular openings move by move, with notes.',
  );
  String openingsCount(int n) =>
      _pick(uz: '$n ta debyut', ru: 'Дебютов: $n', en: '$n openings');
  String get forWhite => _pick(uz: 'Oq uchun', ru: 'За белых', en: 'For White');
  String get forBlack =>
      _pick(uz: 'Qora uchun', ru: 'За чёрных', en: 'For Black');
  String get startPosition => _pick(
    uz: 'Boshlang‘ich holat. «Keyingi» tugmasini bosing.',
    ru: 'Начальная позиция. Нажмите «Далее».',
    en: 'Starting position. Tap Next.',
  );
  String openingMoveOf(int i, int n) =>
      _pick(uz: 'Yurish $i / $n', ru: 'Ход $i из $n', en: 'Move $i of $n');
  String get previous => _pick(uz: 'Oldingi', ru: 'Назад', en: 'Back');
  String get nextMove => _pick(uz: 'Keyingi', ru: 'Далее', en: 'Next');
  String get practiceOpening =>
      _pick(uz: 'Mashq qilish', ru: 'Потренироваться', en: 'Practise');
  String get aiOpening =>
      _pick(uz: 'AI DEBYUTI', ru: 'ДЕБЮТ ИИ', en: 'AI OPENING');
  String get aiOpeningNone =>
      _pick(uz: 'Tanlanmagan', ru: 'Не выбран', en: 'None');
  String get aiOpeningHint => _pick(
    uz: 'Ixtiyoriy: AI shu debyutni o‘ynaydi, siz chetga chiqsangiz o‘zi o‘ylaydi.',
    ru: 'Необязательно: ИИ играет этот дебют, а если вы отклонитесь, думает сам.',
    en: 'Optional: the AI plays this opening, and thinks for itself once you leave it.',
  );
  String get account => _pick(uz: 'HISOB', ru: 'АККАУНТ', en: 'ACCOUNT');
  String get editProfile => _pick(
    uz: 'Profilni tahrirlash',
    ru: 'Редактировать профиль',
    en: 'Edit Profile',
  );
  String get changePassword => _pick(
    uz: 'Parolni o‘zgartirish',
    ru: 'Сменить пароль',
    en: 'Change Password',
  );
  String get linkedAccounts => _pick(
    uz: 'Ulangan hisoblar',
    ru: 'Связанные аккаунты',
    en: 'Linked Accounts',
  );
  String get logOut => _pick(uz: 'Chiqish', ru: 'Выйти', en: 'Log Out');
  String get appVersion => _pick(
    uz: 'ILOVA VERSIYASI 2.3.1',
    ru: 'ВЕРСИЯ ПРИЛОЖЕНИЯ 2.3.1',
    en: 'APP VERSION 2.3.1',
  );
}
