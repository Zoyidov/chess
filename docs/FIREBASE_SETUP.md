# Firebase sozlash: sizdan kerak bo'ladigan qadamlar

Kodga kiradigan hamma narsa repoda tayyor: qoidalar, indekslar, Cloud Functions, Remote Config shabloni va ilova sozlamalari. Quyidagilarni faqat siz qila olasiz, chunki ular Firebase konsoli yoki Apple hisobingizda.

## 1. Skriptni ishga tushiring (Mac, 5 daqiqa)

```bash
bash scripts/firebase_setup.sh
```

U sizning `firebase login` hisobingiz bilan bazani yaratadi, qoidalar, indekslar, Remote Config va funksiyalarni yuklaydi. Firestore joylashuvini so'raganda `eur3` ni tanlash mumkin; bu tanlov keyin o'zgarmaydi.

## 2. Kirish usullarini yoqing

Konsol → **Authentication → Sign-in method**:

- **Google**: yoqing, qo'llab-quvvatlash emailini tanlang.
- **Email/Password**: **yoqing, bu majburiy.** Telefon raqam va parol bilan kirish shu usul ustida ishlaydi: raqam `998XXXXXXXXX@phone.jschess.app` ko'rinishidagi ichki login bo'lib saqlanadi, SMS yuborilmaydi. Shu usul yoqilmasa, ro'yxatdan o'tishda "Bu kirish usuli hali yoqilmagan" degan xato chiqadi.
- **Anonymous**: yoqilgan holda qoldiring. Eski kodsiz telefon akkauntlari shunday ochilgan; ular ro'yxatdan o'tganda progressi yangi akkauntga o'tadi.
- **Apple**: tez orada. Apple Developer hisobi kerak bo'ladi.

Bitta akkaunt bir vaqtda bitta qurilmada ishlaydi. Qaysi qurilma ekani `users/{uid}/private/session` hujjatida turadi; boshqa qurilmadan kirilsa, eski qurilma avtomatik chiqadi va push faqat yangi qurilmaga boradi. Parolni unutgan telefon akkauntini hozircha konsol → **Authentication → Users** dan o'chirib, qayta ro'yxatdan o'tish mumkin.

Har bir ism faqat bitta akkauntga tegishli (katta-kichik harf farqi hisobga olinmaydi). Band ismlar `usernames/{kichik_harfdagi_ism}` hujjatlarida turadi va ism ro'yxatdan o'tishda hamda ism o'zgartirishda bitta tranzaksiyada tekshiriladi. Eski akkauntlar keyingi kirishda o'z ismini band qiladi.

