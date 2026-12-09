# Progress

Plan: [`PLAN.md`](PLAN.md) · Spec: [`docs/SPEC.md`](docs/SPEC.md) (v1.1)

Format: for every phase — **Done**, **Verified** (how), **Not verified / waiting** (what still needs the owner or a device).

## ▶ Next step
**Phase 11 — waiting for the owner** (`PLAN.md` §8): back up `~/keys/`;
Android: **sent for review** by the owner (production `1 (1.0.0)`, 2026-12-09) — wait for Google's answer.
iOS: everything is in App Store Connect except **App Privacy** ("Data Not Collected"), the **App Review contact
phone**, and **Submit for Review** — the owner's. The Uzbek review (11.6). Optional on real phones: an Android 8–12 phone (old-Android paths), the 50k-record profile run,
VoiceOver / TalkBack by hand.

## Status

| Phase | Title | Status |
|---|---|---|
| 0 | Preparation (spec, plan, decisions) | ✅ done 2026-12-07 |
| 1 | Project setup & foundations | ✅ done 2026-12-07 (Android run → Phase 11.1) |
| 2 | Domain core | ✅ done 2026-12-07 |
| 3 | Database (Drift) | ✅ done 2026-12-07 |
| 4 | Design system | ✅ done 2026-12-07 |
| 5 | Shell, Products, Quick add | ✅ done 2026-12-07 |
| 6 | Home + History + edit/undo | ✅ done 2026-12-07 |
| 7 | Archive + month lock | ✅ done 2026-12-07 |
| 8 | Expenses, Owed + reminders, Returns, Adjustments | ✅ done 2026-12-08 |
| 9 | Backup/restore, CSV | ✅ done 2026-12-08 |
| 10 | Onboarding, Settings, empty states | ✅ done 2026-12-08 |
| 11 | QA, accessibility, store assets, release 1.0 | 🔶 done on my side 2026-12-08 — waiting for the owner's inputs |
| 12 | Release 1.1 (Insights, PDF, PIN, chart, photos) | ⏳ |

---

## Phase 11 — QA, accessibility, store assets, release 1.0 (2026-12-08)

