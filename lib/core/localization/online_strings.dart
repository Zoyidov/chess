import 'app_strings.dart';

/// Texts for accounts, online play, friends, notifications and updates.
class OnlineStrings {
  const OnlineStrings(this.locale);

  final AppLocale locale;

  String _p({required String uz, required String ru, required String en}) =>
      switch (locale) {
        AppLocale.uz => uz,
        AppLocale.ru => ru,
        AppLocale.en => en,
      };

  // ------------------------------------------------------------ accounts
  String get continueWithPhone => _p(
    uz: 'Telefon raqam orqali kirish',
    ru: 'Войти по номеру телефона',
    en: 'Continue with phone',
  );
  String get playOffline => _p(
    uz: 'Akkauntsiz o‘ynash',
    ru: 'Играть без аккаунта',
    en: 'Play without an account',
  );
  String get phoneTitle => _p(uz: 'TELEFON', ru: 'ТЕЛЕФОН', en: 'PHONE');
  String get comingSoon => _p(uz: 'TEZ ORADA', ru: 'СКОРО', en: 'COMING SOON');
  String get loginTab => _p(uz: 'KIRISH', ru: 'ВХОД', en: 'LOG IN');
  String get signUpTab =>
      _p(uz: 'RO‘YXATDAN O‘TISH', ru: 'РЕГИСТРАЦИЯ', en: 'SIGN UP');
  String get phoneLoginSubtitle => _p(
    uz: 'Raqamingiz va parolingiz bilan kiring.',
    ru: 'Войдите по номеру и паролю.',
    en: 'Log in with your number and password.',
  );
  String get phoneSignUpSubtitle => _p(
    uz: 'Yangi akkaunt oching. Reyting va progress unda saqlanadi.',
    ru: 'Создайте аккаунт. Рейтинг и прогресс сохранятся в нём.',
    en: 'Create an account. Your rating and progress are kept in it.',
  );
  String get phoneSignInButton => _p(uz: 'KIRISH', ru: 'ВОЙТИ', en: 'LOG IN');
  String get phoneSignUpButton =>
      _p(uz: 'AKKAUNT OCHISH', ru: 'СОЗДАТЬ АККАУНТ', en: 'CREATE ACCOUNT');
  String get passwordLabel => _p(uz: 'PAROL', ru: 'ПАРОЛЬ', en: 'PASSWORD');
  String get passwordHint => _p(
    uz: 'Kamida 6 ta belgi',
    ru: 'Не меньше 6 символов',
    en: 'At least 6 characters',
  );
  String get nameHint => _p(uz: 'Ismingiz', ru: 'Ваше имя', en: 'Your name');
  String get noAccountYet => _p(
    uz: 'Akkauntingiz yo‘qmi? Ro‘yxatdan o‘ting',
    ru: 'Нет аккаунта? Зарегистрируйтесь',
    en: 'No account yet? Sign up',
  );
  String get haveAccount => _p(
    uz: 'Akkauntingiz bormi? Kiring',
    ru: 'Уже есть аккаунт? Войдите',
    en: 'Have an account? Log in',
  );
  String get oneDeviceNote => _p(
    uz: 'Bitta akkauntga bir vaqtda bitta qurilmadan kirish mumkin. Boshqa qurilmadan kirsangiz, bu yerdan avtomatik chiqasiz.',
    ru: 'В аккаунт можно войти только с одного устройства. Если войти с другого, здесь произойдёт автоматический выход.',
    en: 'An account can be signed in on one device at a time. Signing in on another device signs you out here.',
  );
  String get signedOutElsewhereTitle => _p(
    uz: 'Boshqa qurilmadan kirildi',
    ru: 'Вход с другого устройства',
    en: 'Signed in on another device',
  );
  String get signedOutElsewhereBody => _p(
    uz: 'Akkauntingizga boshqa qurilmadan kirildi, shuning uchun bu qurilmadan chiqdingiz. Bu siz bo‘lmasangiz, qaytadan kirib parolni yangilang.',
    ru: 'В ваш аккаунт вошли с другого устройства, поэтому здесь выполнен выход. Если это были не вы, войдите снова и смените пароль.',
    en: 'Your account was signed in on another device, so this one was signed out. If that wasn’t you, sign in again and change your password.',
  );
  String get phoneLabel =>
      _p(uz: 'TELEFON RAQAM', ru: 'НОМЕР ТЕЛЕФОНА', en: 'PHONE NUMBER');
  String get phoneHint => '+998 90 123 45 67';
  String get signOut => _p(uz: 'Chiqish', ru: 'Выйти', en: 'Sign out');
  String get signIn => _p(uz: 'Kirish', ru: 'Войти', en: 'Sign in');
  String get deleteAccount => _p(
    uz: 'Akkauntni o‘chirish',
    ru: 'Удалить аккаунт',
    en: 'Delete account',
  );
  String get deleteAccountConfirm => _p(
    uz: 'Akkaunt, reyting va do‘stlar butunlay o‘chiriladi. Buni qaytarib bo‘lmaydi.',
    ru: 'Аккаунт, рейтинг и друзья будут удалены навсегда. Это нельзя отменить.',
    en: 'Your account, rating and friends will be deleted for good. This cannot be undone.',
  );
  String get delete => _p(uz: 'O‘chirish', ru: 'Удалить', en: 'Delete');
  String get account => _p(uz: 'AKKAUNT', ru: 'АККАУНТ', en: 'ACCOUNT');
  String get guest => _p(uz: 'Mehmon', ru: 'Гость', en: 'Guest');
  String get editName =>
      _p(uz: 'Ismni o‘zgartirish', ru: 'Изменить имя', en: 'Edit name');
  String get save => _p(uz: 'Saqlash', ru: 'Сохранить', en: 'Save');
  String get nameRequired => _p(
    uz: 'Ismingizni kiriting.',
    ru: 'Введите имя.',
    en: 'Enter your name.',
  );
  String get editNameHint => _p(
    uz: 'Boshqa o‘yinchilar sizni shu ism bilan ko‘radi.',
    ru: 'Под этим именем вас увидят другие игроки.',
    en: 'Other players see you by this name.',
  );
  String get nameLabel => _p(uz: 'ISM', ru: 'ИМЯ', en: 'NAME');
  String get namePlaceholder => _p(
    uz: 'Masalan, Nurmuxammad',
    ru: 'Например, Алишер',
    en: 'For example, Alex',
  );
  String nameTooShort(int min) => _p(
    uz: 'Kamida $min ta belgi yozing.',
    ru: 'Минимум $min символа.',
    en: 'Use at least $min characters.',
  );
  String nameTooLong(int max) => _p(
    uz: 'Ko‘pi bilan $max ta belgi.',
    ru: 'Не больше $max символов.',
    en: 'Use at most $max characters.',
  );
  String get nameBadChars => _p(
    uz: 'Faqat harf, raqam, probel, nuqta, _ va - ishlatsa bo‘ladi.',
    ru: 'Можно буквы, цифры, пробел, точку, _ и -.',
    en: 'Use letters, numbers, spaces, dots, _ and - only.',
  );
  String get nameUnchanged => _p(
    uz: 'Bu hozirgi ismingiz.',
    ru: 'Это ваше текущее имя.',
    en: 'That is already your name.',
  );
  String get nameSaved =>
      _p(uz: 'Ism saqlandi.', ru: 'Имя сохранено.', en: 'Name saved.');
  // ------------------------------------------------------- game codes
  String get playFriendTitle =>
      _p(uz: 'DO‘ST BILAN', ru: 'С ДРУГОМ', en: 'WITH A FRIEND');
  String get callFriendDesc => _p(
    uz: 'Do‘stingizga bildirishnoma boradi. U qabul qilsa, o‘yin boshlanadi. Kod kerak emas.',
    ru: 'Другу придёт уведомление. Когда он примет вызов, игра начнётся. Код не нужен.',
    en: 'Your friend gets a notification. The game starts when they accept. No code needed.',
  );
  String get noFriendsYet => _p(
    uz: 'Hali do‘stlaringiz yo‘q. Do‘st qo‘shsangiz, shu yerdan bir bosishda chaqirasiz.',
    ru: 'Друзей пока нет. Добавьте друга, и здесь его можно будет вызвать одним нажатием.',
    en: 'No friends yet. Add one and you can challenge them here with one tap.',
  );
  String get createGame =>
      _p(uz: 'O‘YIN YARATISH', ru: 'СОЗДАТЬ ИГРУ', en: 'CREATE A GAME');
  String get createGameDesc => _p(
    uz: 'Kod oling va uni do‘stingizga yuboring.',
    ru: 'Получите код и отправьте его другу.',
    en: 'Get a code and send it to your friend.',
  );
  String get getCode =>
      _p(uz: 'Kod olish', ru: 'Получить код', en: 'Get a code');
  String get joinGame =>
      _p(uz: 'KOD BILAN KIRISH', ru: 'ВОЙТИ ПО КОДУ', en: 'JOIN WITH A CODE');
  String get joinGameDesc => _p(
    uz: '4 belgili o‘yin kodi o‘yinni ochadi. 6 belgili do‘st kodi do‘stlik so‘rovini yuboradi.',
    ru: 'Код игры из 4 символов открывает партию. Код друга из 6 символов отправляет заявку.',
    en: 'A 4-letter game code opens the game. A 6-letter friend code sends a friend request.',
  );
  String get join => _p(uz: 'Kirish', ru: 'Войти', en: 'Join');
  String get gameCode => _p(uz: 'O‘YIN KODI', ru: 'КОД ИГРЫ', en: 'GAME CODE');
  String get waitingForFriend => _p(
    uz: 'Do‘stingiz kodni kiritishini kutyapmiz…',
    ru: 'Ждём, пока друг введёт код…',
    en: 'Waiting for your friend to enter the code…',
  );
  String get copyCode => _p(uz: 'Nusxalash', ru: 'Копировать', en: 'Copy');
  String get shareCode => _p(uz: 'Yuborish', ru: 'Отправить', en: 'Send');
  String shareCodeText(String code) => _p(
    uz: 'Keling, shaxmat o‘ynaymiz! Ilovada «Do‘st bilan» bo‘limiga kirib, $code kodini yozing.',
    ru: 'Давай сыграем в шахматы! Открой «С другом» в приложении и введи код $code.',
    en: 'Let’s play chess! Open “With a friend” in the app and enter the code $code.',
  );
  String get cancelGame => _p(uz: 'Bekor qilish', ru: 'Отменить', en: 'Cancel');
  String get noGameWithCode => _p(
    uz: 'Bu kod bilan o‘yin topilmadi. Do‘st kodi bo‘lsa, 6 belgini to‘liq yozing.',
    ru: 'Игра с таким кодом не найдена. Если это код друга, введите все 6 символов.',
    en: 'No game has that code. For a friend code, type all 6 characters.',
  );
  String get otherWays =>
      _p(uz: 'BOSHQA USULLAR', ru: 'ДРУГИЕ СПОСОБЫ', en: 'OTHER WAYS');
  String get myFriendsList => _p(
    uz: 'Do‘stlar ro‘yxatidan chaqirish',
    ru: 'Позвать из списка друзей',
    en: 'Challenge someone on your friends list',
  );
  String get onePhone => _p(
    uz: 'Bitta telefonda o‘ynash',
    ru: 'Играть на одном телефоне',
    en: 'Play on one phone',
  );
  String get playFriendHome =>
      _p(uz: 'DO‘ST BILAN O‘YNASH', ru: 'ИГРАТЬ С ДРУГОМ', en: 'PLAY A FRIEND');
  String get playFriendHomeDesc => _p(
    uz: '4 belgili kodni yuboring, do‘stingiz darhol qo‘shiladi.',
    ru: 'Отправьте 4-значный код, и друг сразу присоединится.',
    en: 'Send a 4-letter code and your friend joins right away.',
  );
  String get playAi => _p(uz: 'AI bilan', ru: 'С ИИ', en: 'Vs AI');
  String get playOnline => _p(uz: 'Onlayn', ru: 'Онлайн', en: 'Online');
  String get myAccount =>
      _p(uz: 'MENING AKKAUNTIM', ru: 'МОЙ АККАУНТ', en: 'MY ACCOUNT');
  String get acceptTermsFirst => _p(
    uz: 'Avval shartlarga rozilik bering.',
    ru: 'Сначала примите условия.',
    en: 'Accept the terms first.',
  );
  String get resetSent => _p(
    uz: 'Parolni tiklash havolasi emailingizga yuborildi.',
    ru: 'Ссылка для сброса пароля отправлена на почту.',
    en: 'A reset link was sent to your email.',
  );
  String get signInNeeded => _p(
    uz: 'Onlayn o‘ynash uchun akkauntga kiring.',
    ru: 'Войдите, чтобы играть онлайн.',
    en: 'Sign in to play online.',
  );
  String get offlineMode => _p(
    uz: 'Onlayn xizmat hozir ishlamayapti. AI bilan yoki bitta telefonda o‘ynashingiz mumkin.',
    ru: 'Онлайн-сервис сейчас недоступен. Можно играть с ИИ или на одном телефоне.',
    en: 'Online play is not available right now. You can play the AI or on one phone.',
  );

