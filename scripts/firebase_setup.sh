#!/usr/bin/env bash
# Chess ilovasi uchun Firebase'ni bir marta sozlash.
#
# Ishlatish (repo ildizidan):  bash scripts/firebase_setup.sh
#
# Nima qiladi:
#   1. node, npm va firebase-tools borligini tekshiradi (yo'q bo'lsa o'rnatishni so'raydi)
#   2. Sizning hisobingiz bilan `firebase login` qiladi
#   3. Firestore bazasi bormi tekshiradi, yo'q bo'lsa joylashuvini so'rab yaratadi
#   4. Firestore qoidalari va indekslarini yuklaydi
#   5. Remote Config shablonini yuklaydi (ilova yangilanish oynasi uchun)
#   6. Bildirishnoma yuboradigan Cloud Functions'ni yuklaydi (Blaze tarifi kerak)
#
# Skript hech qanday parol yoki kalit so'ramaydi va saqlamaydi.
set -euo pipefail

PROJECT_ID="chess-2157e"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

bold() { printf '\n\033[1m%s\033[0m\n' "$*"; }
ok()   { printf '  \033[32m✓\033[0m %s\n' "$*"; }
warn() { printf '  \033[33m!\033[0m %s\n' "$*"; }
die()  { printf '  \033[31m✗\033[0m %s\n' "$*"; exit 1; }
ask()  { local a; read -r -p "  $1 " a; printf '%s' "$a"; }

bold "1/6 · Kerakli dasturlar"
command -v node >/dev/null || die "Node.js topilmadi. https://nodejs.org dan 22-versiyani o'rnating (yoki: brew install node@22)."
NODE_MAJOR="$(node -p 'process.versions.node.split(".")[0]')"
[ "$NODE_MAJOR" -ge 20 ] || die "Node.js $NODE_MAJOR eski. 22-versiya kerak."
ok "Node.js $(node -v)"
command -v npm >/dev/null || die "npm topilmadi."
if ! command -v firebase >/dev/null; then
  warn "firebase-tools o'rnatilmagan."
  if [ "$(ask "Hozir o'rnataymi? (npm install -g firebase-tools) [y/N]:")" = "y" ]; then
    npm install -g firebase-tools
  else
    die "firebase-tools kerak: npm install -g firebase-tools"
  fi
fi
ok "firebase-tools $(firebase --version)"

bold "2/6 · Firebase'ga kirish"
if ! firebase projects:list >/dev/null 2>&1; then
  firebase login
fi
firebase use "$PROJECT_ID" >/dev/null
ok "Loyiha: $PROJECT_ID"

bold "3/6 · Firestore bazasi"
DB_LOCATION="$(firebase firestore:databases:get "(default)" --json 2>/dev/null \
  | node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{try{const j=JSON.parse(s);console.log((j.result&&(j.result.locationId||j.result.location_id))||"")}catch{console.log("")}})' || true)"
if [ -z "$DB_LOCATION" ]; then
  warn "Firestore bazasi hali yaratilmagan."
  echo "  Joylashuvni keyin o'zgartirib bo'lmaydi. O'zbekiston uchun eng yaqini: eur3 (Yevropa)."
  DB_LOCATION="$(ask "Joylashuv [eur3]:")"
  DB_LOCATION="${DB_LOCATION:-eur3}"
  firebase firestore:databases:create "(default)" --location "$DB_LOCATION"
  ok "Baza yaratildi: $DB_LOCATION"
else
  ok "Baza bor: $DB_LOCATION"
fi

# Firestore triggerlari baza bilan bir joyda ishlashi kerak.
case "$DB_LOCATION" in
  nam5) REGION="us-central1" ;;
  eur3) REGION="europe-west4" ;;
  *)    REGION="$DB_LOCATION" ;;
esac
printf 'REGION=%s\n' "$REGION" > functions/.env
ok "Funksiyalar hududi: $REGION"

bold "4/6 · Firestore qoidalari va indekslari"
firebase deploy --only firestore:rules,firestore:indexes --project "$PROJECT_ID"
ok "Qoidalar va indekslar yuklandi (indekslar bir necha daqiqada tayyor bo'ladi)"

bold "5/6 · Remote Config (yangilanish oynasi)"
if firebase deploy --only remoteconfig --project "$PROJECT_ID"; then
  ok "Remote Config yuklandi"
else
  warn "Remote Config yuklanmadi. Konsolda Remote Config bo'limini bir marta ochib, skriptni qayta ishga tushiring."
fi

bold "6/6 · Bildirishnomalar uchun Cloud Functions"
echo "  Cloud Functions faqat Blaze (to'lovli, ishlatganingizcha) tarifida ishlaydi."
echo "  Kichik ilova odatda bepul limit ichida qoladi, lekin karta ulash shart va"
echo "  limitdan oshsa pul yechiladi. Konsolda byudjet ogohlantirishini qo'yib qo'ying."
if [ "$(ask "Blaze tarifi yoqilganmi va funksiyalarni yuklaymi? [y/N]:")" = "y" ]; then
  npm --prefix functions ci
  if firebase deploy --only functions --project "$PROJECT_ID" --force; then
    ok "Funksiyalar yuklandi"
  else
    warn "Funksiyalar yuklanmadi. Ko'pincha sabab: Blaze tarifi yoqilmagan."
    warn "Konsol → Usage and billing → Modify plan → Blaze, keyin skriptni qayta ishga tushiring."
  fi
else
  warn "Funksiyalar o'tkazib yuborildi. Onlayn o'yin ishlaydi, faqat push bildirishnomalar kelmaydi."
fi

bold "Tayyor"
echo "  Qolgan bir necha qadam konsolda qilinadi: docs/FIREBASE_SETUP.md faylini oching."
