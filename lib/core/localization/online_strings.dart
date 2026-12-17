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
  String get phoneSubtitleNoCode => _p(
    uz: 'Raqamingizni yozing va kiring. Hozircha SMS kod kerak emas.',
    ru: 'Введите номер и войдите. Код из SMS пока не нужен.',
    en: 'Type your number and sign in. No SMS code is needed for now.',
  );
  String get phoneDeviceNote => _p(
    uz: 'Bu akkaunt faqat shu qurilmada saqlanadi. Akkauntdan chiqsangiz yoki ilovani o‘chirsangiz, unga qaytib kira olmaysiz.',
    ru: 'Этот аккаунт хранится только на этом устройстве. Если выйти из него или удалить приложение, вернуться в него не получится.',
    en: 'This account lives on this device only. If you sign out or remove the app, you can’t get back into it.',
  );
  String get phoneSignInButton => _p(uz: 'KIRISH', ru: 'ВОЙТИ', en: 'SIGN IN');
  String get signOutPhoneTitle => _p(
    uz: 'Akkauntdan chiqasizmi?',
    ru: 'Выйти из аккаунта?',
    en: 'Sign out?',
  );
  String get signOutPhoneBody => _p(
    uz: 'Telefon raqamli akkaunt faqat shu qurilmada saqlanadi. Chiqsangiz, u reyting, do‘stlar va progress bilan birga o‘chadi, raqam esa bo‘shaydi.',
    ru: 'Аккаунт по номеру хранится только на этом устройстве. После выхода он удалится вместе с рейтингом, друзьями и прогрессом, а номер освободится.',
    en: 'A phone account lives on this device only. Signing out deletes it with its rating, friends and progress, and frees the number.',
  );
  String get signOutAndDelete => _p(
    uz: 'Chiqish va o‘chirish',
    ru: 'Выйти и удалить',
    en: 'Sign out and delete',
  );
  String get phoneSubtitle => _p(
    uz: 'Raqamingizga SMS kod yuboramiz.',
    ru: 'Мы отправим SMS с кодом на ваш номер.',
    en: 'We will text a code to your number.',
  );
  String get phoneLabel =>
      _p(uz: 'TELEFON RAQAM', ru: 'НОМЕР ТЕЛЕФОНА', en: 'PHONE NUMBER');
  String get phoneHint => '+998 90 123 45 67';
  String get sendCode =>
      _p(uz: 'KOD YUBORISH', ru: 'ОТПРАВИТЬ КОД', en: 'SEND CODE');
  String get codeLabel => _p(uz: 'SMS KOD', ru: 'КОД ИЗ SMS', en: 'SMS CODE');
  String get codeHint => '123456';
  String get confirmCode =>
      _p(uz: 'TASDIQLASH', ru: 'ПОДТВЕРДИТЬ', en: 'CONFIRM');
  String codeSentTo(String phone) => _p(
    uz: 'Kod $phone raqamiga yuborildi.',
    ru: 'Код отправлен на $phone.',
    en: 'Code sent to $phone.',
  );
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
    'invalid-verification-code' => _p(
      uz: 'Kod noto‘g‘ri.',
      ru: 'Неверный код.',
      en: 'That code is wrong.',
    ),
    'session-expired' || 'code-expired' => _p(
      uz: 'Kod eskirdi. Yangisini so‘rang.',
      ru: 'Код устарел. Запросите новый.',
      en: 'The code expired. Ask for a new one.',
    ),
    'phone-taken' => _p(
      uz: 'Bu raqam boshqa qurilmadagi akkauntga biriktirilgan.',
      ru: 'Этот номер уже привязан к аккаунту на другом устройстве.',
      en: 'This number belongs to an account on another device.',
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
      uz: 'Ism 1 dan 24 tagacha belgidan iborat bo‘lsin.',
      ru: 'Имя должно быть от 1 до 24 символов.',
      en: 'The name must be 1 to 24 characters.',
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

  /// Says that help exists for both players, not where it is.
  String get helpForBoth => _p(
    uz: 'Reytingli o‘yinlarda ikkala o‘yinchi uchun yashirin yordam bor.',
    ru: 'В рейтинговых партиях есть скрытая подсказка для обоих игроков.',
    en: 'Rated games have a hidden hint for both players.',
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
    uz: 'Do‘stingiz shu kodni kiritsa, sizga do‘stlik so‘rovi keladi.',
    ru: 'Друг вводит этот код, и вам приходит заявка в друзья.',
    en: 'A friend types this code to send you a friend request.',
  );
  String get addFriend =>
      _p(uz: 'DO‘ST QO‘SHISH', ru: 'ДОБАВИТЬ ДРУГА', en: 'ADD FRIEND');
  String get friendCodeLabel =>
      _p(uz: 'DO‘ST KODI', ru: 'КОД ДРУГА', en: 'FRIEND CODE');
  String get send => _p(uz: 'YUBORISH', ru: 'ОТПРАВИТЬ', en: 'SEND');
  String get requestSent => _p(
    uz: 'Do‘stlik so‘rovi yuborildi',
    ru: 'Заявка отправлена',
    en: 'Friend request sent',
  );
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
    uz: 'Hali do‘stlar yo‘q. Kodingizni ulashing yoki do‘st kodini kiriting.',
    ru: 'Друзей пока нет. Поделитесь кодом или введите код друга.',
    en: 'No friends yet. Share your code or enter a friend’s code.',
  );
  String get online => _p(uz: 'onlayn', ru: 'в сети', en: 'online');
  String get offline => _p(uz: 'oflayn', ru: 'не в сети', en: 'offline');
  String get removeFriend => _p(
    uz: 'Do‘stlikdan chiqarish',
    ru: 'Удалить из друзей',
    en: 'Remove friend',
  );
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