  String error(String code) => switch (code) {
    'invalid-email' => _p(
      uz: 'Email noto‘g‘ri.',
      ru: 'Неверный email.',
      en: 'That email is not valid.',
    ),
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' ||
    'INVALID_LOGIN_CREDENTIALS' => _p(
      uz: 'Email yoki parol noto‘g‘ri.',
      ru: 'Неверный email или пароль.',
      en: 'Wrong email or password.',
    ),
    'email-already-in-use' => _p(
      uz: 'Bu email bilan akkaunt bor. Kirish tugmasini bosing.',
      ru: 'Аккаунт с этим email уже есть. Войдите.',
      en: 'An account with this email exists. Sign in instead.',
    ),
    'weak-password' => _p(
      uz: 'Parol kamida 6 belgidan iborat bo‘lsin.',
      ru: 'Пароль должен быть не короче 6 символов.',
      en: 'Use at least 6 characters for the password.',
    ),
    'too-many-requests' => _p(
      uz: 'Urinishlar ko‘p bo‘ldi. Birozdan keyin qayta urining.',
      ru: 'Слишком много попыток. Попробуйте позже.',
      en: 'Too many tries. Try again in a little while.',
    ),
    'invalid-phone-number' => _p(
      uz: 'Raqamni +998 bilan to‘liq yozing.',
      ru: 'Введите номер полностью, с +998.',
      en: 'Enter the full number with the country code.',
    ),
    'wrong-phone-or-password' => _p(
      uz: 'Raqam yoki parol noto‘g‘ri.',
      ru: 'Неверный номер или пароль.',
      en: 'Wrong number or password.',
    ),
    'phone-taken' => _p(
      uz: 'Bu raqam bilan akkaunt bor. Kirish bo‘limidan kiring.',
      ru: 'Аккаунт с этим номером уже есть. Войдите.',
      en: 'An account with this number exists. Log in instead.',
    ),
    'operation-not-allowed' || 'admin-restricted-operation' => _p(
      uz: 'Bu kirish usuli hali yoqilmagan.',
      ru: 'Этот способ входа ещё не включён.',
      en: 'This sign-in method is not turned on yet.',
    ),
    'requires-recent-login' => _p(
      uz: 'Xavfsizlik uchun qaytadan kiring, keyin yana urining.',
      ru: 'Войдите снова и повторите.',
      en: 'Sign in again, then try once more.',
    ),
    'web-context-cancelled' ||
    'popup-closed-by-user' ||
    'canceled' ||
    'cancelled' => _p(
      uz: 'Kirish bekor qilindi.',
      ru: 'Вход отменён.',
      en: 'Sign-in was cancelled.',
    ),
    'room-closed' => _p(
      uz: 'Bu o‘yin boshlanib bo‘lgan yoki yopilgan.',
      ru: 'Эта игра уже началась или закрыта.',
      en: 'That game has already started or was closed.',
    ),
    'bad-name' => _p(
      uz: 'Ism 1 dan 24 tagacha belgidan iborat bo‘lsin, “/” belgisisiz.',
      ru: 'Имя должно быть от 1 до 24 символов, без «/».',
      en: 'The name must be 1 to 24 characters, without “/”.',
    ),
    'name-taken' => _p(
      uz: 'Bu ism band. Boshqa ism tanlang.',
      ru: 'Это имя занято. Выберите другое.',
      en: 'That name is taken. Choose another one.',
    ),
    'network' || 'network-request-failed' => _p(
      uz: 'Internet aloqasini tekshiring.',
      ru: 'Проверьте подключение к интернету.',
      en: 'Check your internet connection.',
    ),
    'unavailable' => offlineMode,
    'not-found' => _p(uz: 'Topilmadi.', ru: 'Не найдено.', en: 'Not found.'),
    'self' => _p(
      uz: 'Bu sizning kodingiz.',
      ru: 'Это ваш код.',
      en: 'That is your own code.',
    ),
    'stale' || 'permission-denied' => _p(
      uz: 'O‘yin holati o‘zgardi. Qayta urining.',
      ru: 'Состояние партии изменилось. Попробуйте ещё раз.',
      en: 'The game changed. Try again.',
    ),
    _ => _p(
      uz: 'Nimadir xato ketdi. Qayta urining.',
      ru: 'Что-то пошло не так. Попробуйте ещё раз.',
      en: 'Something went wrong. Try again.',
    ),
  };

