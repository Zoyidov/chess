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
- **Anonymous**: yoqing. Telefon raqam bilan kirish hozircha SMS kodsiz ishlaydi: qurilmaga anonim akkaunt ochiladi va raqam `phones/{raqam}` hujjatida shu akkauntga band qilinadi.
- **Email/Password**: ilovada endi ishlatilmaydi, o'chirib qo'yishingiz mumkin.
- **Phone** (keyinroq): SMS kodni yoqmoqchi bo'lsangiz, shu usulni yoqing va `lib/core/online/phone_number.dart` dagi `kPhoneSmsCode` ni `true` qiling.
- **Apple**: tez orada. Apple Developer hisobi kerak bo'ladi.

Telefon akkaunti cheklovi: SMS tasdiqlash yo'q ekan, akkaunt faqat o'sha qurilmada yashaydi. Boshqa qurilmadan shu raqam bilan kirib bo'lmaydi, akkauntdan chiqilsa u o'chadi va raqam bo'shaydi.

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

Blaze'siz ham onlayn o'yin, reyting va do'stlar ishlaydi; faqat ilova yopiq bo'lganda push kelmaydi.

## 6. Keyinroq: do'kon havolalari va majburiy yangilanish

Konsol → **Remote Config**:

- `ios_store_url`: ilova App Store'ga chiqqanda havolasini qo'ying.
- `latest_version`: yangi versiya chiqqanda shu raqamni oshiring, foydalanuvchilarga "yangilash" oynasi chiqadi.
- `min_version`: eski versiyani butunlay to'xtatmoqchi bo'lsangiz, shu raqamni qo'ying; undan past versiyalarda yopib bo'lmaydigan oyna chiqadi.
- `update_message_uz` / `_ru` / `_en`: oynadagi matn (bo'sh qolsa standart matn chiqadi).

## Tekshirish

Ikki qurilmada (yoki emulyator + telefon) turli hisob bilan kiring, **Jamoa → Onlayn o'yin** ni oching va bir xil vaqt nazoratini tanlang. O'yin boshlanadi, yurishlar darhol ko'rinadi, o'yin oxirida reyting o'zgaradi.
