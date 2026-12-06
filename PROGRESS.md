# Progress

Plan: [`PLAN.md`](PLAN.md) · Spec: [`docs/SPEC.md`](docs/SPEC.md) (v1.1)

Format: for every phase — **Done**, **Verified** (how), **Not verified / waiting** (what still needs the owner or a device).

## ▶ Next step
**Phase 3 — Database (Drift)**, starting at task 3.1 tables (`PLAN.md` §7). Remove `db_smoke_check.dart` when the
real database opens at startup.

## Status

| Phase | Title | Status |
|---|---|---|
| 0 | Preparation (spec, plan, decisions) | ✅ done 2026-12-07 |
| 1 | Project setup & foundations | ✅ done 2026-12-07 (Android run → Phase 11.1) |
| 2 | Domain core | ✅ done 2026-12-07 |
| 3 | Database (Drift) | ⏭ next |
| 4 | Design system | ⏳ |
| 5 | Shell, Products, Quick add | ⏳ |
| 6 | Home + History + edit/undo | ⏳ |
| 7 | Archive + month lock | ⏳ |
| 8 | Expenses, Owed + reminders, Returns, Adjustments | ⏳ |
| 9 | Backup/restore, CSV | ⏳ |
| 10 | Onboarding, Settings, empty states | ⏳ |
| 11 | QA, accessibility, store assets, release 1.0 | ⏳ |
| 12 | Release 1.1 (Insights, PDF, PIN, chart, photos) | ⏳ |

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