  // --------------------------------------------------------- online play
  String get onlinePlay =>
      _p(uz: 'ONLAYN O‘YIN', ru: 'ОНЛАЙН-ИГРА', en: 'PLAY ONLINE');
  String get timeControl =>
      _p(uz: 'VAQT NAZORATI', ru: 'КОНТРОЛЬ ВРЕМЕНИ', en: 'TIME CONTROL');
  String get findOpponent =>
      _p(uz: 'RAQIB TOPISH', ru: 'НАЙТИ СОПЕРНИКА', en: 'FIND OPPONENT');
  String get challengeFriend => _p(
    uz: 'DO‘STNI CHAQIRISH',
    ru: 'ВЫЗВАТЬ ДРУГА',
    en: 'CHALLENGE A FRIEND',
  );
  String get yourGames =>
      _p(uz: 'O‘YINLARINGIZ', ru: 'ВАШИ ПАРТИИ', en: 'YOUR GAMES');
  String get challenges =>
      _p(uz: 'CHAQIRUVLAR', ru: 'ВЫЗОВЫ', en: 'CHALLENGES');
  String get noGames => _p(
    uz: 'Hozircha faol o‘yin yo‘q.',
    ru: 'Активных партий пока нет.',
    en: 'No active games yet.',
  );
  String get resume => _p(uz: 'Davom etish', ru: 'Продолжить', en: 'Resume');
  String get accept => _p(uz: 'Qabul qilish', ru: 'Принять', en: 'Accept');
  String get decline => _p(uz: 'Rad etish', ru: 'Отклонить', en: 'Decline');
  String get cancel => _p(uz: 'Bekor qilish', ru: 'Отмена', en: 'Cancel');
  String challengeFrom(String name) => _p(
    uz: '$name sizni o‘yinga chaqirdi',
    ru: '$name вызывает вас на партию',
    en: '$name challenged you',
  );
  String waitingFor(String name) => _p(
    uz: '$name javobini kutyapmiz',
    ru: 'Ждём ответа от $name',
    en: 'Waiting for $name',
  );