Eski telefon akkauntlari: parol qo'shilishidan oldin raqam bilan kirish qurilmada anonim akkaunt ochib, raqamni `phones/{raqam}` da band qilardi. O'sha qurilmadagi kirish yo'qolgan bo'lsa (ilova qayta o'rnatilgan, boshqa bundle id), shu raqam bilan ro'yxatdan o'tish yangi akkaunt ochadi. `onSessionWritten` har kirishda buni tekshiradi: raqamning eski akkaunti o'z kirish usuliga ega bo'lmasa, uning reytingi, o'yinlari, kuzatuvlari, kuzatuvchilari va darslari yangi akkauntga ko'chiriladi, eski akkaunt o'chiriladi. Ism yangi akkauntniki qoladi, eski ism bo'shaydi.

Do'st qo'shish "kuzatish" (follow) kabi ishlaydi: o'yinchini ismi yoki kodi bo'yicha topib, bir bosishda kuzatasiz. Kuzatilgan o'yinchiga push boradi (`onFollow`). Kuzatgan ham, kuzatilgan ham bir-birini o'yinga chaqira oladi. Kuzatish faqat o'z ro'yxatingizga yoziladi: `users/{uid}/friends/{fid}` hujjati `follow: true` bilan. Server (`onFollow` / `onUnfollow`) kuzatilgan o'yinchining `users/{fid}/followers/{uid}` ro'yxatini yuritadi, shuning uchun ilovada "Kuzatuvchilarim" ko'rinadi. Eski kuzatuvlar o'yinchi birinchi marta kirganda bir marta ko'chiriladi.

Har bir push (har bir yurish haqidagisidan tashqari) `users/{uid}/notifications` ga ham yoziladi: ilovadagi qo'ng'iroqcha shu ro'yxatni ko'rsatadi.

## 3. Android: SHA kalitlari va yangi konfiguratsiya

Google va telefon orqali kirish Android'da shu qadamsiz ishlamaydi.

```bash
cd android && ./gradlew signingReport
```

`SHA1` va `SHA-256` qiymatlarini konsol → **Project settings → Android ilova → Add fingerprint** ga qo'shing (debug va release ikkalasini ham). Keyin repo ildizida:

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=chess-2157e
```

Bu `google-services.json` va `GoogleService-Info.plist` fayllarini Google kirish ma'lumotlari bilan yangilaydi. Hozirgi faylda `oauth_client` bo'sh.

## 4. iOS: push bildirishnomalar va Apple bilan kirish

To'lovli Apple Developer hisobi kerak (yiliga 99 AQSh dollari; bu Apple to'lovi, Firebase emas).

1. Xcode → Runner → **Signing & Capabilities**: jamoangizni tanlang. **Push Notifications** va **Background Modes → Remote notifications** loyihada allaqachon yoqilgan.
2. developer.apple.com → **Keys** → yangi kalit, **Apple Push Notifications service (APNs)** belgilang, `.p8` faylni yuklab oling.
3. Firebase konsol → **Project settings → Cloud Messaging → Apple app configuration** → `.p8` faylni, Key ID va Team ID ni yuklang.

## 5. Blaze tarifi (pul bilan bog'liq)

Bildirishnoma yuboradigan Cloud Functions faqat **Blaze** (ishlatganingizcha to'lash) tarifida ishlaydi. Karta ulash shart. Kichik ilova odatda bepul limit ichida qoladi, lekin limitdan oshsa pul yechiladi. Yoqqandan keyin **Budgets & alerts** da masalan 1 dollarlik byudjet ogohlantirishini qo'ying.

Blaze'siz ham onlayn o'yin, reyting va do'stlar ishlaydi, ilova ochiq bo'lsa do'st chaqiruvi ekranda oyna bo'lib chiqadi. Faqat ilova yopiq bo'lganda push kelmaydi.

Blaze yoqilgandan keyin funksiyalar va qoidalarni yuklang (har safar `functions/` yoki `firestore.rules` o'zgarganda):

```bash
firebase deploy --only functions,firestore:rules,firestore:indexes,hosting
```

`hosting` o'yin havolalari uchun: `https://chess-2157e.web.app/join/KOD` sahifasi telefonda ilovani ochadi (`jschess://` sxemasi). Birinchi marta konsol → **Hosting** → **Get started** bosish kerak bo'lishi mumkin.

Push ishlayotganini tekshirish: konsol → **Functions** ro'yxatida `onGameCreated`, `onGameUpdated`, `onFriendRequest`, `onFollow`, `onUnfollow`, `onSessionWritten` ko'rinishi kerak. Bitta telefondan do'stga chaqiruv yuboring, ikkinchi telefon qulflangan bo'lsa ham bildirishnoma kelishi kerak. Kelmasa, **Functions → Logs** da `Push failed` qatorini qidiring.

## 6. Keyinroq: do'kon havolalari va majburiy yangilanish

Konsol → **Remote Config**:

- `ios_store_url`: ilova App Store'ga chiqqanda havolasini qo'ying.
- `latest_version`: yangi versiya chiqqanda shu raqamni oshiring, foydalanuvchilarga "yangilash" oynasi chiqadi.
- `min_version`: eski versiyani butunlay to'xtatmoqchi bo'lsangiz, shu raqamni qo'ying; undan past versiyalarda yopib bo'lmaydigan oyna chiqadi.
- `update_message_uz` / `_ru` / `_en`: oynadagi matn (bo'sh qolsa standart matn chiqadi).

## Tekshirish

Ikki qurilmada (yoki emulyator + telefon) turli hisob bilan kiring, **Jamoa → Onlayn o'yin** ni oching va bir xil vaqt nazoratini tanlang. O'yin boshlanadi, yurishlar darhol ko'rinadi, o'yin oxirida reyting o'zgaradi.
