# Progress

Plan: [`PLAN.md`](PLAN.md) · Spec: [`docs/SPEC.md`](docs/SPEC.md) (v1.1)

Format: for every phase — **Done**, **Verified** (how), **Not verified / waiting** (what still needs the owner or a device).

## ▶ Next step
**Phase 6 — Home + History + edit/delete with Undo** (`PLAN.md` §7): the real Home dashboard (month switcher, hero
Profit, stat panel, needs-review banner, today's activity) from `BookData` + `summarizeMonth`; History with filters,
search and swipe delete; tap a record → the quick-add sheet prefilled for editing (a separate, non-app-scoped
`QuickAddCubit` instance so the add-draft is kept).

## Status

| Phase | Title | Status |
|---|---|---|
| 0 | Preparation (spec, plan, decisions) | ✅ done 2026-12-07 |
| 1 | Project setup & foundations | ✅ done 2026-12-07 (Android run → Phase 11.1) |
| 2 | Domain core | ✅ done 2026-12-07 |
| 3 | Database (Drift) | ✅ done 2026-12-07 |
| 4 | Design system | ✅ done 2026-12-07 |
| 5 | Shell, Products, Quick add | ✅ done 2026-12-07 |
| 6 | Home + History + edit/undo | ⏭ next |
| 7 | Archive + month lock | ⏳ |
| 8 | Expenses, Owed + reminders, Returns, Adjustments | ⏳ |
| 9 | Backup/restore, CSV | ⏳ |
| 10 | Onboarding, Settings, empty states | ⏳ |
| 11 | QA, accessibility, store assets, release 1.0 | ⏳ |
| 12 | Release 1.1 (Insights, PDF, PIN, chart, photos) | ⏳ |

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
  pick "сум" (Phase 10).
- Archive / More tabs are placeholders; the quick-add "More" link (Expense / Owed payment / Return) comes in Phase 8;
  history rows aren't tappable until edit (Phase 6).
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