  String get rated => _p(uz: 'Reytingli', ru: 'На рейтинг', en: 'Rated');
  String get casual => _p(uz: 'Oddiy', ru: 'Товарищеская', en: 'Casual');
  String get searchingFor =>
      _p(uz: 'Qidirilmoqda', ru: 'Идёт поиск', en: 'Searching');
  String get matchFound =>
      _p(uz: 'Raqib topildi!', ru: 'Соперник найден!', en: 'Opponent found!');
  String get opponentMove =>
      _p(uz: 'Raqib yurishi', ru: 'Ход соперника', en: 'Opponent to move');
  String get sendingMove =>
      _p(uz: 'Yurish yuborilmoqda…', ru: 'Отправка хода…', en: 'Sending move…');
  String get waitingAccept => _p(
    uz: 'Do‘stingiz chaqiruvni qabul qilishini kutyapmiz.',
    ru: 'Ждём, пока друг примет вызов.',
    en: 'Waiting for your friend to accept.',
  );
  String get drawOffered => _p(
    uz: 'Raqib durang taklif qildi',
    ru: 'Соперник предлагает ничью',
    en: 'Your opponent offers a draw',
  );
  String get drawOfferSent => _p(
    uz: 'Durang taklifi yuborildi',
    ru: 'Предложение ничьей отправлено',
    en: 'Draw offer sent',
  );
  String get abortGame =>
      _p(uz: 'O‘yinni bekor qilish', ru: 'Отменить партию', en: 'Abort game');
  String get gameAborted => _p(
    uz: 'O‘yin bekor qilindi',
    ru: 'Партия отменена',
    en: 'The game was aborted',
  );
  String get challengeDeclined => _p(
    uz: 'Chaqiruv rad etildi',
    ru: 'Вызов отклонён',
    en: 'The challenge was declined',
  );
  String get gameMissing =>
      _p(uz: 'O‘yin topilmadi', ru: 'Партия не найдена', en: 'Game not found');
  String get badMoveFromServer => _p(
    uz: 'Serverdan noto‘g‘ri yurish keldi. O‘yinni qayta oching.',
    ru: 'С сервера пришёл неверный ход. Откройте партию заново.',
    en: 'The server sent an invalid move. Reopen the game.',
  );
  String ratingChange(int d) => _p(
    uz: 'Reyting: ${d >= 0 ? '+' : ''}$d',
    ru: 'Рейтинг: ${d >= 0 ? '+' : ''}$d',
    en: 'Rating: ${d >= 0 ? '+' : ''}$d',
  );
  String get ratingLabel => _p(uz: 'REYTING', ru: 'РЕЙТИНГ', en: 'RATING');
  String vsPlayer(String name, int rating) => _p(
    uz: '$name ($rating) bilan',
    ru: 'против $name ($rating)',
    en: 'vs $name ($rating)',
  );
  String get onlineGameCaption =>
      _p(uz: 'Onlayn o‘yin', ru: 'Онлайн-партия', en: 'Online game');
  String get leaveGameTitle => _p(
    uz: 'O‘yindan chiqasizmi?',
    ru: 'Выйти из партии?',
    en: 'Leave the game?',
  );
  String get leaveGameBody => _p(
    uz: 'O‘yin davom etadi va soatingiz yuradi. Istalgan vaqtda qaytishingiz mumkin.',
    ru: 'Партия продолжится, и ваши часы будут идти. Вернуться можно в любой момент.',
    en: 'The game goes on and your clock keeps running. You can come back any time.',
  );
  String get leave => _p(uz: 'Chiqish', ru: 'Выйти', en: 'Leave');
  String get stay => _p(uz: 'Qolish', ru: 'Остаться', en: 'Stay');
  String get history =>
      _p(uz: 'ONLAYN O‘YINLAR', ru: 'ОНЛАЙН-ПАРТИИ', en: 'ONLINE GAMES');
  String get noHistory => _p(
    uz: 'Hali onlayn o‘yin tugatilmagan.',
    ru: 'Онлайн-партий пока нет.',
    en: 'No finished online games yet.',
  );
  String get win => _p(uz: 'G‘alaba', ru: 'Победа', en: 'Win');
  String get loss => _p(uz: 'Mag‘lubiyat', ru: 'Поражение', en: 'Loss');
  String get draw => _p(uz: 'Durang', ru: 'Ничья', en: 'Draw');