**Done**
- 11.2 Accessibility: `test/features/audit/accessibility_audit_test.dart` checks every route plus quick add, the
  record form and the currency sheet, in light and dark: Android / iOS tap targets, labelled tap targets, and
  contrast of every fully visible `Text`. Fixes: the "+" in the bottom bar can be pressed with VoiceOver /
  TalkBack; text and money fields are read with their label (the currency is in the money field's label); the
  quantity label is read once. From the Android pass: the dimmed area above a sheet is "Yopish" / "Закрыть" (was
  Flutter's "Kanop" / "Маска"); the Home profit caption is read after the number (it was hidden).
- 11.4 Store assets (spec §12, #42): one icon drawing (`tool/icons/make_icons.py`) → iOS AppIcon, Android
  adaptive + themed (monochrome) + notification icons, `store/icon-512.png`, feature graphics uz/ru. Launch screen
  = the canvas colour, light/dark, on both platforms. `store/listing.md` (names, subtitles, keywords,
  descriptions, privacy answers, review notes; limits tested). Hosted privacy policy `docs/privacy/index.html`
  generated from the ARB strings (tested). Screenshots uz/ru for both stores
  (`integration_test/store_screenshots_test.dart` + `tool/store/compose_screenshots.py`).
- 11.5 Release: Android signing from a git-ignored `keystore.properties` (debug key without it),
  `ITSAppUsesNonExemptEncryption` = NO, Gradle wrapper 9.8.2. Release builds: `app-release.aab` 62.9 MB (≈ 21 MB of
  native code per phone; the rest is debug symbols kept in the bundle's metadata for Play's crash reports),
  `app-release.apk`, iOS `Runner.app` 22.1 MB (`--no-codesign`).
- 11.1 Android pass on `Pixel_7a` (API 36): `tool/emu_tour.sh` (the Android `sim_tour.sh`: `SHOT:`, a screen
  recording, `TAP_ALERT:` presses system-dialog buttons by text via uiautomator). Every tour passes on Android.
  One app change: screens show a quiet spinner if the book isn't loaded after 0.4 s (#43, `AppLoading`) — a cold
  start in debug left Home blank. Tour-side fixes: Material dialog buttons, a fresh install's first-launch
  screens, the keyboard over a chip, a slow first load.
- Tests: 537 (+15 in Phase 11), the perf test skipped.
- 2026-12-09 (#44): privacy text as Markdown with the owner's contact address (`make_privacy_page.py --markdown`)
  → `~/Desktop/sotuv-daftari-privacy.md`, for the owner's Google Sites page (replaces GitHub Pages). Android upload
  key created: `~/keys/sotuv-daftari-upload.jks` (PKCS12, alias `upload`, RSA 2048, valid to 2054) + passwords and
  fingerprints in `~/keys/sotuv-daftari-upload.txt`; `android/keystore.properties` (git-ignored, 600) points to it.

**Verified**
- `dart format`, `flutter analyze` (0 issues), `flutter test` (537 passed).
- 2026-12-09: `flutter build appbundle --release` → `app-release.aab` 62.9 MB signed with the upload key
  (`keytool -printcert -jarfile`: CN=Sotuv daftari, SHA-256 F3:17:E4:10:…:E8:EE); `git check-ignore` covers
  `android/keystore.properties`, no key file is tracked.
- 2026-12-09: the privacy page `https://sites.google.com/view/sotuv-daftari-privacy/home` answers 200 and has the uz + ru text and the
  contact address; it is the privacy and support URL in `store/listing.md`.
- 2026-12-09 (#45): Google Play through the API (`tool/store/play.py`): listing en-US (Uzbek texts) + ru-RU, icon,
  feature graphic, 6 screenshots each, contact email and website; `app-release.aab` 1.0.0 (1) uploaded as a
  **draft** on `internal` with "What's new" uz/ru (`play.py status` shows all of it). The service account needed
  Admin for the app; the change took about a minute to reach the API.
- 2026-12-09: the owner filled App content and the category and sent 1.0.0 (1) to **production review**
  (`play.py status`: production `1 (1.0.0)` completed; the account needs no closed test first).
- 2026-12-09 (#46): App Store Connect through the API (`tool/store/asc.py`): app info en-US (Uzbek texts) + ru,
  Business / Finance, content rights, age rating 4+, free in 175 territories, version 1.0.0 texts, 6 screenshots
  (6.9") per language, review notes; `altool` uploaded the IPA (warning only: from April 2027 builds need the iOS 27
  SDK), build 1 processed and attached (`asc.py status` shows all of it).
- 2026-12-09: `flutter build ipa --release` → `Sotuv daftari.ipa` 23.1 MB (1.0.0 build 1), signed "iPhone
  Distribution" with the team's App Store profile (`get-task-allow` false) — ready for Transporter.
- Android, `Pixel_7a` (API 36), every tour screen-recorded and reviewed: onboarding (uz/ru, light/dark, 1.3×),
  quick add with the software keyboard (Save stays above it, numeric keyboard for numbers), Home / History,
  Archive (Material dialog, date picker), Owed / expenses / returns / corrections / Settings in uz light, uz dark,
  ru 1.3× light and dark. Drift works on the device.
- Android notifications: the `POST_NOTIFICATIONS` prompt (asked at the first due date) answered "Allow"; real
  reminders shown ("Sardor: toʻlov muddati ertaga"); after `adb reboot` both pending reminders (9:00 the day before
  and on the day) are back within 13 s without opening the app.
- Android Auto Backup (API 36 rules): `bmgr backupnow` → uninstall → install restores only
  `sotuv_daftari.sqlite` (the restore safety copy and the notification marker stay out); the app opens on Home with
  its products.
- Android backup by hand (release build): "Zaxira nusxa olish" opens the share sheet with
  `sotuv-daftari-backup-<date>.json` (Quick Share, Drive, Gmail); dismissing it leaves "Hech qachon"; "Fayldan
  tiklash" opens the system picker, a backup from Downloads shows the right preview (2 products, 8 records, dates,
  currency) and restores to Home.
- Android release build: cold start 1.1–1.5 s on the emulator (`am start -W`); first-launch screens: back steps
  currency → language, back on the language screen leaves the app, Home after Start leaves the app (no way back);
  label "Sotuv daftari", the icon and the themed icon on the Pixel launcher; the Android 12+ splash = icon on the
  canvas colour; licenses page lists every package plus Onest and Phosphor.
- iOS (earlier in the phase, iPhone 17 Pro Max simulator): new icon, dark cold launch frame by frame (no white
  flash), store screenshot tours uz/ru.
- iOS release binary: `file_picker_darwin` uses only `PHPicker` (no permission, no purpose string needed); no
  photo-library permission API is called.
- Host benchmark (`flutter test --run-skipped --tags perf`, 50k records): load 204–508 ms, ledger 52–124 ms, month
  5–20 ms.

**Not verified / waiting**
- Android 8–14: 4 KB-page emulator images (API 26, API 29) hang at boot on this Mac — only a real phone can check
  `fullBackupContent` (Android 8–11), notifications without a prompt (< 13) and the pre-12 launch theme.
- 11.3 on a real phone: the 50k-record profile run (`flutter run --profile --dart-define=SOTUV_BENCH=50000`) and
  60 fps scrolling. The emulator ran out of breath (host swapping ≈ 9.5 GB, system ANRs), and its numbers wouldn't
  stand for a phone anyway.
- VoiceOver / TalkBack by hand on a device (semantics are covered by the audit test and Android UI dumps).
- Not needed: `flutter doctor --android-licenses` — `android-sdk-license` is accepted and every build works; the
  warning is about extra licences (only matters if Gradle has to download a new SDK part).
- Owner-only: a backup of `~/keys/`,
  App Store Connect / Play Console forms and uploads, the Uzbek review of all strings and `store/listing.md` (11.6).

---

## Phase 10 — Onboarding, Settings, empty states (2026-12-08)

**Done**
- First launch (spec §4.7.19, #41): shown only while the book isn't set up; a book that already has products or
  records counts as set up and the flag is written before the first frame (the owner's iPhone, a phone backup put
  back by the system), a failed read opens Home. Three screens: **language** (each in its own words, the app
  switches on tap; "Moving from another phone? → Restore from a backup" = the Backup restore flow, straight to
  Home) → **currency** (8 with their signs, so'm checked, saved on tap) → **optional first product** with the
  "+ → Bought → More → Opening stock" hint → **Start** (product saved once even if Start is retried). Back steps
  3 → 2 → 1; after Start the screens can't be reached again (one-way `SetUpGate` + `go_router` redirect, links too).
- Currency sign follows the language when it is the currency's own ("soʻm" ↔ "сум", "som" ↔ "сом", "somoni" ↔
  "сомони"); before, a Russian app showed "soʻm". A sign from an old backup is kept.
- Settings: Language · **Currency** (sheet: "only the sign changes — nothing is converted" + the list) · Backup ·
  Debt reminders · **Expense categories** · **About the app** (version "1.0.0 (1)", what it does, Licenses) ·
  **Privacy policy** (in-app text: what is kept, what isn't done, backups, reminders, deleting).
- Empty-state audit: every empty list explains itself; History got its message and "Add a record". Long-text
  audit: a new widget test visits every route and sheet, empty and full of long names / the largest amounts, in uz
  and ru at 360 × 640 and 320 × 568 with 1.3× text — it found `RecordRow` amounts overflowing at 320 pt; amounts
  (and their detail) now move under the name when they'd leave it less than two fifths of the line.
- Design system: `AppChoiceRow.value` (the sign before the check, aligned on every row).
- Tests (+34 → 522): gate + `resolveSetUp`, the sign rule, onboarding flow (both languages, back, one-way door,
  skip, restore on a new phone, a bad file), `FirstProductCubit` (failure, retry once), Settings (rows, currency,
  categories, about + licenses, privacy), the audit, History's empty state. `pumpTestApp(setUp:)`; the existing
  tours pass `setUp: true`. Tour: `integration_test/onboarding_tour_test.dart`.

**Verified**
- `dart format`, `flutter analyze` (0 issues), `flutter test` (522 passed, the perf test skipped); Drift and l10n
  codegen up to date.
- Simulator tour on the iPhone 17 Pro Max from a fresh install, screen-recorded: welcome uz light → Русский →
  currency (USD) → back → dark → product (1.3×) → Start → Home in dollars; the one-way door; Settings ru → uz,
  currency sheet light and dark 1.3×, categories, About, Licenses, privacy light / dark 1.3×; History, Expenses,
  Owed, Export, Archive, Products, Home empty in uz dark 1.3×. Screenshots reviewed; the Start → Home switch checked
  frame by frame (no flash, no jump).
- Licenses after the real `bootstrap` on the simulator: Onest and Phosphor listed with their texts.

**Not verified / waiting**
- The full package list on the licenses page (test bindings register none) — check in the release build (11.5).
- Restore from a backup on the first screen with the real file picker (covered by widget tests and the Phase 9
  tour of the same flow).
- Android: the first launch, back on the first-launch screens (predictive back) — in the Android pass (11.1).
- Owner: the Uzbek wording of the new screens and the privacy policy (11.6); a contact email for the hosted
  privacy page (11.4).

---

## Between phases — default language and the language switch (2026-12-08)

**Done**
- Owner decision #40 (spec §11): the app opens in **Uzbek** whatever the phone's language (it used to follow a
  Russian phone). `resolveAppLocale` now takes the language stored in Settings (`null` / unknown → uz); the error
  screen shown when the database can't open is always Uzbek.
- Settings → **Language** (first row, value = current language) → sheet listing each language in its own words
  (Oʻzbekcha, Русский) with a check; the pick is saved in the settings row and the whole app switches at once,
  staying on Settings; pending reminders are rewritten in the new language. `bootstrap` reads the stored language
  before `runApp`, so a chosen Russian shows from the first frame.
- The filter sheets' choice row moved into the design system as `AppChoiceRow` (History and the language sheet).
- Tests: `pumpTestApp(language:)` replaces Russian device locales in the flow tests; new
  `test/features/settings/language_flow_test.dart` (switch both ways, reminders rewritten, Russian phone still
  Uzbek, same pick / dismissed sheet writes nothing); `integration_test/language_tour_test.dart`.

**Verified**
- `dart format`, `flutter analyze` (0 issues), `flutter test` (488 passed).
- Simulator tour on the iPhone 17 Pro Max: row and sheet in uz light, ru light, ru dark, ru dark 1.3×, back to uz
  (Home in uz dark 1.3×); the tour leaves the language at the default.
- Installed on the owner's iPhone 14 Pro (release build).

---

## Phase 9 — Backup / restore, CSV (2026-12-08)

**Done**
- Backup file (`data/backup/backup_format.dart`): one JSON file with every table (ids kept) and the settings;
  `kind` backup / safety copy, `schemaVersion` 1, `appVersion`, `exportedAt`, money scale, currency. Decoding checks
  the whole file first: not a backup (other file, > 64 MB, not UTF-8), newer version, damaged (cut short, broken
  links, impossible values, duplicate names) → nothing changes.
- Restore (`data/backup/backup_store.dart`, `app/backup/backup_controller.dart`): preview → safety copy of a
  non-empty book (`restore_safety_copy.json` in Application Support, tmp → rename; no copy → no restore) → one
  transaction replaces everything (children first, batch insert with ids, settings) → the app starts over on Home
  (new router, drafts and the quick-add draft dropped) with "Backup restored" + Undo; the copy stays on the Backup
  screen ("Data from before the last restore") and opens the same preview. Reminders re-plan from the new book.
- Save through the share sheet (`share_plus`; "Last backup" moves on only when the sheet reports it was sent);
  pick with `file_picker`; encoding/decoding off the main thread (`IsolateWork`).
- Home nudge (pure `backupNudge`): never backed up → 30 days after the first entry; backed up → 30+ calendar days
  and something changed since; the banner's button saves a backup. Settings' first row "Backup" with the last date.
- "Export to Excel" (More): months with records, newest first, with counts → `sotuv-daftari-YYYY-MM.csv` through the
  share sheet: BOM, `;`, CRLF, decimal comma, a summary block (sales, cost of goods sold, corrections, profit,
  expenses, net profit, bought, stock left), then one row per record oldest first (signed so the profit column adds
  up), exact tiyins, formula guard, labels in the app language.
- Android Auto Backup / device transfer: only the database and its journal (`res/xml/backup_rules.xml`,
  `data_extraction_rules.xml`); the reminder "asked" marker moved to the cache folder (never in a phone backup).
- Records written together (a sale and its paid-now payment) now sort by kind — the payment after its sale
  (History: above it; CSV: below it). Was: arbitrary (ids from different tables).
- Decision #39 (spec §4.7.18, §13, changelog; §4.7.17 marker text); `PLAN.md` §1/§3/Phase 9/§9/§10. 46 ARB keys
  (uz / ru / en). `AppIcons.restore`, `AppFormat.dateTime`, `showAppSheet(dismissible:)`.
- Found on the simulator and fixed: (1) the message after an Undo of a restore offered another Undo — now a plain
  message (the replaced book stays reachable from Backup); (2) "Restore from a file" had the upload (backup) icon —
  now cloud-down; (3) in the CSV a sale's paid-now payment came before the sale (see above).
- Simulator tools: `tool/sim_tap.sh X Y [shot]` taps system UI at device points (`sim_tap_alert.sh` now uses it);
  `sim_tour.sh` handles `TAP_AT:x,y[,shot]` and refuses a target that doesn't compile (`flutter drive` would run the
  previously installed test instead — it happened twice during this phase).

**Verified**
- Quality gate: format clean, analyze 0 issues, **487 tests green** (+1 perf skipped), l10n generated, no Drift
  change, no `double` in `lib/domain` / `lib/core`. Coverage: `lib/domain` 98.3 %, `lib/core` 97.4 %,
  `lib/data/backup` 100 %, `lib/data/repositories` 100 %, `lib/app/backup` 90.8 %, `lib/features/backup` 95.2 %,
  `lib/features/export` 100 %, `lib/features` 89.7 %, `lib/design_system` 91.3 %.
- Tests (new, 45): backup format (14: round trip of every field, header, preview numbers, BOM, language fallback,
  not a backup / too large / newer version, 39 damaged cases), store (5: export → restore on another phone gives
  the same book, numbers, debts and settings; ids kept and new ids after; safety copy keeps the phone's "last
  backup"; empty book; a failing restore changes nothing), month CSV (5, hand-computed moving-average numbers,
  quoting, formula guard, profit column = month profit), nudge (5), backup flows through the real app (11: save /
  dismissed share, restore + Undo, put back later, empty phone, Cancel, four bad files, no safety copy → no restore,
  quick-add draft dropped, nudge after 30 days / not before / "32 дня" in ru), export flows (4: CSV numbers equal
  Home's tiles, ru labels, share failure, empty book), a tie case in the record feed.
- **Simulator (iPhone 17 Pro Max, debug, fresh install, real share sheet / Files / picker):**
  `integration_test/backup_tour_test.dart`, 32 screenshots + recording. Home nudge (uz light, uz dark, ru light 1.3×,
  ru dark 1.3×) → its button → share sheet dismissed → `lastBackupAt=null`, nudge stays; More (Export row),
  Settings ("Hech qachon"), Backup; "Zaxira nusxa olish" → share sheet → **Save to Files → Save** → "Zaxira nusxa
  saqlandi", "Bugun" (1 773-byte file); a sale added after the backup; "Fayldan tiklash" → **the real picker → the
  saved file** → preview (Bugun + time, 2 products, 6 records, 29 oktabr – 3 dekabr, soʻm (UZS), warning) →
  Tiklash → Home, sales 3 → 2, "Zaxira nusxa tiklandi · Bekor qilish" → Undo → sales back to 3, "Oldingi
  maʼlumotlar qaytarildi" with no Undo; Backup shows the copy row → put-back preview; picker opened again and closed
  with ✕ → nothing; Export (Dekabr 5 ta / Oktabr 2 ta) → share sheet → Copy; the CSV on the phone checked line by
  line (BOM, summary, rows, quoted note, tiyins). Variants: Backup screen, preview sheet and Export in uz dark,
  ru light 1.3×, ru dark 1.3× — no clipping; at 1.3× the preview's buttons stack (Восстановить over Отмена), the
  copy row wraps to three lines. Recording frame by frame around Restore and Undo: the sheet → Home is a cut in one
  frame (the session restarts), no white/dark flash, the snackbar slides in after.

**Not verified / waiting**
- Android (11.1): the backup rules (`adb shell bmgr backupnow` → uninstall → reinstall → the database comes back,
  the marker and the safety copy don't), the share sheet / picker on Android, restore on a real device.
- A real "move to a new phone" with Telegram / Google Drive (the simulator used Files); a big book (50k records)
  through backup, restore and CSV (11.3 benchmark).
- Opening the CSV in Excel / Google Sheets (layout follows the Excel uz/ru rules; checked as text only).
- App Store review of `file_picker` (photo-library purpose strings) — 11.5.
- Owner (non-blocking, 11.6): Uzbek wording — "Zaxira nusxa", "Zaxira nusxa olish", "Fayldan tiklash", "Oxirgi
  tiklashdan oldingi maʼlumotlar", "Hali zaxira nusxa yoʻq: yozuvlaringiz faqat shu telefonda", "Excelga eksport".

---

## Phase 8 — Expenses, Owed + reminders, Returns, Adjustments (2026-12-07 … 2026-12-08)

**Done**
- Domain (pure, tested): `owedCustomers` / `customerDebt` in `domain/reports/owed.dart` (customers grouped by the
  normalized name, open sales oldest first, overdue first, since / due dates); `planReminders` in
  `domain/reports/reminders.dart` (one reminder per customer and due date, 09:00 the day before and on the day,
  ids from the oldest sale, at most 60, past times dropped). `BookData.debtsOf(today)` cached per snapshot;
  `DebtPaymentRepository.update`.
- Shared record-form layer (`features/records/presentation/record_form.dart`, `record_form_sheet.dart`):
  `FormStatus`, `RecordFormWrites` (problems shown after the first save, busy states, write rejections → messages),
  `FormOutcome` + snackbar with Undo, `pickRecordDate` (locked months and dates before the sale disabled),
  `FormDrafts` (a closed new-record sheet keeps its draft for the run), `showFormSheet<C, S>`, `SheetTitle`,
  `FormProblemBanner`, `RecordDateRow`, `FormFooter`.
- Expenses (`/more/expenses`): month list with total, add / edit / delete with Undo; categories screen
  (add, rename, archive; the last active one stays; defaults per spec).
- Owed (`/owed` from Home's Owed tile, `/more/owed`): customers with amount, since when, due date, overdue mark;
  customer page with open sales and payments; per-sale payment (at most what's owed, "still owed" shown),
  customer "Record payment" = lump sum (oldest debts first, capped with a note); payments editable / deletable
  with Undo; overpaid-only customers listed last with the overpaid amount.
- Due-date reminders (spec §4.7.9): permission asked only when the first due date is set, with the caption
  "reminder a day before and on the day, around 9:00" under the date; denied → caption says reminders are blocked,
  Settings shows a banner with "Open phone settings"; Settings switch (`/more/settings`) turns them off / on.
  `LocalNotificationScheduler` (`flutter_local_notifications` 23 + `timezone` + `flutter_timezone`; diffs the
  pending set; time-zone change → reschedule; Android inexact, `POST_NOTIFICATIONS`, boot receivers) behind the
  `ReminderScheduler` interface; `ReminderSync` (plans in the app language, serialized, permission once per run,
  tapping a reminder opens the customer page; `--dart-define=SOTUV_REMINDERS_SOON=true` = all within a minute).
- Returns: from an edit-sale sheet ("Return goods") or quick add → sale picker (searchable, pieces left shown);
  at most the pieces not returned yet, dated on or after the sale; owed sale → debt shrinks.
- Stock corrections from product detail ("Correct stock"): recount (counted pieces → difference up or down) or
  write-off (damaged / lost / gift / other); value at average cost; never-bought product → "use Bought → Opening
  stock" hint.
- Quick add: "Also" links (Expense always; Payment when someone owes; Return when a sale can still come back);
  edit-sale sheet links "Return goods" / "Record payment". Every record row opens its own edit form.
- DS: `RecordRow.warning` + `WarningMark`, `FieldError`, `AmountLine` (value now right-aligned), catalog + goldens
  updated (reviewed). 101 new ARB keys (uz / ru / en). Decision #38 (spec §4.7.17, §13, changelog; `PLAN.md`).
- Found on the simulator and fixed: (1) "never asked" was shown as "notifications are off" (both platforms report
  it the same way as "refused") — the app now remembers on the phone that it asked (`ReminderScheduler.hasAsked`,
  a marker file next to the database, not in the book), and shows nothing "off" while the system prompt is up;
  (2) iOS drops reminders scheduled before the user allowed notifications and the app thought they were pending —
  a permission change now reschedules everything; (3) the category sheet's "Arxivga oʻtkazish" wrapped onto two
  lines — `AppButtonBar` now stacks when a label wouldn't fit; (4) ru "Долг с: Сегодня" → "Долг с сегодняшнего
  дня" / "Долг с 6 декабря" (`AppFormat.owedSince`; uz "Bugundan beri" / "6 dekabrdan beri").
- Simulator tools: `tool/sim_tap_alert.sh` (+ `tool/sim_click.swift`) answers the iOS notification alert by clicking
  its button on the Mac screen (simctl can't grant notifications, the alert ignores the keyboard); `sim_tour.sh`
  calls it at `TAP_ALERT:` lines. Needs Accessibility permission for the terminal; `flutter drive` uninstalls the
  app at the end, so every run starts unasked.

**Verified**
- Quality gate: format clean, analyze 0 issues, **442 tests green** (+1 perf skipped), codegen up to date, no
  `double` in `lib/domain` / `lib/core`. Coverage: `lib/domain` 98.0 %, `lib/core` 98.9 %, `lib/data/repositories`
  100 %, `lib/app/reminders` 96.8 %, `lib/features` 89.1 % (`settings` 94.1 %, `expenses` 89.2 %, `products`
  88.4 %, `owed` 87.6 %, `records` 87.6 %, `returns` 84.8 %), `lib/design_system` 91.3 %.
- Tests (new): owed / customer debt and reminder planning (domain); payment edit (repository); flows through the
  real app — expenses (4), Owed (7: Home tile → list → customer, lump sum oldest first with Undo, pay one sale in
  full, payment edit/delete, More → Owed, "since today" uz/ru), returns (4), stock corrections (3), reminders (7:
  pending set follows the book, nothing asked at launch, asked once at the first due date, refused → the line says
  so, the prompt up → nothing "off", refused in an earlier run → Settings banner at once and gone after allowing,
  Settings off/on, tapped / launching reminder opens the customer), record forms (8); `AppButtonBar` side by side
  vs stacked.
- **Simulator (iPhone 17 Pro Max, debug, fresh install each run, `SOTUV_REMINDERS_SOON=true`):**
  `integration_test/debts_expenses_tour_test.dart`, 51 screenshots + recording — Home → Owed, customer page, lump sum
  (prefilled and capped), payment saved + edit, More, expenses + add, categories + edit (archive button on one line,
  stacked), recount / write-off + saved, quick-add "Also" links, sale picker, return + saved, Settings; **the system
  permission alert appeared only when the first due date was set** (the line under the date stays "Eslatma: … soat
  9:00 atrofida" behind it); the script pressed "Allow" (`TAP_ALERT: clicked 'Allow' (exit 0)`) → `PERMITTED:true`,
  4 reminders pending, **the first real notification delivered 16 s later** ("Sardor: toʻlov muddati ertaga — Qarzi
  3 500 soʻm. Koʻrish uchun bosing."), more arrived during the variants (ru: "Sardor: срок оплаты сегодня — Долг
  3 500 so‘m. Нажмите, чтобы открыть."); then uz dark, ru dark 1.3×, ru light 1.3× (owed, customer, lump sum,
  expenses, expense edit, Settings, stock correction, return): ru reads "Долг с 1 декабря" / "Долг с сегодняшнего
  дня"; at 1.3× long sale rows wrap / ellipsize the due date, buttons stack — readable.
- **Denial run** (`SOTUV_TOUR_DENY=true`, fresh install): the script pressed "Don't Allow" → `PERMITTED:false`, the
  line under the date says "Telefon sozlamalarida bildirishnomalar oʻchirilgan" (with "Muddatni olib tashlash"),
  Settings shows the warning banner with "Sozlamalarni ochish".

**Not verified / waiting**
- Android (Phase 11.1): the notification setup (`POST_NOTIFICATIONS` prompt on Android 13+, inexact alarms, boot
  receivers, channel name) is built but not run on a device or emulator yet.
- The notification icon is Flutter's default until the app icon is made (11.4).
- Tapping a delivered banner on a phone (covered by widget tests: a tapped reminder and a launching one open the
  customer page); reminders at the real 09:00 over a day boundary (the simulator run used the "soon" switch).
- Owner (non-blocking, 11.6): the Uzbek wording "Bugundan beri" / "6 dekabrdan beri", "Toʻlovni yozish", "Qarz
  eslatmalari", the reminder texts ("Sardor: toʻlov muddati ertaga — Qarzi 3 500 soʻm. Koʻrish uchun bosing.").
- Note for later runs: the full test suite hung once while an Xcode build ran at the same time; run them one after
  the other.

---

## Phase 7 — Archive + month lock (2026-12-07)

**Done**
- Domain (pure, tested): `monthLockStatus` (current / grace / closed / reopened) and `lastOpenDay` in
  `domain/rules/month_lock.dart`; `archiveMonths` / `earliestMonth` in `domain/reports/archive.dart` (first record
  month or an earlier reopened month → last month, newest first, empty months included).
- `BookData.summaryOf(month, today)`: past-month summaries computed once per snapshot (Archive cards build lazily).
- Home's dashboard extracted into `MonthDashboard` (lock control, banners, hero, panel, records) and reused by the
  Archive. Home's ‹ › now also reaches an earlier reopened month.
- Archive tab (`features/archive`): `MonthCard` list (title + lock status, Profit | Net profit, Sales | Stock left
  with pieces) → `ArchiveMonthScreen` (`/archive/:yyyymm`) = the same dashboard with all of the month's records;
  "See all" → History inside the Archive tab (`/archive/history`); empty state; broken link → "not found".
- Month lock UI: status line under the month title — "Month closed" (lock), "Open until 5 December" (calendar, grace
  days), "Open for changes" (reopened). Closed month: "Open month" text button; the closed-record snackbar has the
  same action. Confirmation names the month that closes when another one is open. Reopened month: banner "You opened
  this month for changes…" + "Close month" (no confirmation). The slot eases between states (`AnimatedSize`, 180 ms,
  off with reduce-motion).
- `TodayCubit` (app-scoped): re-reads the date at local midnight and on app resume (`AppLifecycleListener`); Home,
  the Archive and record lists watch it, so a month that locks on the 6th shows as closed without a restart.
- DS: `MonthCard`, `MonthTitle`, `MonthStatusLine`, `MonthSwitcher.status/statusIcon`, `StatPanel` grid shared,
  `showMessageSnackBarOn(actionLabel:, onAction:)`; catalog + `data` goldens updated (reviewed). `AppFormat.dayMonth`.
- `SettingsRepository` provided to the tree; placeholder tab screen and its two ARB keys removed; 7 new ARB keys.
- Decisions #37 (spec §4.7.16, §13, changelog; `PLAN.md` §1, §3, §7, §9, §10).

**Verified**
- Quality gate: format clean, analyze 0 issues, **397 tests green** (+1 perf skipped). Coverage: `lib/domain`
  98.6 % (`rules` 100 %), `lib/data/repositories` 100 %, `lib/features` 89.3 % (`archive` 100 %, `dashboard`
  97.4 %), `lib/app/today` 100 %, `lib/design_system` 90.5 %.
- Tests: lock status at the boundaries (5th grace / 6th closed, year change, reopened, clock went back); archive
  months (gaps, reopened month before the first record, future records); `summaryOf` = `summarizeMonth`, cached per
  book and kept by `withSettings`; `TodayCubit` midnight timer + refresh on resume; `MonthCard` is one button node
  with every figure; MonthSwitcher status. Flows through the real app (9): Archive numbers = `summarizeMonth` + by
  hand → month page (read-only, "See all" → filtered History in the Archive tab); reopen (Cancel keeps it closed →
  confirm → banner → edit a November sale → Archive card says "open" → Close → read-only); reopening November
  closes October and the dialog says so (October, without records, leaves the Archive); closed-record snackbar →
  "Open month"; **lock boundary with an injected clock: 23:59 on the 5th open, the midnight timer → closed on the
  6th**; resume after two days → closed; ru 1.3× dark; broken link.
- **Bugs found and fixed:** the "open until" calendar vs lock icons looked alike at 16 px (grace now uses a calendar);
  the content under the lock control jumped when "Open month" became the banner (now eased); a reopened month
  whose records were all deleted would have dropped out of the Archive and could never be closed (always listed now).
- **Simulator (iPhone 17 Pro Max, debug, fresh install):** 26 screenshots + recording
  (`integration_test/archive_tour_test.dart`) — empty Archive, two past months, closed month page + records, closed-
  record snackbar with "Open month", Cupertino confirmation, reopened banner, edit sheet on a reopened month's sale,
  Archive card "open", reopening the other month (dialog names the one that closes), close again, Home last month;
  clock set to the 5th (Home + Archive "5 dekabrgacha ochiq") and the 6th ("Oy yopilgan") via app resume; then
  uz dark, ru dark 1.3×, ru light 1.3×. Frame-by-frame: card push/pop and the dialogs animate; long names wrap,
  ru 1.3× fits. The lock slot's height change is eased (widget test: 12 in-between frames over 180 ms), but in the
  debug build the frame right after "Open month" is confirmed arrives ~100 ms late (dialog close + new snapshot), so
  the recording shows most of the move in one frame — re-measure in release (11.3).

**Not verified / waiting**
- The midnight timer on a real device left open overnight (covered by widget tests with an injected clock and by
  resume on the simulator).
- Android (Phase 11.1). Owner: a look at the Uzbek wording "5 dekabrgacha ochiq", "Oyni ochish / Oyni yopish"
  (non-blocking, 11.6).

---

## Phase 6 — Home + History + edit/delete with Undo (2026-12-07)

**Done**
- Domain (`lib/domain/records/record_feed.dart`, pure + tested): `RecordFeed` — every record of the book (sales,
  purchases, returns, adjustments, payments, expenses) as one `RecordEntry` list, newest first (date, then entry
  order), with per-day / per-month views and the months that have records; `RecordFilter` + `filterRecords` (type,
  product, month, needs-checking, search over product name/SKU, customer, supplier, note, expense category). Built
  lazily once per book snapshot (`BookData.records`).
- Home (`features/dashboard`): ‹ month › (no months before the first record, none after today; past month shows
  "Month closed"), hero Profit with a caption ("Sales − cost of goods sold", plus stock corrections when any), stat
  panel Sales (+ returns) | Bought · Stock left (value + pieces) | Owed to me (current month only) · Expenses | Net
  profit, the all-time "N sales need checking" banner → filtered History, today's records (a past month: all of them
  under date headers), "See all" → History for that month, empty state with one "Add a record" action.
- History (`features/records`): `/history` (Home tab) and `/more/history` (More tab, which now lists History), query
  `month=` / `review=1`; search field; filter chips Type (only existing types) · Product (searchable sheet, archived
  included) · Month · Needs checking · Clear (keeps the search) — **wrapped**, so active filters are always in sight;
  "Nothing found" / "No records yet" states.
- Shared record list (`RecordSliverList`): title / type · details / amount per record type, "Check" mark on flagged
  sales, date headers, tap → edit (sales, purchases), swipe left → delete with snackbar Undo (all six types; a sale
  goes with its payments and returns and says so; one Undo restores all, original IDs), a screen-reader Delete
  action; closed-month records don't swipe and explain why on tap. Product detail uses the same list.
- Editing: `openEditSheet` runs the quick-add sheet with its own `QuickAddCubit(editing: …)` (the add-draft is
  untouched): "Edit sale / purchase", fixed type, no "Paid now", Delete as the second button, quantity ≥ returned
  pieces, date ≤ the earliest return/payment, oversell check counting the sale's own pieces, fractional prices kept
  editable; Save → "Changes saved" + Undo (puts the previous values back; refused with a message if the month closed).
- Money display: `MoneyFormatter(wholeUnits:)` — UZS shows whole so'm (average costs no longer show ",89"), as spec
  §4.6 always said; "−0" can't appear.
- Removed `lib/domain/catalog/product_history.dart` (replaced by the feed). 36 new ARB keys (uz/ru/en), expense
  category names localized.
- Decisions #36 (spec §4.7.15, §4.7.12 money display, §13, changelog; `PLAN.md` §1, §3, §7).

**Verified**
- Quality gate: format clean, analyze 0 issues, **371 tests green** (+1 perf skipped). Coverage: `lib/domain` 98.6 %
  (`records` 100 %), `lib/data/repositories` 100 %, `lib/features` 88.8 % (`dashboard` 100 %, `records` 90.1 %),
  `QuickAddCubit` 95 %, `lib/core/money` 100 %.
- Tests: record feed + filters (10), edit / delete through the cubit with real Drift repositories (15: prefill, save +
  undo, undo refused after a change or a closed month, min quantity and latest date from linked returns/payments,
  own-pieces stock, delete + undo with linked records, refused delete, purchase edit/delete, fractional UZS price),
  record actions for every type (6), **Home numbers equal `summarizeMonth` / `totalOutstanding` for a fixed seed**
  plus hand-checked round numbers (8 flows: past closed month, edit + Undo, swipe delete with linked records + one
  Undo, delete from the sheet, banner → filtered History, empty notebook, ru 1.3× dark), History flows (6: all
  records with date headers, search by product / customer / note / category, every filter + Clear, needs-checking
  toggle, empty history, ru 1.3× dark with every active chip on screen), UZS whole-so'm formatting.
- **Bugs found and fixed:** UZS amounts showed average-cost fractions ("44 388,89 soʻm") against spec §4.6; History's
  filter chips scrolled sideways so a filter that was already on (from the banner or "See all") was off-screen; the
  History search controller was first created during dispose on an empty book (crash on leaving the screen).
- **Simulator (iPhone 17 Pro Max, debug, fresh install):** 35 screenshots + recording
  (`integration_test/home_history_tour_test.dart`) — empty Home / More / History, seeded Home (last month seeded
  through an adjustable clock), half swipe showing Delete, full swipe → snackbar → Undo, tap → edit sheet → +1 → Save
  → "Changes saved", last month (closed, dated records, locked-record message), banner → filtered History, all
  records, search with keyboard, type / product / month sheets and results, product detail history; then Home,
  History and the edit sheet in uz dark, ru dark 1.3×, ru light 1.3×. Long product names wrap to two lines (ru 1.3×:
  ellipsis), amounts stay on one line, the edit sheet stacks its buttons at 1.3×.

**Not verified / waiting**
- Returns, adjustments, payments and expenses aren't tappable yet (their forms come in Phase 8); they can be deleted.
- After deleting near the end of a long list the list scrolls up (shorter content); after Undo the row is back in
  its place but may be just below the fold — acceptable, noted.
- Stale-backup nudge on Home → Phase 9 (the slot is there).
- Android (Phase 11.1). Owner: please try Home → edit/delete → Undo on a real phone (non-blocking).

---

## Phase 5 — Shell, Products, Quick add (2026-12-07)

**Done**
- Read model: app-scoped `BookCubit` (`lib/app/book/`) — `BookData` = live `Book` + `Ledger` + `CatalogIndex` +
  settings, computed once per snapshot (settings-only changes reuse the ledger). `AppFormat` (money in the app
  currency, pieces, percent, "Today / Yesterday / 5 dekabr") and `writeRejectionMessage` in `lib/app/format/`.
- Domain (`lib/domain/catalog/`, pure + tested): `CatalogIndex` (last sale / purchase price by date then entry order,
  recent products per type, name/SKU search, exact match incl. archived, channel / customer / supplier suggestions),
  `marginPercent`, `isLowStock`, `productHistory`.
- Shell: `StatefulShellRoute.indexedStack` — Home · Products · (+) · Archive · More with per-tab stacks, tapping the
  open tab returns to its root; sheets open on the root navigator (above the bar). Archive / More are temporary
  placeholders.
- Quick add (`features/quick_add`): app-scoped `QuickAddCubit` (draft survives dismiss) + `QuickAddSheet`: Sold |
  Bought, picker with recent chips / results / inline "Add …" and "Restore …", picked-product field with stock,
  quantity stepper + price (prefilled), total, oversell warning (non-blocking), date (calendar, closed days
  disabled), "More" (on credit + customer suggestions + due date + paid now + channel suggestions + note / opening
  stock + supplier + note), Save → snackbar Undo, "Add another" → inline "Saved — Undo", cursor back in the search.
  Inline problems after the first Save; "More" opens for its own problems; database refusals in plain words.
- Products (`features/products`): list (search, archived filter, stock, cost · sells · profit %, "Running low",
  oversold stock in warning colour with "−"), detail (stock, value, average cost, last selling price, profit per piece
  + %, history newest first), add / edit sheet (name, code, low-stock threshold; duplicate names explained live,
  archived name → Restore), archive with Undo / delete without history with Undo, restore.
- Design system: `PickedProductField`, `ProductRow`, `LowStockMark`, `AppSwitchRow`, `ScreenHeader`, `AppButtonBar`,
  `showAppDatePicker` + date-picker theme; `ProductPicker.focusNode`; `MoneyField` now always shows the currency
  ("0 soʻm" while empty — goldens updated and reviewed). 78 new ARB keys (uz/ru/en).
- Decisions #35 (spec §4.7.14, §13, changelog; `PLAN.md` §3, §7, §9, §10).

**Verified**
- Quality gate: format clean, analyze 0 issues, **328 tests green** (+1 perf skipped). Coverage: `lib/domain` 98.1 %
  (`catalog` 98.4 %), `lib/data/repositories` 99.9 %, `QuickAddCubit` 95 %, `lib/features` 85.5 %,
  `lib/design_system` 90.2 %.
- Tests: catalog lookups (20), `QuickAddCubit` with the real Drift repositories (25: prefill, typed price kept,
  decimal mark, UZS fraction not prefilled, issues, owed/paid-now/due date, save sale/purchase/opening stock, add
  another, refused write, undo incl. paid-now payment and the month-closed case, inline create/restore, draft
  re-open rules), widget flows through the real app (**typical sale in 3 taps on one screen**, snackbar Undo, inline
  new product with price focus, oversell warning, inline problems, add another + inline Undo, Bought prefill + draft
  after dismiss, archived product restored from the picker, ru 1.3× dark layout), products flows (empty state + add,
  list numbers / low stock / filter / search incl. SKU, detail numbers + history order, archive + Undo, delete +
  Undo, duplicate / archived names), tab stacks.
- **Bugs found and fixed:** the bottom bar filled the whole screen inside a `Scaffold` (centre "+" `Center` grew to
  full height — invisible in Phase 4 goldens; regression test added); prefilled prices used a plain space while typed
  ones use NBSP; Undo after deleting a product called the closed screen's cubit (now goes to the repository);
  "Add another" left the cursor in the price field; empty price fields hid the currency.
- **Simulator (iPhone 17 Pro Max, debug, fresh install, real software keyboard):** 31 screenshots + recording —
  uz light full flow (empty products, new product inline with opening stock, add another, second product, sale with
  typed price, 3-tap sale with prefilled price, oversell warning, owed sale with customer + paid now, date picker
  with future days disabled + hint, products list numbers, detail, edit sheet), then products / detail / quick add
  with "More" in uz dark, ru dark 1.3×, ru light 1.3×. Keyboard: Save stays above the keyboard (text and numeric pad;
  UZS gets the pad without a decimal key). Frame-by-frame: later sheet opens slide up together with the keyboard in
  ~8 frames, close slides down, no wrong-theme flash.

**Not verified / waiting**
- First sheet open in the debug build again appeared without its slide-in frames (keyboard first, sheet popped in) —
  re-measure in profile/release (11.3).
- iOS launch screen is still the template's white one (white flash before the first frame in dark mode) → 11.4.
- Currency symbol comes from settings (seeded "soʻm") — Russian UI shows "soʻm" until onboarding/settings let the user
  pick "сум" (Phase 10). → Phase 10: the sign follows the language (#41).
- Archive / More tabs are placeholders; the quick-add "More" link (Expense / Owed payment / Return) comes in Phase 8;
  history rows aren't tappable until edit (Phase 6). → Phase 6: History rows edit; More lists History.
- Reminder scheduling for due dates (Phase 8) — due dates are saved now, no notification yet.
- Android (Phase 11.1). Owner: please try quick add on a real phone (non-blocking, `PLAN.md` §8).

---

## Phase 4 — Design system (2026-12-07)

**Done**
- Research (Mobbin, iOS): entry sheets (YNAB, Monarch, GoPay), month dashboards (Buddy, Quicken, Monarch), dated
  record lists (Mercury, Origin, Airwallex), "search or add" pickers (Shopify, BitePal). Patterns taken: segmented
  in/out toggle on top of the sheet, one pinned primary button, label-left / value-right ledger rows, ‹ month ›
  switcher, amounts right-aligned in tabular figures, inline "add new" row in the search results.
- Proposal page (non-blocking) for the owner: https://claude.ai/artifact/H6bh9mnCEPxNVHo8oBiqUv — direction, palette
  with contrast numbers, type, icons, rules, app-icon concept, mock-ups of Home / Quick add / Products / Home dark.
- Decisions #34 (spec §7.4, §13, changelog; `PLAN.md` §3/§6/§9/§10): "tidy ledger", one ink-blue accent, hairlines
  instead of shadows, Onest + Phosphor bundled, radii 12/20/pill/8, 4-pt spacing, 120/180 ms motion, native platform
  behaviour, system numeric keyboard.
- Fonts: Onest variable → static 400/500/600/700 with fontTools, subset to Latin + Latin-1/Ext-A + Cyrillic +
  punctuation/currency (≈ 65 KB each; `tnum` kept; glyph coverage checked: `ʻ ʼ − NBSP ₽ ₸ ₺ €`). Phosphor 2.1
  regular + fill fonts (tree-shaken in release). Licenses bundled and registered in `LicenseRegistry`.
- Tokens (`lib/design_system/tokens/`): `AppColors` + `AppTypography` (`ThemeExtension`s with lerp), `AppSpacing`
  (s2…s48, gutter 16), `AppRadii`, `AppSizes`, `AppMotion` (`AppMotion.of` → zero with reduce-motion), `AppIcons`
  (51 icons). `AppTheme.light/dark` from tokens only: own colour scheme, text theme, inputs, sheets, dialogs,
  snackbars; iOS no-splash + Cupertino transitions, Android ripple + predictive back
  (`android:enableOnBackInvokedCallback`); Cupertino override theme for native pickers/alerts.
- Components: `AppButton` (primary/secondary/text/destructive; disabled, loading), `AppSheet` + `showAppSheet`
  (Save pinned above the keyboard), `MoneyField` + `MoneyTypingFormatter` (live NBSP grouping, caret kept, one
  decimal mark, UZS whole, 10-digit cap), `QuantityStepper` (≥ 48 buttons, typing, bounds), `FieldLabel`,
  `AppTextField`, `AppSearchField`, `FieldPair`, `AppChip`, `AppSegmentedControl`, `ProductPicker` (recent chips,
  matches, inline Add / Restore), `ListHeader`, `RecordRow` (+ `NeedsReviewMark`), `AppListRow`, `HeroNumber`
  (sign + icon), `StatTile` / `StatPanel`, `MonthSwitcher` (+ closed state), `AppBanner`, `EmptyState`,
  `showUndoSnackBar` (auto-hides, Undo), `showConfirmDialog` (adaptive), `AppBottomBar` (centre "+"), `AppHaptics`.
  52 new ARB keys (uz/ru/en) with descriptions — the real copy Phases 5–7 reuse.
- Debug-only catalog `/dev/catalog` (`--dart-define=SOTUV_CATALOG=true`, never registered in release) with
  app-wide theme / language / 1.3× toggles (`devAppearance`), plus a quick-add layout sheet, dialog and snackbar.
- Placeholder Home and the startup error screen restyled with tokens.
- Verification tooling: `test/flutter_test_config.dart` loads the bundled fonts; goldens; SDK `integration_test` +
  `tool/sim_tour.sh` (simulator screenshot at each `SHOT:` line + screen recording).

**Verified**
- Quality gate: format clean, analyze 0 issues, **267 tests green** (+1 perf skipped). `lib/design_system` 87.7 %
  lines; domain 98.0 %, core 98.4 % unchanged.
- Tests: contrast of every token pair (light + dark, AA); themes carry tokens + font; iOS no-splash / Android ripple +
  predictive back; tabular money styles; **slop pre-flight automated** (no `Color(0x…)`, `Colors.`, font sizes,
  weights, `TextStyle(`, radii, numeric paddings/sizes or emoji outside `lib/design_system/`); money typing (grouping,
  decimals, UZS, leading zeros, cap, caret, backspace over a separator); stepper (steps, bounds, typing, revert);
  buttons (disabled, loading, ≥ 48); segmented semantics; bottom bar; picker (recent / matches / add / restore);
  month switcher; hero sign + icon + spoken "loss"; review mark; undo snackbar (Undo + auto-hide); confirm dialog on
  iOS and Android; sheet footer above a 300 px keyboard; reduce-motion; text limits; search clear; haptics.
- Goldens (12): controls / fields / data / lists × uz light, uz dark (390 wide), ru light 1.3× (360 wide). Found and
  fixed from them: record rows squeezed the title at 1.3× (amount now shares the title line, details get full
  width); a banner action split words mid-word (action moved under the message); quantity + price clipped the amount
  at 1.3× (`FieldPair` stacks them); list-row values left a gap before the chevron.
- **Simulator (iPhone 17 Pro Max, debug):** full catalog tour, 52 screenshots + recording: uz light, uz dark, ru dark
  1.3×, ru light 1.3×; quick-add layout sheet (search, live "1 500 000" grouping, Save), undo snackbar, native
  Cupertino alert. Theme switch: 200 ms colour lerp, no wrong-theme flash. Sheet close and later opens slide
  smoothly (~5 frames). Found and fixed: Russian dialog title had a capitalized month mid-sentence (now
  "Ноябрь 2026: открыть для изменений?").

**Not verified / waiting**
- **Software keyboard not shown on the simulator** ("Connect Hardware Keyboard" is on): the keyboard-up layout is
  covered by the widget test only. Real keyboard in/out check comes with the real quick add (Phase 5) — on a device
  or with ⇧⌘K off.
- First sheet open in the debug build dropped its slide-in frames (first build + text input); re-measure in
  profile/release (11.3).
- Platform date picker styling (Cupertino override) not exercised yet — first used in Phase 5.
- Android look/behaviour (ripple, predictive back, Material alert) only in widget tests → Phase 11.1.
- Owner: a look at the proposal page (non-blocking); Uzbek wording of the new strings (e.g. "Bekor qilish" for both
  Undo and Cancel) → owner review 11.6.

---

## Phase 3 — Database (Drift) (2026-12-07)

**Done**
- Schema v1 (`lib/data/db/tables.dart`): products, purchases, sales, debt_payments, sale_returns, stock_adjustments,
  expense_categories (6 seeded defaults by `systemKey`), expenses, app_settings (one row, seeded UZS / soʻm).
  Money = int minor units, dates = `yyyymmdd`, months = `yyyymm`, timestamps = UTC epoch **ms**, enums by name.
  CHECKs: qty > 0, prices ≥ 0, amounts > 0, delta ≠ 0, enum values, min_stock ≥ 0, one settings row, category key or
  name; UNIQUE `name_key`; indexes on dates / product_id / sale_id; FKs on, **no cascades**.
- `AppDatabase`: lazy file DB on a background isolate, opened at startup (`ensureOpen`), rollback journal (no WAL).
  A file from a newer app version throws `DatabaseTooNewException` before anything is written → `StartupErrorApp`
  (uz/ru/en strings) says "update the app"; any other open failure shows a generic screen. The file is never deleted.
- Schema snapshot `drift_schemas/app_database/drift_schema_v1.json` + generated test helpers; `build.yaml` config.
- Domain: `Book` (whole-shop snapshot, `copyWith` shares unchanged lists), drafts for every record, repository
  interfaces, `write_rules.dart` (`WriteRejection` enum + validators + text cleaning + `WriteContext` lock checks).
- Drift repositories (they are the DAOs): products, purchases, sales (+ paid now), returns, adjustments, debt payments
  (single + lump sum), expenses + categories, settings (incl. reopen/close month), book. Each write = one
  transaction that re-checks the rules; delete → returns what was removed; undo → original ids, idempotent.
- `DriftBookRepository.watchBook()`: one shared pipeline for all listeners, late listeners get the latest snapshot,
  re-reads only tables a commit touched, publishes only when no commit arrived mid-read (never splits a commit).
- DI registers the database and all repositories; `db_smoke_check.dart` removed.
- Dev tools: synthetic seeder (300 products, 40 customers, documented mix) + simulator benchmark
  (`--dart-define=SOTUV_BENCH=50000`) + host perf test (`--tags perf`, skipped by default via `dart_test.yaml`).
- Decisions #33 recorded in spec §4.7.13 + §13 + changelog and `PLAN.md` §3–§6, §9, §10. `drift` pinned to 2.34.0
  (only `drift_dev` 2.34.0 resolves with the SDK's test pins, and its schema tools don't compile against 2.34.1+).
  `build_runner build -d` → `build_runner build` (the flag is gone) in CLAUDE.md / README / PLAN.

**Verified**
- Quality gate: format clean, analyze 0 issues, **171 tests green** (+1 perf test skipped by default).
- Coverage: `lib/domain` **98.0 %**, `lib/core` 98.4 %, `lib/data/repositories` **99.9 %** lines.
- Tests cover: new DB equals the v1 snapshot; seeds; FKs on; every CHECK; parent-with-children delete refused; newer
  file refused and left intact (also through the background isolate); name uniqueness (case, ʻʼ'`, spaces, ё);
  archive/restore; delete only without history + undo; month lock incl. grace day 5/6, reopen/close, move in/out of a
  closed month, undo across midnight; paid now bounds; owed needs customer; due date rules; sale qty ≥ returned;
  sale date ≤ earliest return/payment; owed→paid keeps payments; sale delete takes returns + payments, undo restores
  all with ids; delete refused when a linked record is in a closed month; return limits; payment rules; lump sum
  oldest-first, capped, apostrophe-insensitive customer, ignores later sales; expenses + categories incl. last-active
  rule; settings stream; watchBook (shared, partial re-read, late listener, restart, burst, never splits a commit,
  dispose); end-to-end records → ledger → month summary → debts with exact numbers.
- **Simulator (iPhone 17 Pro Max, debug build, 49 992 mixed records):** ledger 41–82 ms ✓ (< 100 ms target), month
  summary 2–4 ms, debts 2–5 ms, full read 237–590 ms, save → new snapshot 186 ms. DB file 3.5 MB.
- **Simulator, real app:** DB created in `Library/Application Support/sotuv_daftari.sqlite` at startup
  (`user_version` 1, journal `delete`, 6 categories, settings row); Home shows as before. With `user_version` set
  to 99: "update the app" screen (uz), log `DatabaseTooNewException`, file hash and version unchanged; restored to 1 →
  normal start. Ru texts of the error screen checked by widget test.
- Found and fixed while verifying: the seeder first produced purchases only (benchmark re-run on real mixed data);
  `FlutterError.reportError` crashed on drift's async stack before the error screen showed; the isolate wraps the
  too-new error (now unwrapped); closing a listener could deadlock (fixed, tested).

**Not verified / waiting**
- Release-mode timings (simulator runs debug only) → Phase 11.3; Android (Drift via build hooks) → Phase 11.1.
- Migration step tests start with schema v2 (nothing to migrate yet).
- Error screen dark mode / text scale not checked (temporary theme; restyled in Phase 4).

---

## Phase 2 — Domain core (2026-12-07)

**Done**
- `core/money/`: `Money` (int minor units, scale 2), `int_math` (`divRound`, `mulDivRound` with BigInt fallback),
  `MoneyFormatter` (integer-only, locale grouping/decimal from `intl` symbols, symbol after number, `−` minus),
  `parseMoneyInput` / `parseQuantityInput` + `InputLimits`.
- `core/date/`: `CalendarDate` (`yyyymmdd` key, UTC day arithmetic), `YearMonth` (`yyyymm`, first/last day).
  `core/text/name_key.dart`: display normalization + `nameKey` (case, Uzbek apostrophes, `ё`→`е`).
  `formatMonthTitle` now takes a `YearMonth`.
- `domain/entities/`: Product, Purchase (`isOpeningStock`), Sale (`PaymentStatus`), SaleReturn, StockAdjustment
  (`AdjustmentReason`), DebtPayment, Expense + ExpenseCategory (`ExpenseCategoryKey`), AppSettings (`reopenedMonth`),
  `AppCurrency` (8 currencies, decimals rules, default symbols uz/ru).
- `domain/ledger/ledger.dart`: chronological replay (inflow → outflow → same-day returns, ties by `createdAt`),
  moving average, sale cost + needs-review, return restored cost, adjustment loss/gain, stock as of any date, totals.
- `domain/reports/`: `summarizeMonth` (sales net of returns, cost of sold, net losses, profit, expenses, net profit,
  bought excl. opening stock, stock left as of month end / today, needs-review count); `debts.dart` (status, overdue,
  overpaid, oldest-first order, customer grouping, lump-sum allocation with cap, paid-now check).
- `domain/rules/`: month lock (5-day grace, reopened month, selectable record dates), sale/return rules.
- Decisions #32 recorded in spec §4.7.12 + §13 + changelog and `PLAN.md` §3/§5.

**Verified**
- Quality gate: format clean, analyze 0 issues, **96 tests green**.
- Coverage (`flutter test --coverage`): `lib/domain` **97.6 %**, `lib/core` **98.4 %** lines.
- `grep double lib/domain lib/core` → none.
- Edge cases covered by tests: average over purchases; 3-for-10 000 rounding → exact 0; same-date order; oversell
  (known avg / never bought / flag clears after an earlier purchase); purchase into negative stock; edit/delete/move a
  past purchase; full/partial/same-day/later-month/over-cap/orphan returns; adjustments ± incl. zero stock and no cost;
  31 Dec → 1 Jan, 29 Feb, carry-over; opening stock excluded from "bought"; owed + partial + lump-sum + return →
  overpaid; lock on day 5/6 incl. year change and reopen; zero prices; values ≈ 10^18 without overflow.

**Not verified / waiting**
- 50k-record performance is measured in Phase 3.5 (with the real DB).
- Russian month name capitalization relies on `capitalizeFirst` (tested); Uzbek wording review is owner-only (11.6).

---

## Phase 1 — Project setup & foundations (2026-12-07)

**Done**
- `git init` on `main`; `.gitignore` + signing keys/env files. Generated code (l10n, later Drift) is committed.
- IDs `com.altzet.sotuvdaftari` (iOS app + RunnerTests, Android `namespace`/`applicationId`; `MainActivity.kt` moved
  to `com/altzet/sotuvdaftari/`). Version `1.0.0+1`.
- Display name "Sotuv daftari": iOS `CFBundleDisplayName`/`CFBundleName`, `CFBundleLocalizations` uz+ru,
  `knownRegions` uz+ru; Android `values/strings.xml` + `android:label="@string/app_name"`.
- iOS 15.0, iPhone only (`TARGETED_DEVICE_FAMILY = 1`), portrait only (`~ipad` keys removed). Android `minSdk = 26`,
  `screenOrientation="portrait"`; `SystemChrome` portrait lock in `bootstrap()`.
- Packages: `flutter_bloc` 9.1.2, `equatable` 3.0.0, `get_it` 9.3.0, `go_router` 18.1.5, `intl` 0.20.2,
  `flutter_localizations`, `drift` **2.34.4** (2.35 conflicts with `drift_dev`'s test/analyzer pins), `path_provider`,
  `path`; dev: `drift_dev` 2.34.0, `build_runner` 2.15.1, `bloc_test` 10.0.1, `mocktail` 1.0.5.
  `sqlite3` resolves to 3.5.2 (bundles SQLite via build hooks). `cupertino_icons` removed (icon family comes in Ph 4).
- Strict `analysis_options.yaml` (strict casts/inference/raw types + ~28 extra lints); counter app + its test deleted.
- Skeleton: `app/` (bootstrap, `di.dart`, `router.dart`, `app.dart`, `locale_resolution.dart`), `core/clock.dart`
  (`SystemClock`, `FixedClock`), `core/format/month_title.dart`, `data/db/database_file.dart` (DB in Application
  Support), temporary `data/db/db_smoke_check.dart` (debug-only, delete in Phase 3), temporary theme, `AppSpacing`
  seed, placeholder Home (app name + current month).
- Localization: `l10n.yaml` (output `lib/l10n/gen`, `format: true`), `app_en/uz/ru.arb`; supported locales uz, ru;
  device language if uz/ru (any script/region), else uz.
- README rewritten.
- Owner rule recorded (2026-12-07): **no Android emulator runs during phases**; one Android pass before release
  (`CLAUDE.md`, `PLAN.md` §2, §3, 11.1, §9, memory).

**Verified**
- Quality gate: `dart format` clean, `flutter analyze` 0 issues, `flutter test` 8/8 green (locale resolution, month
  title uz/ru, App widget in uz / ru / en→uz fallback).
- iPhone 17 Pro Max simulator (debug build): app runs; uz light "Dekabr 2026"; ru dark "Декабрь 2026"; text size
  `accessibility-medium` OK; home screen shows "Sotuv daftari"; built Info.plist: portrait only, device family 1,
  MinimumOSVersion 15.0, bundle `com.altzet.sotuvdaftari`.
- **Drift smoke test on iOS:** `[db-smoke] OK sqlite=3.53.4 rows=1` (file DB in `Library/Application Support`,
  background isolate).
- `intl` data: uz month names stand-alone capitalized ("Dekabr"), ru lower-case ("декабрь") → `capitalizeFirst`;
  thousands separator is NBSP (U+00A0) in both — the money input/formatter in Phase 2 must accept it.

**Not verified / waiting**
- **Android not run** (owner rule) — Drift on Android, label, portrait lock, minSdk build: checked in Phase 11.1.
- Rotation on iOS not tried by hand (Info.plist allows Portrait only + `SystemChrome` lock).
- No `Podfile` (Flutter 3.44 uses Swift Package Manager) — the deployment target is set in the pbxproj only.
- Owner action still open: `flutter doctor --android-licenses`; GitHub repo link (commits are local).

---

## Phase 0 — Preparation (2026-12-06 … 2026-12-07)

**Done**
- Read spec v1.0; copied it into the repo as `docs/SPEC.md` (the repo copy is the one to update from now on).
- Inspected the fresh `flutter create` project: package `sotuv_daftari`; iOS bundle `com.altzet.sotuvDaftari`,
  Android `com.altzet.sotuv_daftari`; iOS target 13.0; Android minSdk 24 (Flutter default); universal iPhone+iPad with
  landscape; not a git repo.
- Resolved current versions of all candidate packages with `flutter pub add --dry-run` (nothing installed).
  Found: `sqlite3_flutter_libs` is EOL (`0.6.0+eol`, README: "no longer does anything"); Drift needs
  `build_runner` (spec forbade it without approval) — both resolved below.
- Owner answers (2026-12-06): bundle ID `com.altzet.sotuvdaftari`; `go_router`; Phase 1–3 packages approved; no CI,
  push directly to `main`, repo link later; iPhone + Android phones only; priority = ship fast and simple, handle
  every edge case.
- Owner delegated all remaining decisions (2026-12-07, spec #31). Decided and recorded in the spec (now **v1.1**):
  Drift + `drift_dev`/`build_runner` dev-only, no `sqlite3_flutter_libs` (#29); release split 1.0 core / 1.1 extras
  (#28); edge-case rules §4.7 (#30); fixed money scale 2; data model changes (`Purchase.isOpeningStock`,
  `Settings.reopenedMonth`; `photoPath`/`pinEnabled` → 1.1); final package set (§8); CSV only; in-app privacy policy;
  non-blocking design proposal.
- Rewrote `PLAN.md` with every decision baked in (no open questions); wrote project `CLAUDE.md`.
- Design skills `mobile-ios-design` (SwiftUI) and `appllama-app-design-skill` (Expo/RN) loaded; their principles are
  applied to Flutter (HIG fidelity, anti-slop, motion, simulator + full-motion verification), not their stack.

**Verified**
- `flutter doctor`: Flutter 3.44.4 stable, Xcode 26.5 OK.
- Simulator "iPhone 17 Pro Max" (`AEFEA9E8-1E5C-4AE5-9A98-BC02242866AB`) exists (shut down).
  Android AVDs: `Pixel_7a`, `Mutolaa_Test_7a`, `Habitwell`, `Habitwell_API37`.

**Not verified / waiting**
- No code or project settings changed yet — on purpose.
- Owner action: `flutter doctor --android-licenses` (Android licenses not accepted).
- `flutter doctor` network check failed for storage.googleapis.com / maven / cocoapods (pub.dev worked) — re-check on
  the first iOS/Android build.
- GitHub repo link not received yet (commits stay local until then).
