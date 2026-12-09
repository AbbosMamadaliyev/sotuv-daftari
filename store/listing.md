# Store listing — Sotuv daftari 1.0

Everything the App Store Connect and Google Play Console forms ask for (PLAN.md Phase 11.4, spec §12, decision #42).
Copy the texts as they are; the limits are checked by `test/tool/store_listing_test.dart`. Uzbek wording waits for the
owner's review (Phase 11.6).

| Item | Value |
|---|---|
| App name (both stores, both languages) | **Sotuv daftari** |
| Bundle ID / application ID | `com.altzet.sotuvdaftari` |
| Primary category | App Store: **Business** (secondary: Finance) · Google Play: **Business** |
| Price | Free, no in-app purchases, no ads |
| Age rating | App Store **4+** (no objectionable content) · Google Play **Everyone** (IARC questionnaire: all "No") |
| Languages | Uzbek (Latin) and Russian — see "Listing languages" below |
| Privacy policy URL | `https://sites.google.com/view/sotuv-daftari-privacy/home` (owner's Google Sites, #44; text from `make_privacy_page.py --markdown`) |
| Support URL | `https://sites.google.com/view/sotuv-daftari-privacy/home` (the page has the contact address) |
| Contact email | the owner's Gmail (received 2026-12-09; on the privacy page, kept out of the repo) |
| Copyright | `2026 Abbosjon Mamadaliyev` |
| Screenshots | `store/screenshots/appstore/<lang>/` (1320 × 2868, iPhone 6.9") · `store/screenshots/play/<lang>/` (1080 × 1920) |
| Play icon | `store/icon-512.png` · feature graphic `store/feature-graphic-<lang>.png` (1024 × 500) |

## Listing languages

- **Google Play:** Play has no Uzbek listing language (the API refuses `uz`, `uz-UZ`, `uz-Latn`; 2026-12-09), so
  the default **English (en-US)** listing carries the **Uzbek** texts, plus a **Russian (ru-RU)** translation (#45).
  Filled by `python3 tool/store/play.py listing --contact-email …`; the bundle by `play.py bundle` (draft, internal).
- **App Store Connect (done, #46):** primary **English (U.S.)** with the Uzbek texts (ʻ written as ‘, which Apple
  accepts) + **Russian**, filled by `python3 tool/store/asc.py fill` / `screenshots` / `attach`. Original note: if
  Uzbek is offered as a localization, do the same. If it isn't, make the **primary
  language English (U.S.)** filled with the **Uzbek** texts and add a **Russian** localization: iPhones in
  Uzbekistan run in Russian or English, so each person sees a language they read. (The primary language can be
  changed later.)

---

## Uzbek (oʻzbekcha)

**Subtitle (App Store, ≤ 30):**
Savdo, qoldiq va foyda hisobi

**Promotional text (App Store, ≤ 170):**
Nima olindi, nima sotildi — yozib qoʻying. Oy oxiridagi foyda, qoldiq va qarzlarni ilova oʻzi hisoblaydi. Internetsiz, hisobsiz.

**Keywords (App Store, ≤ 100, no spaces):**
savdo,sotuv,daftar,hisob,ombor,qoldiq,foyda,qarz,nasiya,doʻkon,xarajat,tovar,kirim,chiqim,biznes

**Short description (Google Play, ≤ 80):**
Olindi va sotildi yozing — foyda, qoldiq va qarzlarni ilova oʻzi hisoblaydi

**Description (both, ≤ 4000):**

Sotuv daftari — kichik doʻkon va savdo uchun qogʻoz daftarning oʻrnini bosadigan oddiy ilova. Nima olindi, nima sotildi — yozib qoʻyasiz, oy oxiridagi hisob-kitobni ilova oʻzi qiladi.

Yozish oson
• «+» → Sotildi → mahsulot → Saqlash. Narx oldingi yozuvdan oʻzi qoʻyiladi.
• Oxirgi mahsulotlar bir bosishda, qidiruv nomi yoki artikuli boʻyicha.
• Xato yozdingizmi? «Bekor qilish» bir bosishda.

Ilova oʻzi hisoblaydi
• Foyda: har bir sotuvning tannarxi oʻrtacha xarid narxidan olinadi.
• Oy hisoboti: sotuv, tannarx, foyda, xarajatlar, sof foyda, olingan tovar va qoldiq qiymati.
• Har bir mahsulot: qancha qolgani, oʻrtacha tannarxi, sotuv narxi va foyda foizi; kam qolganlari belgilanadi.

Nasiya va qarzlar
• Kim qancha qarz, qachondan beri; qisman toʻlovlar.
• Toʻlov kuni belgilansa — bir kun oldin va oʻsha kuni soat 9:00 atrofida eslatma.

Hammasi joyida
• Qaytarishlar, qoldiqni tuzatish (shikastlangan, yoʻqolgan, qayta sanalgan) va xarajatlar.
• Arxiv: oʻtgan oylar yopiladi va raqamlari oʻzgarmaydi; kerak boʻlsa oyni qayta ochish mumkin.
• Excelga eksport (CSV) — har bir oy alohida.
• Zaxira nusxa — bitta fayl, xohlagan joyingizga (Telegram, Google Drive, pochta); yangi telefonda bir bosishda tiklanadi.

Maʼlumotlaringiz sizniki
Roʻyxatdan oʻtish, internet va reklama yoʻq. Hamma yozuvlar faqat shu telefonda saqlanadi — ilova hech narsani hech qayerga yubormaydi.

Har qanday savdo uchun: kiyim, oziq-ovqat, dorixona, kitob, kanselyariya, ehtiyot qismlar, onlayn doʻkon va boshqalar. Oʻzbek va rus tillarida, yorugʻ va qorongʻi mavzu, soʻm va boshqa valyutalar.

**What's new (1.0):**
Birinchi versiya: sotuv va xaridlar, foyda va qoldiq, nasiyalar va eslatmalar, arxiv, Excelga eksport, zaxira nusxa.

---

## Russian (русский)

**Subtitle (App Store, ≤ 30):**
Учёт продаж, остатков, прибыли

**Promotional text (App Store, ≤ 170):**
Записывайте, что купили и что продали. Прибыль, остаток и долги за месяц приложение посчитает само. Без интернета и аккаунта.

**Keywords (App Store, ≤ 100, no spaces):**
учет,продажи,склад,остатки,прибыль,долги,магазин,расходы,товары,торговля,тетрадь,бизнес,касса

**Short description (Google Play, ≤ 80):**
Записывайте покупки и продажи — прибыль, остаток и долги посчитаются сами

**Description (both, ≤ 4000):**

Sotuv daftari — простое приложение для небольшого магазина и торговли вместо бумажной тетради. Записывайте, что купили и что продали, — итоги месяца приложение посчитает само.

Записывать легко
• «+» → Продано → товар → Сохранить. Цена подставится из прошлой записи.
• Последние товары — в одно касание, поиск по названию или артикулу.
• Ошиблись? «Отменить» в одно касание.

Приложение считает само
• Прибыль: себестоимость каждой продажи — по средней цене закупки.
• Итоги месяца: продажи, себестоимость, прибыль, расходы, чистая прибыль, закупки и стоимость остатка.
• По каждому товару: сколько осталось, средняя себестоимость, цена продажи и процент прибыли; заканчивающиеся товары отмечены.

Долги
• Кто сколько должен и с какого дня; частичные оплаты.
• Если указан срок — напоминание за день и в сам день около 9:00.

Всё под контролем
• Возвраты, корректировка остатка (брак, потеря, пересчёт) и расходы.
• Архив: прошлые месяцы закрываются, их цифры не меняются; при необходимости месяц можно открыть.
• Экспорт в Excel (CSV) — по месяцам.
• Резервная копия — один файл, куда хотите (Telegram, Google Drive, почта); на новом телефоне восстанавливается в одно касание.

Ваши данные — ваши
Без регистрации, интернета и рекламы. Все записи хранятся только на этом телефоне — приложение ничего никуда не отправляет.

Для любой торговли: одежда, продукты, аптека, книги, канцтовары, запчасти, интернет-магазин и не только. На узбекском и русском, светлая и тёмная тема, сум и другие валюты.

**What's new (1.0):**
Первая версия: продажи и закупки, прибыль и остатки, долги и напоминания, архив, экспорт в Excel, резервная копия.

---

## App Store — App Privacy

- **Data collection: "No, we do not collect data from this app."** Nothing leaves the phone: no server, no
  analytics, no crash reporting, no ads, no third-party SDKs that collect data. Backups are files the user sends
  through the system share sheet themselves.
- Tracking: **No**.
- Export compliance: uses no encryption beyond the system's (`ITSAppUsesNonExemptEncryption` = `NO` in Info.plist).

## Google Play — Data safety

- Does the app collect or share any of the required user data types? **No.**
- (So: no data collected, no data shared; encryption in transit and deletion requests are not applicable.)
- Ads: **No**. Target audience: **18+** (business tool; not designed for children). Content rating: Everyone.
- Permissions: `POST_NOTIFICATIONS` (debt reminders, asked when a due date is first set), `RECEIVE_BOOT_COMPLETED`
  (keeps reminders after a restart). No exact-alarm permission.
- App access: no login — "All functionality is available without special access".

## Review notes (both stores)

Sotuv daftari is an offline bookkeeping notebook for small shops. No account or login. To try it: on the first
screen pick a language and currency, then press "+" at the bottom to record a purchase ("Olindi" / "Куплено") and a
sale ("Sotildi" / "Продано"); Home shows the month's profit. All data stays on the device.