  // ------------------------------------------------------------- friends
  String get friends => _p(uz: 'DO‘STLAR', ru: 'ДРУЗЬЯ', en: 'FRIENDS');
  String get yourCode =>
      _p(uz: 'SIZNING KODINGIZ', ru: 'ВАШ КОД', en: 'YOUR CODE');
  String get codeCopied =>
      _p(uz: 'Kod nusxalandi', ru: 'Код скопирован', en: 'Code copied');
  String get shareCodeHint => _p(
    uz: 'Do‘stingiz shu kodni yoki ismingizni yozib, sizni kuzatishi mumkin.',
    ru: 'Друг может подписаться на вас по этому коду или по вашему имени.',
    en: 'A friend can follow you with this code or your name.',
  );
  String get addFriend =>
      _p(uz: 'DO‘ST QO‘SHISH', ru: 'ДОБАВИТЬ ДРУГА', en: 'ADD FRIEND');
  String get friendCodeLabel =>
      _p(uz: 'ISM YOKI KOD', ru: 'ИМЯ ИЛИ КОД', en: 'NAME OR CODE');
  String get findPlayerHint =>
      _p(uz: 'Ism yoki ABC123', ru: 'Имя или ABC123', en: 'Name or ABC123');
  String get search => _p(uz: 'QIDIRISH', ru: 'НАЙТИ', en: 'SEARCH');
  String get follow => _p(uz: 'KUZATISH', ru: 'ПОДПИСАТЬСЯ', en: 'FOLLOW');
  String get following =>
      _p(uz: 'KUZATILMOQDA', ru: 'ВЫ ПОДПИСАНЫ', en: 'FOLLOWING');
  String nowFollowing(String name) => _p(
    uz: '$name kuzatilmoqda. Endi uni o‘yinga chaqira olasiz.',
    ru: 'Вы подписались на $name. Теперь можно вызвать на партию.',
    en: 'You follow $name now. You can challenge them to a game.',
  );
  String get noPlayerFound => _p(
    uz: 'Bunday ism yoki kodli o‘yinchi topilmadi.',
    ru: 'Игрок с таким именем или кодом не найден.',
    en: 'No player has this name or code.',
  );
  String get send => _p(uz: 'YUBORISH', ru: 'ОТПРАВИТЬ', en: 'SEND');
  String get noPlayerWithCode => _p(
    uz: 'Bu kod bilan o‘yinchi topilmadi.',
    ru: 'Игрок с таким кодом не найден.',
    en: 'No player has this code.',
  );
  String friendRequestFrom(String name) => _p(
    uz: '$name do‘stlashmoqchi',
    ru: '$name хочет добавить вас в друзья',
    en: '$name wants to be friends',
  );
  String get requests => _p(uz: 'SO‘ROVLAR', ru: 'ЗАЯВКИ', en: 'REQUESTS');
  String get noFriends => _p(
    uz: 'Hali hech kimni kuzatmayapsiz. Do‘stingizning ismi yoki kodini yozing.',
    ru: 'Вы ещё ни на кого не подписаны. Введите имя или код друга.',
    en: 'You don’t follow anyone yet. Type a friend’s name or code.',
  );
  String get online => _p(uz: 'onlayn', ru: 'в сети', en: 'online');
  String get offline => _p(uz: 'oflayn', ru: 'не в сети', en: 'offline');
  String get removeFriend =>
      _p(uz: 'Kuzatishni bekor qilish', ru: 'Отписаться', en: 'Unfollow');
  String get challenge => _p(uz: 'Chaqirish', ru: 'Вызвать', en: 'Challenge');
  String get challengeSent =>
      _p(uz: 'Chaqiruv yuborildi', ru: 'Вызов отправлен', en: 'Challenge sent');

  // --------------------------------------------------------- leaderboard
  String get leaderboardEmpty => _p(
    uz: 'Reyting jadvali hozircha bo‘sh.',
    ru: 'Таблица рейтинга пока пуста.',
    en: 'The leaderboard is empty for now.',
  );
  String get you => _p(uz: 'Siz', ru: 'Вы', en: 'You');
  String get games => _p(uz: 'o‘yin', ru: 'партий', en: 'games');

  // --------------------------------------------------------- notifications
  String get notifications =>
      _p(uz: 'Bildirishnomalar', ru: 'Уведомления', en: 'Notifications');
  String get noNotifications => _p(
    uz: 'Hozircha bildirishnoma yo‘q. Chaqiruvlar, kuzatuvchilar va o‘yin natijalari shu yerda chiqadi.',
    ru: 'Пока уведомлений нет. Здесь появятся вызовы, подписчики и итоги партий.',
    en: 'No notifications yet. Challenges, followers and game results show up here.',
  );
  String get clearNotifications =>
      _p(uz: 'Tozalash', ru: 'Очистить', en: 'Clear');
  String get clearNotificationsTitle => _p(
    uz: 'Bildirishnomalarni tozalaysizmi?',
    ru: 'Очистить уведомления?',
    en: 'Clear notifications?',
  );
  String get clearNotificationsBody => _p(
    uz: 'Ro‘yxatdagi barcha bildirishnomalar o‘chadi.',
    ru: 'Все уведомления из списка будут удалены.',
    en: 'Every notification in the list will be removed.',
  );
  String get open => _p(uz: 'Ochish', ru: 'Открыть', en: 'Open');

  // ------------------------------------------------------- followers
  String get followingTab =>
      _p(uz: 'Kuzatayotganlarim', ru: 'Подписки', en: 'Following');
  String get followers =>
      _p(uz: 'Kuzatuvchilarim', ru: 'Подписчики', en: 'Followers');
  String get noFollowers => _p(
    uz: 'Hali sizni hech kim kuzatmayapti. Kodingizni yoki havolangizni do‘stlarga yuboring.',
    ru: 'На вас пока никто не подписан. Отправьте друзьям свой код или ссылку.',
    en: 'Nobody follows you yet. Send your code or link to friends.',
  );
  String get followBack =>
      _p(uz: 'Kuzatish', ru: 'Подписаться', en: 'Follow back');
  String get followsYou =>
      _p(uz: 'Sizni kuzatadi', ru: 'Подписан(а) на вас', en: 'Follows you');

  // --------------------------------------------------- choosing a friend
  String get chooseFriend =>
      _p(uz: 'Do‘stni tanlash', ru: 'Выбрать друга', en: 'Choose a friend');
  String friendsCount(int n) => _p(
    uz: '$n ta do‘st',
    ru: 'Друзей: $n',
    en: n == 1 ? '1 friend' : '$n friends',
  );
  String get searchFriends => _p(
    uz: 'Ism bo‘yicha qidirish',
    ru: 'Поиск по имени',
    en: 'Search by name',
  );
  String get noFriendMatches => _p(
    uz: 'Bunday ismli do‘st yo‘q',
    ru: 'Друзей с таким именем нет',
    en: 'No friend with that name',
  );

  // -------------------------------------------------------------- links
  String shareGameLink(String code, String link) => _p(
    uz: 'Keling, shaxmat o‘ynaymiz! O‘yinga qo‘shilish: $link (kod: $code)',
    ru: 'Давай сыграем в шахматы! Присоединяйся: $link (код: $code)',
    en: 'Let’s play chess! Join my game: $link (code: $code)',
  );
  String shareProfileLink(String name, String link) => _p(
    uz: 'JS Chess’da meni kuzating ($name): $link',
    ru: 'Подпишитесь на меня в JS Chess ($name): $link',
    en: 'Follow me on JS Chess ($name): $link',
  );
  String get shareMyLink =>
      _p(uz: 'Havolani yuborish', ru: 'Отправить ссылку', en: 'Share link');
  String get linkCopied =>
      _p(uz: 'Havola nusxalandi', ru: 'Ссылка скопирована', en: 'Link copied');
  String get openingLink => _p(
    uz: 'Havola ochilmoqda…',
    ru: 'Открываем ссылку…',
    en: 'Opening the link…',
  );

  // ------------------------------------------------------- confirmations
  String get logOutTitle => _p(
    uz: 'Akkauntdan chiqasizmi?',
    ru: 'Выйти из аккаунта?',
    en: 'Log out?',
  );
  String get logOutBody => _p(
    uz: 'Reyting, do‘stlar va progress akkauntda saqlanib qoladi. Qayta kirish uchun raqam va parol kerak bo‘ladi.',
    ru: 'Рейтинг, друзья и прогресс останутся в аккаунте. Чтобы войти снова, понадобятся номер и пароль.',
    en: 'Your rating, friends and progress stay in the account. You’ll need your number and password to log back in.',
  );
  String get signingIn =>
      _p(uz: 'Kirilmoqda…', ru: 'Входим…', en: 'Signing in…');
  String get creatingAccount => _p(
    uz: 'Akkaunt ochilmoqda…',
    ru: 'Создаём аккаунт…',
    en: 'Creating your account…',
  );

  // -------------------------------------------------------------- updates
  String get updateTitle => _p(
    uz: 'Yangi versiya chiqdi',
    ru: 'Вышла новая версия',
    en: 'A new version is out',
  );
  String get updateRequiredTitle =>
      _p(uz: 'Yangilash kerak', ru: 'Нужно обновление', en: 'Update required');
  String updateBody(String version) => _p(
    uz: '$version versiyasi tayyor.',
    ru: 'Доступна версия $version.',
    en: 'Version $version is ready.',
  );
  String get updateRequiredBody => _p(
    uz: 'Bu versiya endi ishlamaydi. Davom etish uchun ilovani yangilang.',
    ru: 'Эта версия больше не поддерживается. Обновите приложение, чтобы продолжить.',
    en: 'This version is no longer supported. Update the app to keep playing.',
  );
  String get updateNow => _p(uz: 'Yangilash', ru: 'Обновить', en: 'Update');
  String get later => _p(uz: 'Keyinroq', ru: 'Позже', en: 'Later');
}

extension OnlineStringsX on AppStrings {
  OnlineStrings get online => OnlineStrings(locale);
}
