# Sotuv daftari — Work Plan

> **Source of truth:** [`docs/SPEC.md`](docs/SPEC.md) (v1.1, 2026-12-07). The spec says **what** to build; this plan
> says **how and in what order**. If they disagree, the spec wins. Every new decision goes into the spec (§13 +
> changelog) first, then here.
>
> **Progress log:** [`PROGRESS.md`](PROGRESS.md) — per phase: Done / Verified / Not verified.
>
> **Language:** talk to the owner in Uzbek (Latin). Code, comments, commits and docs in English.
>
> **Priority (owner):** ship fast, keep the app simple, don't deepen features — but think through every edge case
> and handle it. When in doubt: the simplest behaviour that can't produce wrong numbers or lose data.
>
> **Decision-making (owner, 2026-12-07, spec #31):** the owner delegated decisions. Pick the optimal option yourself,
> record it (spec §13 + changelog, this plan), mention it briefly in the report. Ask the owner only for owner-only
> inputs (§8 of this plan) or irreversible / data-risking choices. **All questions known today are resolved.**

---

## Contents

1. [Current state](#1-current-state)
2. [How every phase is run](#2-how-every-phase-is-run)
3. [Decisions log](#3-decisions-log)
4. [Architecture](#4-architecture)
5. [Technical decisions](#5-technical-decisions)
6. [Packages](#6-packages)
7. [Phases](#7-phases)
8. [Owner-only inputs](#8-owner-only-inputs)
9. [Risks and gotchas](#9-risks-and-gotchas)
10. [Verification toolbox](#10-verification-toolbox)

---

## 1. Current state

| Item | State (2026-12-08) → target |
|---|---|
| Flutter project | Phases 1–10 done, Phase 11 done on my side — waiting for the owner's inputs (skeleton, domain core, Drift database + repositories, design system, shell + products + quick add, Home + History + edit/delete, Archive + month lock, expenses + Owed + reminders + returns + stock corrections, backup / restore + CSV export, first launch + Settings + empty states). Flutter **3.44.4** stable, Dart **3.12.2** |
| Package name | `sotuv_daftari` ✅ |
| Bundle / application ID | iOS `com.altzet.sotuvDaftari`, Android `com.altzet.sotuv_daftari` → **`com.altzet.sotuvdaftari` on both** (Phase 1.2) |
| iOS signing | Team **Abbosjon Mamadaliyev** (`WSHQNQ86XN`, the owner's own account), automatic signing — owner, 2026-12-08. Was another person's team from `flutter create` (its expired agreement blocked device builds). Owner's iPhone over the cable: `flutter run -d 00008120-001C09360A6BC01E --release` |
| iOS deployment target | `13.0` → **15.0** |
| Android minSdk | Flutter default `24` → **26** |
| Devices / orientation | universal iPhone+iPad, landscape → **iPhone only, portrait only** (Android phones, portrait) |
| Git | repo on `main`, pushed directly to `origin` = `github.com/AbbosMamadaliyev/sotuv-daftari`. **No CI** |
| Toolchain | Xcode 26.5 ✅, Android SDK 36.1 ✅, Android licenses **not accepted** (owner: `flutter doctor --android-licenses`) |
| iOS simulator | **iPhone 17 Pro Max** `AEFEA9E8-1E5C-4AE5-9A98-BC02242866AB` — the only one allowed (global rule) |
| Android emulators | `Pixel_7a` (default, API 36), `Mutolaa_Test_7a`, `Habitwell`, `Habitwell_API37` — all 16 KB-page `ps16k` images. The 4 KB-page arm64 images (API 26, API 29 `default`) hang at boot here (emulator 37.2, macOS 26.5, M1 Pro), so Android 8–14 can only be checked on a real phone |
| Android build | AGP 9.1.1, Gradle wrapper **9.8.2** (AGP needs ≥ 9.3.1), compileSdk 37, minSdk 26. Release signing from git-ignored `android/keystore.properties` (template `keystore.properties.example`) |
| Stray folder | `~/StudioProjects/sotuv-daftari` (hyphen, empty) — not ours to delete; ignore |
| Design references | Mobbin MCP available (`mcp__mobbin__search_screens` / `search_flows`). Appllama MCP not connected |
| Design skills | `mobile-ios-design` (SwiftUI) and `appllama-app-design-skill` (Expo/RN): apply their **principles** to Flutter, not their stack |

---

## 2. How every phase is run

1. **Re-read** the spec sections the phase touches (esp. §3 data model, §4 rules incl. **§4.7 edge cases**, §6 UX).
   New question? Decide it yourself (optimal + simplest), record it in spec §13/changelog and here, keep going.
2. **Implement** in small steps. Domain math first, UI last.
3. **Quality gate** — must be clean before anything is called done:
   - `dart format --set-exit-if-changed .`
   - `flutter analyze` → 0 issues
   - `flutter test` → all green (domain coverage ≥ 95 %)
   - generated code up to date (`dart run build_runner build`, `flutter gen-l10n`)
4. **UI phases additionally** (skill rules translated to Flutter):
   - run on the **iPhone 17 Pro Max** simulator only. **No Android emulator runs during phases** (owner,
     2026-12-07) — Android is run and checked once, before release (Phase 11.1);
   - check **light + dark**, **uz + ru**, text scale **1.0 and ≥ 1.3**, a long product name, an empty state;
   - **full-motion pass**: screen-record each flow (`xcrun simctl io … recordVideo`), watch at speed and frame by
     frame — no jank, no wrong-theme flash, no layout jump, keyboard in/out smooth, Save never hidden;
   - **slop pre-flight** (count, don't judge): 1 accent hue · radii only from the scale · 0 emoji in UI ·
     0 decorative gradients · 1 label per intent · 0 ad-hoc colors/sizes outside `lib/design_system/`;
   - empty / loading / error / long-content states exist.
5. **Update `PROGRESS.md`** (Done / Verified / Not verified) — honest, incl. what was *not* checked.
6. **Commit to `main`** (small logical commits, English messages, attribution line from the system reminder) and
   **push** if the remote exists. No branches, no CI.
7. **Report** to the owner in Uzbek: short — done, verified, decisions taken, what needs the owner (if anything).

---

## 3. Decisions log

All resolved. Details live in the spec; this is the index.

| Topic | Decision | Spec |
|---|---|---|
| Bundle ID | `com.altzet.sotuvdaftari` on iOS + Android | #22 |
| Navigation | `go_router` (`StatefulShellRoute` per-tab stacks, `redirect` for onboarding) | #23 |
| Devices | iPhone + Android phones, portrait, no iPad/tablet work | #24 |
| Git / CI | direct to `main`, no CI; repo link later | #25 |
| Release split | **1.0 core**; **1.1** = Insights, PDF, PIN/biometric, compare chart, product photos | #28, §5 |
| DB tooling | Drift + `drift_dev`/`build_runner` (dev-only); no Freezed; no `sqlite3_flutter_libs` (EOL) | #29, §8 |
| Edge cases | same-date order, overselling, opening stock, adjustments, returns, owed (paid-now, lump-sum FIFO), month lock + 5-day grace, deleting, reminders, CSV, currencies | #30, **§4.7** |
| Money scale | fixed scale 2 for all currencies | §4.6 |
| Export | CSV only (UTF-8 BOM, `;`, decimal comma); no `.xlsx`; PDF in 1.1 | §5, §4.7 |
| Privacy policy | in-app text screen + same text hosted (owner's Google Sites page, from `--markdown`) for store URL | §5, #44 |
| Design approval | proposal page shown to owner, **non-blocking** | §7.1 |
| Android checks | no emulator runs during phases; one full Android pass before release (Phase 11.1) — owner, 2026-12-07 | — |
| Data-layer rules | rules re-checked in the write transaction; month lock on every dated record; undo ignores the lock; payments dated ≥ sale, ≤ outstanding; lump sum over sales dated ≤ payment; owed→paid keeps payments; archived products/categories take no new records; text limits 100/1000; newer DB file refused untouched | #33, §4.7.13 |
| Design system | "tidy ledger": paper canvas, ink text, one ink-blue accent, hairlines; Onest (OFL) + Phosphor (MIT) bundled; radii 12/20/pill/8; 4-pt spacing; 120/180 ms motion; native platform behaviour; system numeric keyboard; proposal page shown (non-blocking) | #34, §7.4 |
| Entry form & products | price prefill = chronologically last record; recent chips; name/SKU search; inline add/restore immediate; oversell warning as of the record date; Save → snackbar Undo, "Add another" keeps the sheet; undo of a save = delete; in-memory draft drops stale product/date; calendar date pickers with closed days disabled; profit % = (price − cost) ÷ price | #35, §4.7.14 |
| Home, History, edit/delete | Home: profit caption, "Owed to me" on the current month only, today's records (past month: all, dated), all-time needs-checking banner → filtered History; History: search + type/product/**month**/needs-checking filters (wrapped chips), in-memory; tap → prefilled quick-add sheet with Delete; swipe → delete + Undo (a sale with its payments/returns); closed months untouchable; **UZS shown as whole so'm** (display-only rounding) | #36, **§4.7.15** |
| Archive, month lock | Archive = every past month from the first record (or an earlier reopened month), newest first, cards (status + Profit, Net profit, Sales, Stock left) → Home's dashboard for that month; status line closed / "open until the 5th" / reopened; "Open month" (button + closed-record snackbar) → confirmation naming the month it closes; "Close month" banner, no confirmation; `TodayCubit` refreshes "today" at midnight and on resume | #37, **§4.7.16** |
| Expenses, Owed, reminders, returns, corrections | More = History · Expenses · Owed · Settings; Home's "Owed to me" → Owed; quick-add "Also record" links + edited-sale links; "Correct stock" on the product page; every record opens its own form (one sheet pattern, Undo, drafts kept per run); Owed order + customer page; lump sum prefilled/capped; recount takes counted pieces; one reminder per customer + due date (09:00 day before / on the day), ≤ 60 pending, re-planned from the book; permission asked when a due date is picked, once per run, no pre-prompt | #38, **§4.7.17** |
| Backup, restore, CSV | JSON file with every table + settings (ids kept, derived values rebuilt) via the share sheet, "Last backup" only when sent; restore = picker → whole-file check → preview → safety copy (none → no restore) → one-transaction replace → app restarts on Home with Undo; copy kept on Backup; nudge 30 days (never: after the first entry; else 30+ days and changed since); "Export to Excel" month CSV (summary + rows, exact tiyins, formula guard); paid-now payment sorts after its sale; Android backup = database only, marker in cache | #39, **§4.7.18** |
| Default language | Uzbek by default, the phone's language ignored; Settings → Language (first row) → sheet with each language in its own words + check; saved in the settings, the app switches at once (reminders too); read before the first frame | #40, §11 |
| First launch, Settings, empty states | Shown only for a book not set up (data ⇒ set up, flag written before the first frame); language (+ restore for a new phone) → currency → optional first product + "Opening stock" hint → Start; one-way door (`SetUpGate` + `go_router` redirect); currency sign follows the language when it is the currency's own; Settings rows + currency warning sheet + About + privacy text; empty lists explain + act; long amounts move under the name | #41, **§4.7.19** |
| Release preparation | Icon (ink-blue square, ledger page) from one drawing → iOS set, Android adaptive + monochrome + notification icon, Play icon, feature graphics; launch = canvas colour only; name kept in Russian; Business, 4+/Everyone; "data not collected"; privacy page on GitHub Pages generated from the ARB strings; screenshots composed from simulator shots; Android upload key via git-ignored `keystore.properties`; accessibility audit test | #42, §12 |
| Domain clarifications | inflow into ≤ 0 stock sets avg; no future record dates; stock totals over positive stock; return order/dates; all-time needs-review; one reopened month; paid-now bounds; money display/input; limits (9 999 999 999.99 / 999 999 pcs); `ё`→`е` | #32, §4.7.12 |

---

## 4. Architecture

### 4.1 Folder layout (feature-first)

```
lib/
  main.dart                 # calls bootstrap()
  app/                      # App widget, bootstrap, DI (get_it), router, app-level cubits (settings/locale)
  core/                     # framework-free: Money, CalendarDate, YearMonth, Clock, text normalization
  domain/                   # PURE DART — no Flutter imports
    entities/               # Product, Purchase, Sale, DebtPayment, Expense, ExpenseCategory,
                            # SaleReturn, StockAdjustment, AppSettings (Equatable, immutable)
    ledger/                 # stock ledger + moving-average cost engine (spec §4.2, §4.7)
    reports/                # month summary, debt status, month lock rules
    repositories/           # abstract repository interfaces
  data/
    db/                     # Drift database, tables, converters, row↔entity mappers, dev/ seeder
    repositories/           # Drift implementations of domain/repositories (they are the DAOs)
    backup/                 # backup format v1 (JSON export/import), CSV builder
    platform/               # notifications, file share/pick adapters
  design_system/
    tokens/                 # colors, typography, spacing, radii, motion, borders
    theme/                  # ThemeData + ThemeExtensions (light/dark)
    components/             # shared widgets
    icons/                  # the one icon family, wrapped (AppIcons)
  features/
    shell/  dashboard/  quick_add/  products/  records/  expenses/  owed/
    archive/  export/  settings/  onboarding/
      └─ each: presentation/ (screens, widgets, cubits) [+ domain/ if feature-specific]
  l10n/                     # app_en.arb (template), app_uz.arb, app_ru.arb + generated code
drift_schemas/              # drift_dev schema snapshots (for migration tests)
test/                       # mirrors lib/
tool/                       # dev scripts (seed data generator, checks)
```

### 4.2 Layers and data flow

`Widget → Cubit → Repository (interface in domain/, Drift impl in data/) → SQLite`

- **Cubits** one per screen/feature (`Bloc` only where events help). Immutable `Equatable` states. `bloc_test` + `mocktail`.
- **Read model:** `BookRepository.watchBook()` emits a `Book` — every table read in one transaction (a consistent
  snapshot) — on listen and after every committed write (bursts coalesce into one reload). Screens derive everything
  (ledger, month summary, debts, product stock) from the latest `Book` with the pure domain functions; one app-scoped
  cubit holds the `Book` + its `Ledger` so the ledger is computed once per change, not per screen.
- **Writes:** one repository per aggregate (products, purchases, sales, returns, adjustments, payments, expenses,
  settings). Each method is one transaction that re-checks the rules (`domain/rules/write_rules.dart`) against the
  data inside that transaction and throws `WriteRejected(reason)`; forms run the same rules first for inline messages.
  `delete` returns what it removed; `undoDelete` re-inserts it with the original ids.
- **DI:** `get_it` in `app/di.dart`; widgets get cubits via `BlocProvider`, never `getIt` deep in the tree.
- **Clock** injected wherever "today" matters (month lock, overdue, dashboard, reminders) → deterministic tests.

---

## 5. Technical decisions

| Topic | Decision | Why |
|---|---|---|
| IDs | `INTEGER PRIMARY KEY AUTOINCREMENT` | Simplest; backup restores IDs as-is |
| Money | `Money` value class over `int` minor units, **fixed scale 2**; only `+ − ×int`, compare, parse typed text; no `double` anywhere (incl. formatting) | Spec §4.6; symbol-only currency change never alters numbers |
| Cost engine | `domain/ledger/ledger.dart`. Per product keep `qty` + total stock `value` (int) + last unit cost. Outflow cost = `round_half_away(value × q ÷ qty)` (BigInt fallback for huge operands); oversold part at the last unit cost. Any inflow while qty ≤ 0 → `value = qtyAfter × inflowUnitCost`. Returns restore a cumulative share of the sale cost. End-of-day snapshots per product → stock as of any date (binary search) | Same as moving average, no rounding drift (qty 0 ⇒ value 0) |
| Event order | Per date: inflows (purchase, positive adjustment, return) → outflows (sale, negative adjustment); a return always after its own sale; ties by `createdAt` | Spec §4.7.1 |
| Needs review | Derived: sale processed while stock < its qty | Auto-clears when the missing purchase is added |
| Dates | `CalendarDate` stored as `int yyyymmdd` (indexed); `createdAt/updatedAt` UTC timestamps | Sortable, readable in backups, no TZ bugs |
| Name uniqueness / search | `name_key` column: Unicode lower-case, trimmed, collapsed spaces, Uzbek apostrophes `ʻ ʼ ' \` ‘ ’` unified; UNIQUE index; same key for search | SQLite `NOCASE` folds ASCII only |
| Month lock | Pure function `isLocked(month, today, reopenedMonth)`: locked when today > 5th of next month and month ≠ reopenedMonth | Spec §4.7.7 |
| Drafts | Quick-add draft kept in an app-scoped cubit (survives sheet dismiss, not app kill) | Simple; spec §6.3 |
| Localization | `flutter gen-l10n`; template `app_en.arb`; shipped locales **uz, ru** (en not exposed in 1.0); **Uzbek by default** (the phone's language is not used), switched in Settings → Language | Spec §11, #40 |
| App display name | Platform localized resources (`InfoPlist.strings`, `strings.xml`) + ARB | Never hard-coded in widgets |
| Lint | `flutter_lints` + stricter rules in `analysis_options.yaml` (strict-casts/inference/raw-types, `unawaited_futures`, `avoid_dynamic_calls`, `prefer_const_*`, …) | No extra package |
| Timestamps | `createdAt`/`updatedAt` stored as UTC epoch **milliseconds** (Drift's own `DateTime` keeps whole seconds) | Keeps entry order of records saved in the same second (same-date ties) |
| Foreign keys | Enforced, **no cascades**: a sale's returns/payments are deleted explicitly in the same transaction | A bug can't silently delete children |
| DB open | Lazy file DB on a background isolate, opened at startup (`ensureOpen`); default rollback journal (no WAL); newer schema → `DatabaseTooNewException` → error screen, file untouched | Spec §10, §4.7.13 |
| Backup file | `sotuv-daftari-backup-YYYY-MM-DD.json`: `{format: "sotuv_daftari_backup", schemaVersion, appVersion, exportedAt, moneyScale: 2, currency, tables{…}}` | Versioned, forward-compatible (spec §10) |

---

## 6. Packages

Versions resolved 2026-12-06 with `flutter pub add --dry-run` (Dart 3.12.2). All **approved** (spec §8). Add each
group in the phase that first needs it.

| Release / phase | Package | Version |
|---|---|---|
| 1.0 · Ph 1 | `flutter_bloc` · `equatable` · `get_it` | 9.1.2 · 3.0.0 · 9.3.0 |
| 1.0 · Ph 1 | `go_router` | 18.1.5 |
| 1.0 · Ph 1 | `intl` (SDK-pinned) · `flutter_localizations` (sdk) | 0.20.2 |
| 1.0 · Ph 1 | `drift` · `path_provider` · `path` | **2.34.0 pinned** (`drift_dev` 2.34.0 — the only one compatible with the SDK's test pins — can't build its schema tools against `drift` ≥ 2.34.1) · 2.1.6 · 1.9.1 |
| 1.0 · Ph 1 (dev) | `drift_dev` · `build_runner` · `bloc_test` · `mocktail` | 2.34.0 · 2.15.x · 10.0.1 · 1.0.5 |
| 1.0 · Ph 4 | **Onest** font (OFL, static 400–700 subset, `assets/fonts/onest`) + **Phosphor** 2.1 icon font (MIT, regular + fill, `assets/fonts/phosphor`) — bundled files, no package | — |
| 1.0 · Ph 4 (dev) | `integration_test` (Flutter SDK) — simulator tours via `tool/sim_tour.sh` | sdk |
| 1.0 · Ph 8 | `flutter_local_notifications` · `timezone` · `flutter_timezone` | 23.0.4 · 0.11.2 · 5.1.1 |
| 1.0 · Ph 9 | `share_plus` · `file_picker` · `package_info_plus` | 13.3.1 · 13.5.0 · 10.2.2 |
| 1.1 | `fl_chart` · `pdf` · `printing` · `local_auth` · `flutter_secure_storage` · `image_picker` · `archive` | 1.3.2 · 3.13.1 · 5.15.1 · 3.0.2 · 11.2.0 · 1.2.4 · 4.7.1 |
| ✗ | `sqlite3_flutter_libs` — **do not add** (EOL; `sqlite3` 3.x bundles SQLite via build hooks) | — |

Re-resolve versions when adding (`flutter pub add …`); accept newer compatible patch/minor versions.

---

## 7. Phases

Numbering follows spec §15. Status lives in `PROGRESS.md`.

### Phase 1 — Project setup & foundations ✅
- 1.1 `git init` (branch `main`); review `.gitignore` (add `*.g.dart`? **no** — commit generated Drift/l10n code so a
  fresh clone builds without codegen; ignore `build/`, `.dart_tool/`, keystore files, `coverage/`). First commit.
- 1.2 Bundle/application ID `com.altzet.sotuvdaftari`: iOS `PRODUCT_BUNDLE_IDENTIFIER` (+ RunnerTests), Android
  `namespace` + `applicationId`, move `MainActivity.kt` to `com/altzet/sotuvdaftari/`. Version `1.0.0+1`.
  Display name "Sotuv daftari": iOS `CFBundleDisplayName` + `CFBundleLocalizations` uz, ru; Android
  `values/strings.xml`, `android:label="@string/app_name"`. *Done as:* one name for all languages — per-language
  `InfoPlist.strings` / `values-ru` only if the owner picks a different Russian name at release (spec §13 open #2).
- 1.3 iOS 15.0 (pbxproj all configs; Podfile `platform :ios, '15.0'` once it exists), Android `minSdk = 26`;
  compile/target SDK = Flutter defaults (must satisfy Play's current target-API rule — check at release).
- 1.4 iPhone only (`TARGETED_DEVICE_FAMILY = 1`), iOS portrait only (Info.plist; drop `~ipad` keys), Android
  `android:screenOrientation="portrait"` + `SystemChrome.setPreferredOrientations([portraitUp])`.
- 1.5 Add Phase-1 packages (§6). **Smoke-test Drift on iOS immediately** (open a DB file, insert, read) — proves
  `sqlite3` 3.x build hooks work before anything builds on them. Android: in the pre-release pass (11.1).
- 1.6 Strict `analysis_options.yaml`; delete the counter app + its test.
- 1.7 Folder skeleton (§4.1), `bootstrap()` (binding, DI, orientation lock, runApp), `get_it`, `Clock`.
- 1.8 Localization scaffold: `l10n.yaml` (arb-dir `lib/l10n`, output to `lib/l10n/gen`, no synthetic package),
  `app_en/uz/ru.arb` with a few keys, locale resolution (§5), check `intl` Uzbek data (month names case, NBSP
  thousands separator → capitalize month titles in a helper).
- 1.9 Temporary neutral theme (replaced in Phase 4) + placeholder home showing the localized app name.
- 1.10 README (setup, codegen, run, test).
- **Verify:** quality gate; runs on iPhone 17 Pro Max sim in uz and ru; portrait locked; Drift smoke test passes;
  app name correct on the home screen. (Android run → 11.1.)

### Phase 2 — Domain core (pure Dart, fully unit-tested) ✅
- 2.1 `Money`, `MoneyFormatter` (intl, symbol/position per currency, UZS without decimals, locale grouping),
  input parser (accepts spaces/NBSP/commas as typed).
- 2.2 `CalendarDate`, `YearMonth`, `Clock`, text normalizer (`name_key`).
- 2.3 Entities per spec §3 (incl. `Purchase.isOpeningStock`, `AppSettings.reopenedMonth`).
- 2.4 **Ledger engine** per spec §4.2 + §4.7.1–4.7.5: per product qty/value/avg over time; per sale cost + needs-review;
  per return restored cost; per adjustment loss/gain; stock (qty + value) at any date.
- 2.5 Month summary (spec §4.3): sales, returns, cost of sold, net losses, profit, expenses, net profit, bought
  (**excluding opening stock**), stock left (now / end of month), owed to me (all-time), needs-review count.
- 2.6 Debt engine (§4.7.6): sale total net of returns, paid, outstanding, overpaid, overdue; lump-sum allocation
  oldest-first with cap; paid-now.
- 2.7 Month lock rules (§4.7.7) as pure functions.
- 2.8 Tests (minimum): multiple purchases → avg; rounding splits (3 for 10 000 → 3 333/3 333/3 334, value → 0);
  same-date inflow-before-outflow; oversell (known avg / never bought → 0 + flag; flag clears after purchase);
  purchase into negative stock; edit + delete of a past purchase recompute later sales; returns full/partial,
  same day as sale, in a later month; adjustments ± all reasons; opening stock excluded from "bought";
  month boundaries (31 Dec → 1 Jan, 29 Feb), carry-over; owed + partial + lump-sum + return → overpaid;
  lock with grace day 5/6 and reopen; zero-price purchases; large numbers.
- **Verify:** `flutter test --coverage`, domain ≥ 95 % lines; grep shows no `double` in `lib/domain`, `lib/core`.

### Phase 3 — Database (Drift) ✅
- 3.1 Tables: `products`, `purchases` (+ `is_opening_stock`), `sales`, `debt_payments`, `expenses`,
  `expense_categories` (seeded defaults, localized at display via a `systemKey`, user-renamable), `sale_returns`,
  `stock_adjustments`, `app_settings` (single row, incl. `reopened_month`). `PRAGMA foreign_keys = ON`; CHECKs
  (qty > 0, price ≥ 0, amounts ≥ 0); indexes on `date`, `product_id`, `sale_id`; UNIQUE `name_key`.
  *Done as:* `lib/data/db/tables.dart` + converters (money, `yyyymmdd`, `yyyymm`, UTC ms); extra CHECKs: enum values,
  `quantity_delta ≠ 0`, one settings row, category needs a key or a name; FKs without cascades.
- 3.2 Schema v1 snapshot in `drift_schemas/`, `dart run drift_dev make-migrations`, migration test scaffold.
  *Done as:* `drift_schemas/app_database/drift_schema_v1.json`; helpers in `test/drift/app_database/generated/`;
  `migration_test.dart` checks a new database equals the snapshot. `make-migrations` writes the steps file and
  generated migration tests once v2 exists. Newer file → `DatabaseTooNewException`, untouched.
- 3.3 DAOs + repository impls with `watch()` streams; multi-row writes in transactions (sale + paid-now payment;
  lump-sum allocation; delete sale + payments + returns; undo re-insert with original IDs).
  *Done as:* the Drift repositories are the DAOs (`lib/data/repositories/`); read side = shared live `Book`
  snapshot (§4.2) that re-reads only the tables a commit touched.
- 3.4 Repository rules: product with history → archive only; archived name → "restore" path; lock checks on writes.
  *Done as:* `domain/rules/write_rules.dart`, re-checked inside each transaction (spec §4.7.13).
- 3.5 `tool/seed.dart` (debug): 50k synthetic records → measure ledger recompute + month queries.
  *Done as:* `lib/data/db/dev/synthetic_data.dart` + `lib/app/dev/book_benchmark.dart` (debug,
  `--dart-define=SOTUV_BENCH=50000`, throw-away DB file) — `tool/` scripts can't run on the simulator; host version:
  `flutter test --run-skipped --tags perf`.
- 3.6 Tests on `NativeDatabase.memory()`: DAOs, repositories, constraints, migrations.
- **Verify:** quality gate; full recompute of 50k events < 100 ms on simulator (else isolate + incremental cache).
  *Result (simulator, debug build, 49 992 mixed records):* ledger **41–82 ms** ✓, month summary 2–4 ms, debts 2–5 ms;
  full read 237–590 ms; save → new snapshot **186 ms** (only `sales` re-read). Re-measure in release in 11.3; if
  save → refreshed Home is slow at realistic sizes, move read + ledger to a worker isolate.

### Phase 4 — Design system ✅
- 4.1 **Research** via Mobbin MCP: quick-entry sheets, money keypads, finance/ledger dashboards, product lists, month
  switchers, empty states. Extract patterns, not pixels.
- 4.2 **Decide & show** (proposal Artifact page, non-blocking): "tidy ledger" direction (spec §7.4) — palette light/dark
  with AA contrast numbers, font (must cover Latin + Cyrillic + `ʻ` U+02BB + tabular figures, OFL, bundled; candidates
  Inter, Onest, Manrope, IBM Plex Sans — verify glyphs with fontTools), icon family (one; e.g. Phosphor or Lucide —
  pick the one matching the font's stroke), radius rule, spacing, app-icon concept, mockups of Home, Quick add,
  Products. Record choices in spec §13. Send the link to the owner and continue.
- 4.3 Tokens as `ThemeExtension`s: semantic colors, typography (`FontFeature.tabularFigures()` for money, hero
  number style), spacing (4/8), radii (one stated rule), borders/elevation, motion (≤ 200 ms, honours
  `MediaQuery.disableAnimations`), `AppIcons`.
- 4.4 `ThemeData` light/dark built only from tokens (no default Material 3 look). Platform **behaviour** stays
  native: iOS edge-swipe back + Cupertino page transitions + bouncing scroll; Android predictive back; adaptive
  switch; platform date picker; light haptics on save/undo.
- 4.5 Components with all states (default, pressed, focused, disabled, error, loading, empty): buttons
  (primary/secondary/text/destructive), sheet scaffold (Save pinned above keyboard), money input (live
  `1 500 000`, numeric keypad), quantity stepper (≥ 48 dp), product chip, product picker (auto-focus search, recent
  chips, inline "Add 'xyz'" / "Restore 'xyz'"), record row (+ needs-review mark), stat tile, hero number (sign +
  icon, not colour only), month switcher (+ "Month closed" state), banner, empty state, undo snackbar, dialog,
  list header, bottom bar with centre "+", segmented control.
- 4.6 Debug-only component catalog route + golden tests (light/dark, text scale 1.3).
- **Verify:** catalog on simulator (light/dark, uz/ru, 1.3×), goldens, slop pre-flight.
- *Done as:* proposal page https://claude.ai/artifact/H6bh9mnCEPxNVHo8oBiqUv (Mobbin patterns: YNAB/Monarch entry
  sheets, Buddy/Quicken month switchers, Mercury/Origin dated lists, Shopify "Search or add"). Tokens in
  `lib/design_system/tokens/` (`AppColors`, `AppTypography` as `ThemeExtension`s; `AppSpacing`, `AppRadii`,
  `AppSizes`, `AppMotion`), `AppIcons`, `AppTheme`, `context.colors` / `context.type`; components in
  `lib/design_system/components/` (one import: `design_system.dart`). Extra component: `FieldPair` (quantity + price,
  stacks when narrow). Catalog: `/dev/catalog` (debug only, `--dart-define=SOTUV_CATALOG=true`), app-wide theme /
  language / 1.3× toggles through `devAppearance`. Goldens: 4 groups × (uz light, uz dark 390 wide; ru light 1.3×
  360 wide). Slop pre-flight automated in `test/design_system/tokens_test.dart` (no colours / font sizes / radii /
  numeric paddings / emoji outside the design system; AA contrast of every token pair).

### Phase 5 — Shell, Products, Quick add (Bought / Sold) ✅
- 5.1 Shell: bottom bar `Home · Products · + · Archive · More`; per-tab stacks; "+" opens quick add from anywhere.
- 5.2 Products: list (stock, avg cost, selling price hint = last sale price, margin % with a plain label), search
  (`name_key`), low-stock highlight (`minStock`), archived filter; detail (history: purchases, sales, returns,
  adjustments); add/edit (name, sku, minStock); archive/restore.
- 5.3 **Quick add** per spec §6.2: Sold | Bought toggle; Product → Quantity → Price → Date ("Today") → Save;
  recent/frequent chips; inline new product / restore archived; qty default 1; price prefill (last sale / last
  purchase price); "More": note, channel (suggestions from history), owed + customer (suggestions) + due date +
  "Paid now" (Sold), supplier + "Opening stock" (Bought); oversell inline warning (never blocking); Save above
  keyboard; snackbar with Undo; "Add another" keeps the sheet open with product cleared; draft kept on dismiss;
  locked-month dates disabled. Small "More" link → Expense / Owed payment / Return (wired in Phase 8).
- 5.4 Widget tests: typical sale in **≤ 3 taps** on one screen; inline new product; undo; oversell warning.
- 5.5 Ask the owner to try the entry flow on a real device (owner-only, non-blocking).
- **Verify:** full-motion recordings (sell, buy, new product) on iOS; keyboard; light/dark; 1.3×; uz/ru.
- *Done as:* read model `lib/app/book/book_cubit.dart` (`BookData` = book + ledger + `CatalogIndex` + settings,
  computed once per snapshot); pure lookups in `lib/domain/catalog/` (`CatalogIndex`: last prices, recent products,
  search, suggestions, margin, low stock; `productHistory`). Shell = `StatefulShellRoute.indexedStack`
  (`features/shell`), sheets on the root navigator (above the bar). Quick add = app-scoped `QuickAddCubit` (draft) +
  `QuickAddSheet`; products = `ProductsScreen`, `ProductDetailScreen`, `ProductFormSheet` (+ cubits). New DS pieces:
  `PickedProductField`, `ProductRow`, `LowStockMark`, `AppSwitchRow`, `ScreenHeader`, `AppButtonBar`,
  `showAppDatePicker` (+ date-picker theme); `MoneyField` always shows the currency. Rules: spec §4.7.14 (#35).
  Archive / More tabs are placeholders until Phases 7–10; the quick-add "More" link comes with Phase 8.
  Tour: `integration_test/quick_add_tour_test.dart` (fresh install; see §10 for the software keyboard).

### Phase 6 — Home + History + edit/delete with Undo ✅
- 6.1 Home: month switcher; hero **Profit**; Sales, Bought, Expenses, Net profit, Stock left (qty + value), Owed to
  me; "Bought" + "Stock left" beside Profit so the difference is obvious; needs-review banner; stale-backup nudge
  (Phase 9 hook); today's activity with tap-to-edit.
- 6.2 History: chronological, filters (type, product, ~~date range~~ month), search, swipe actions, ~~lazy paging~~
  in-memory filtering with lazily built rows.
- 6.3 Tap a record → same sheet prefilled → Save; swipe delete → Undo (sale deletes its payments/returns too; undo
  restores all with original IDs). Locked-month records are read-only.
- **Verify:** on-screen numbers equal domain results for a fixed seed; recordings; empty states.
- *Done as:* pure `lib/domain/records/record_feed.dart` (`RecordFeed` = every record as a `RecordEntry`, newest
  first, built lazily once per snapshot via `BookData.records`; `RecordFilter` + `filterRecords`). Shared UI in
  `lib/features/records/presentation/`: `RecordSliverList` (date headers, swipe-to-delete, hidden-until-next-snapshot
  rows, screen-reader Delete action), `describeRecord` (title/subtitle/amount per type), `RecordActions` (delete + undo
  for all six types, app-scoped), `HistoryScreen` + `HistoryCubit` (routes `/history` and `/more/history`, query
  `month=yyyymm` / `review=1`). Home = `features/dashboard` (`HomeCubit` keeps only a picked past month). Editing =
  `QuickAddCubit(editing: EditSale/EditPurchase)` in a sheet-scoped cubit (`openEditSheet`), with min quantity,
  latest date, own-pieces stock and `undo` → `UndoResult`. Product detail reuses `RecordSliverList`
  (`product_history.dart` removed). `MoneyFormatter(wholeUnits:)` for UZS. Rules: spec §4.7.15 (#36).
  Tests: `test/features/dashboard/home_flow_test.dart`, `test/features/records/history_flow_test.dart`,
  `test/features/quick_add/quick_add_edit_test.dart`, `test/features/records/record_actions_test.dart`,
  `test/domain/records/record_feed_test.dart` (shared seed: `test/features/record_flow_utils.dart`).
  Tour: `integration_test/home_history_tour_test.dart` (fresh install; seeds last month through an adjustable clock).

### Phase 7 — Archive + month lock ✅
- 7.1 Archive: past-month cards (Sales, Profit, Net profit, Stock left) → read-only month dashboard + record list.
- 7.2 Lock per §4.7.7: "Month closed" state; reopen with confirmation (warns later months may change); banner
  "Month open — Close" on the reopened month; only one reopened month.
- **Verify:** lock boundaries via injected clock (5th vs 6th), reopen/close flows recorded.
- *Done as:* pure `monthLockStatus` / `lastOpenDay` (`domain/rules/month_lock.dart`) and `archiveMonths` /
  `earliestMonth` (`domain/reports/archive.dart`); `BookData.summaryOf` caches past-month summaries per snapshot.
  Home's dashboard moved into `features/dashboard/presentation/month_dashboard.dart` (`MonthDashboard`: lock
  control, banners, hero, panel, records; `home:` switches today's records + all-time "needs checking") and is reused
  by `features/archive` (`ArchiveScreen` = `MonthCard` list, `ArchiveMonthScreen` at `/archive/:yyyymm`, History at
  `/archive/history`). Lock actions in `month_lock_actions.dart` (status line, `reopenMonth` with confirmation,
  `closeReopenedMonth`); the closed-record snackbar offers "Open month". New DS pieces: `MonthCard`, `MonthTitle`,
  `MonthStatusLine`, `MonthSwitcher.status`, snackbar action. App-scoped `TodayCubit` (`lib/app/today/`): midnight
  timer + `AppLifecycleListener.onResume`; Home, the Archive and record lists watch it. `PlaceholderScreen` removed.
  Rules: spec §4.7.16 (#37). Tests: `test/features/archive/archive_flow_test.dart`, `test/app/today_cubit_test.dart`,
  `test/app/book_data_test.dart`, `test/domain/reports/archive_test.dart`, lock status in
  `test/domain/rules/month_lock_test.dart`. Tour: `integration_test/archive_tour_test.dart`.

### Phase 8 — Expenses, Owed + reminders, Returns, Adjustments ✅
- 8.1 Expenses list + add/edit/delete (Undo); categories editable (defaults: delivery, packaging, ads, marketplace
  fee, rent, other).
- 8.2 Owed: grouped by customer (`name_key`-style normalization), amount, since when, due date, overdue highlight;
  per-sale payment; customer lump-sum payment (oldest first, capped); mark fully paid.
- 8.3 Reminders per §4.7.9: `flutter_local_notifications` + `timezone` + `flutter_timezone`; permission asked only
  when the first due date is set, with a plain explanation; app works if denied; Android inexact schedule (no
  exact-alarm permission), `POST_NOTIFICATIONS` contextual; Settings toggle.
- 8.4 Returns from a sale (qty ≤ sold − returned), dated in an open month.
- 8.5 Stock adjustments from product detail (reasons per spec; hint: "already had goods? use Bought → Opening stock").
- **Verify:** notification fires on simulator with a near-future test time (debug hook); denial path; recordings.
- *Done as:* pure `owedCustomers` / `customerDebt` (`domain/reports/owed.dart`) and `planReminders`
  (`domain/reports/reminders.dart`); `BookData.debtsOf(today)` cached per snapshot; `DebtPaymentRepository.update`.
  Shared form layer in `features/records/presentation/record_form.dart` (`FormStatus`, `RecordFormWrites` mixin,
  `FormOutcome` + `showFormOutcome` snackbar with Undo, `pickRecordDate`, `FormDrafts`, `moneyInputText`) and
  `record_form_sheet.dart` (`showFormSheet<C, S>` provides the cubit by its own type, keeps the draft, shows the
  outcome; `SheetTitle`, `FormProblemBanner`, `RecordDateRow`, `FormFooter`). Features: `features/expenses`
  (`ExpensesScreen` `/more/expenses`, `ExpenseSheet`, `ExpenseCategoriesScreen` `/more/expenses/categories`),
  `features/owed` (`OwedScreen` at `/owed` and `/more/owed`, `CustomerDebtScreen` `…/customer?key=`, `PaymentSheet`,
  `LumpSumSheet`, customer picker), `features/returns` (`ReturnSheet`, sale picker), `features/products`
  (`AdjustmentSheet`), `features/settings` (`SettingsScreen` `/more/settings`: reminders switch + blocked banner).
  `openRecord` opens every record type; quick add has the `OtherRecord` links and the reminder caption under the
  due date. Reminders: `data/platform/reminder_scheduler.dart` (interface) + `local_notification_scheduler.dart`
  (`flutter_local_notifications`; diffs the pending set, time-zone change → reschedule all, Android inexact,
  launcher icon for now), `app/reminders/reminder_sync.dart` (plans from the book in the app language, serialized,
  past times dropped, permission once per run; `--dart-define=SOTUV_REMINDERS_SOON=true` = all within a minute)
  + `ReminderSyncScope` (book / day / language changes); "asked before" = a marker file on the phone (moved to the
  cache folder in Phase 9; `ReminderScheduler.hasAsked`), so "off" is shown only after the app asked; a permission change reschedules
  everything (iOS drops what was scheduled before it was allowed). Android: `compileSdk 37`, AGP 9.1.1, core-library
  desugaring, `POST_NOTIFICATIONS` + boot receivers (first built in 11.1). iOS: `UNUserNotificationCenter` delegate.
  DS: `RecordRow.warning` + `WarningMark`, `FieldError`, `AmountLine` (quick add uses them too); `AppButtonBar`
  stacks when a label wouldn't fit on one line; catalog + goldens. `AppFormat.owedSince` ("since today" / a date).
  Rules: spec §4.7.17 (#38). Tests: `test/features/expenses/expenses_flow_test.dart`,
  `test/features/owed/owed_flow_test.dart`, `test/features/returns/return_flow_test.dart`,
  `test/features/products/adjustment_flow_test.dart`, `test/app/reminders_flow_test.dart` (fake scheduler:
  `test/app/fake_reminder_scheduler.dart`), `test/features/records/record_form_test.dart`,
  `test/domain/reports/owed_test.dart`, `test/domain/reports/reminders_test.dart`, payment edit in
  `test/data/repositories/sale_return_payment_test.dart`. Tour: `integration_test/debts_expenses_tour_test.dart`
  (`SOTUV_REMINDERS_SOON=true`; `SOTUV_TOUR_DENY=true` = the denial path only; the system alert is clicked by
  `tool/sim_tap_alert.sh` + `tool/sim_click.swift`).

### Phase 9 — Backup / restore, CSV ✅
- 9.1 Export backup JSON (§5) via share sheet; update `lastBackupAt`.
- 9.2 Restore: `file_picker` → validate format + version → preview (counts, date range) → confirm → safety copy of
  current DB file → transactional replace → reschedule reminders. Never partial.
- 9.3 Stale-backup nudge (30 days) on Home; "Last backup: …" in Settings.
- 9.4 Platform auto-backup: Android `dataExtractionRules` + `fullBackupContent` (DB in, cache out); iOS DB in
  Application Support/Documents (backed up). Older restored DBs go through migrations. The `notifications_asked`
  marker is per phone: keep it out of every phone backup (Phase 8).
- 9.5 CSV export of a month per §4.7.10 via share sheet.
- 9.6 Tests: export → import round-trip equality; newer-version file rejected with a clear message; corrupted file
  rejected without touching data.
- *Done as:* format in `data/backup/backup_format.dart` (`Backup`, `encodeBackup` / `decodeBackup`: strict whole-file
  check → `BackupException(notBackup | tooNew | damaged)`, 64 MB cap, BOM tolerated, names re-normalized, links and
  limits checked); `data/backup/backup_store.dart` (`DriftBackupStore.read` / `replace`: one transaction, children
  first, batch insert with ids, settings row); `data/backup/month_csv.dart` (`buildMonthCsv` + `MonthCsvLabels`);
  pure `backupNudge` / `BookActivity` (`domain/reports/backup_nudge.dart`; `BookData.activity` lazy per snapshot).
  Platform: `data/platform/device_files.dart` (`DeviceFiles`: share via `share_plus` — only `success` counts — pick
  via `file_picker` `pickFile()`, the safety copy `restore_safety_copy.json` in Application Support written tmp →
  rename, app version via `package_info_plus`); `core/background.dart` (`IsolateWork` in the app, `InlineWork` in
  widget tests). `app/backup/backup_controller.dart` (export → share → `markBackedUp`; pick → decode in the
  background; restore = busy guard → safety copy of a non-empty book → replace → `onRestored`). `App` restarts the
  session after a restore (new `GoRouter`, `MaterialApp.router` keyed by the session, `FormDrafts.clear`,
  `QuickAddCubit.discardDraft`) and shows the Undo snackbar (none for an Undo's own restore). Features:
  `features/backup` (`BackupScreen` `/more/settings/backup`, `BackupCubit`, `RestorePreviewSheet` — not
  dismissible, `saveBackup` for the Home nudge), `features/export` (`ExportScreen` `/more/export`); Settings' first
  row "Backup"; More gets "Export to Excel"; Home's nudge banner in `MonthDashboard`. `AppFormat.dateTime`,
  `showAppSheet(dismissible:)`, `AppIcons.restore`. `compareNewestFirst` breaks entry-time ties by kind (a paid-now
  payment after its sale). Android: `res/xml/backup_rules.xml` + `data_extraction_rules.xml` (database + journal
  only), manifest `allowBackup` / `fullBackupContent` / `dataExtractionRules`; the reminder marker moved to
  `getApplicationCacheDirectory()`. 46 ARB keys. Rules: spec §4.7.18 (#39). Tests:
  `test/data/backup/backup_format_test.dart`, `backup_store_test.dart`, `month_csv_test.dart`,
  `test/domain/reports/backup_nudge_test.dart`, `test/features/backup/backup_flow_test.dart`,
  `test/features/export/export_flow_test.dart` (fake files: `test/app/fake_device_files.dart`), a tie case in
  `test/domain/records/record_feed_test.dart`. Tour: `integration_test/backup_tour_test.dart` — the real share sheet,
  Files "Save" and file picker, tapped by `tool/sim_tap.sh` at `TAP_AT:` lines.

### Phase 10 — Onboarding, Settings, empty states ✅
- 10.1 Onboarding ≤ 3 screens: language → currency (list §4.7.11, default UZS) → optional first product (with
  "Opening stock" hint). One-way door (`go_router` redirect; back can't return). The first screen also offers
  "Restore from a backup" (a new phone): the Phase 9 restore flow; a restored book skips the rest (it counts as set
  up).
- 10.2 Settings: currency (warning: symbol only, no conversion), language (✅ done early, #40), backup/restore,
  expense categories, reminders, about (`package_info_plus` version), privacy policy (in-app text).
- 10.3 Empty-state audit on every screen; long-text audit (uz/ru).
- *Done as:* `app/onboarding/set_up_gate.dart` — `SetUpGate` (one-way, a `ValueNotifier` inside so `provider`
  accepts it) and `resolveSetUp` (flag, else a non-empty book writes the flag; `Book.isEmpty`); `bootstrap` reads
  it before `runApp` (a failed read → set up; the benchmark → set up); `App(setUp:)` required, opens the gate on
  `onboardingDone` and after a restore (the new router starts on Home). Router: `/welcome` → `currency` →
  `product` (nested: back steps through), `refreshListenable` + `redirect` (catalog exempt in debug). Features:
  `features/onboarding` (`OnboardingPage` layout with the action pinned above the keyboard, `WelcomeScreen` with
  `BackupCubit` + `showRestorePreview`, `CurrencyStepScreen`, `FirstProductScreen` + `FirstProductCubit` — the
  product saved once even when Start is retried). Settings: `app_choices.dart` (`LanguageChoices`,
  `CurrencyChoices`, `saveLanguage`, `saveCurrency` — shared with onboarding), currency sheet with the warning,
  routes `/more/settings/categories` (the existing categories screen), `about`, `privacy`; `AboutScreen` (version
  via `DeviceFiles.appVersion`, `displayVersion`, `showLicensePage`), `PrivacyScreen`. `DriftSettingsRepository
  .setLanguage` rewrites the sign when it is the currency's own. Design system: `AppChoiceRow.value` (a sign
  before the check, aligned); `RecordRow` amount / detail move under the text when wider than 3/5 of it
  (`_SharedLine`). History's empty state got its message and "Add a record". 39 ARB keys. Tests:
  `test/app/set_up_gate_test.dart`, `test/features/onboarding/` (flow + cubit), `test/features/settings/
  settings_flow_test.dart`, the sign rule in `expense_settings_test.dart`, `test/features/audit/
  screens_audit_test.dart` (every route, empty and long, uz/ru, 320 × 568 and 360 × 640 at 1.3×, sheets too);
  `pumpTestApp(setUp:)` (default true). Tour: `integration_test/onboarding_tour_test.dart` (fresh install).

### Phase 11 — QA, accessibility, store assets, release 1.0
- 11.1 **Android pass (the only Android emulator run):** `Pixel_7a` + an API 26 low-RAM AVD — every flow, Drift on
  device, app name/label, portrait lock, predictive back, notifications (`POST_NOTIFICATIONS`), auto-backup rules,
  light/dark, uz/ru, font scale 1.3. Small screens via widget tests; owner's real devices.
- 11.2 Accessibility: semantics labels, ≥ 48 dp, AA contrast, text scale ≥ 1.3, VoiceOver/TalkBack pass.
- 11.3 Performance: profile/release builds, cold start, 50k records (`SOTUV_BENCH`), save → refreshed Home, 60 fps
  scrolling.
- 11.4 Store assets: app icon (iOS + Android adaptive/monochrome), screenshots uz/ru, descriptions, Russian store
  name/subtitle (propose), privacy policy page on GitHub Pages, Data safety / App Privacy answers.
- 11.5 Release: Android signing via git-ignored `keystore.properties` (+ `.example`), iOS signing, version, changelog.
- 11.6 Owner reviews all Uzbek strings (owner-only).
- *Done so far (2026-12-08):* icon + launch — `tool/icons/make_icons.py` (Pillow) draws the icon once and writes
  the iOS `AppIcon` PNGs, Android `mipmap-anydpi-v26/ic_launcher.xml` (vector `ic_launcher_foreground`,
  `@color/ic_launcher_background`, `ic_launcher_monochrome`), legacy PNGs, `drawable/ic_notification.xml` (used by
  `LocalNotificationScheduler`, kept by `res/raw/keep.xml`), `store/icon-512.png`, `store/feature-graphic-<lang>.png`;
  iOS `LaunchScreen.storyboard` = the `LaunchBackground` colour asset (light/dark), the template's `LaunchImage`
  removed; Android `launch_background` / `NormalTheme` = `@color/canvas` (+ `values-night`), Android 12+ splash in
  `values(-night)-v31`. Accessibility — `test/features/audit/accessibility_audit_test.dart` (every route + quick add,
  record form, currency sheet; light/dark; Android/iOS tap targets, labels, contrast per fully visible `Text`);
  fixes in `AppBottomBar` (the "+" has a semantics tap), `AppTextField`/`MoneyField` (label on the field, currency in
  the money field's label), quick add (quantity label read once). Store — `store/listing.md` (texts, keywords, form
  answers; limits checked by `test/tool/store_listing_test.dart`), `docs/privacy/index.html` from
  `tool/store/make_privacy_page.py` (synced with the ARB strings by `test/tool/privacy_page_test.dart`;
  `docs/_config.yml` keeps the spec off Pages), screenshots by `integration_test/store_screenshots_test.dart` +
  `tool/store/compose_screenshots.py` → `store/screenshots/{appstore,play}/{uz,ru}/`. Release — Android
  `keystore.properties` signing (debug key without it), `ITSAppUsesNonExemptEncryption` = NO, Gradle wrapper 9.8.2
  (AGP 9.1.1 needs ≥ 9.3.1).
  Android pass (`Pixel_7a`, API 36; `tool/emu_tour.sh`): every tour, notifications + reboot, Auto Backup rules,
  share sheet / picker / restore, back on the first-launch screens, label, icon, themed icon, splash, licenses in
  the release build; app fixes: `AppLoading` (#43), the sheet scrim read as "Close", the Home profit caption read.
  Release builds: AAB, APK, iOS (`--no-codesign`). Left for real phones: Android 8–14 (no emulator image boots
  here), the 50k profile run, VoiceOver / TalkBack by hand. Everything else in 11.4–11.6 waits for the owner (§8).

### Phase 12 — Release 1.1
Insights (best sellers, highest margin, dead stock 30 days, monthly chart) · PDF month report (embedded app font) ·
PIN + biometric lock (hash in secure storage, excluded from backups; lock after 1 min in background) ·
compare-months chart in Archive · product photos (`photoPath` migration, `image_picker`, zip backup via `archive`).

---

## 8. Owner-only inputs

Ask only for these (short, when needed):

| Needed for | What |
|---|---|
| Phase 1 push | GitHub repo link — ✅ received (`origin`, pushed to `main`) |
| Android builds | ~~owner runs `flutter doctor --android-licenses`~~ not needed: the SDK licence is accepted, release builds work (2026-12-09) |
| Phase 5 | try quick add on a real phone (non-blocking) |
| Phase 11 | Uzbek string review (incl. the privacy policy text and `store/listing.md`); the Android upload key (✅ 2026-12-09: created by the assistant at the owner's request, `~/keys/`); App Store Connect / Play Console actions (name reservation, listings, privacy answers, uploads); a contact email for the hosted privacy / support page (✅ 2026-12-09); the Google Sites link for that page (✅ 2026-12-09, `https://sites.google.com/view/sotuv-daftari-privacy/home`, #44) |

---

## 9. Risks and gotchas

| Risk | Mitigation |
|---|---|
| `drift` pinned to 2.34.0 (tooling compatibility) | Revisit when the Flutter SDK's `test` pins allow `drift_dev` ≥ 2.34.6 / 2.35; then upgrade both together and re-run `make-migrations` |
| `sqlite3` 3.x build hooks on iOS/Android | iOS smoke-tested in Phase 1.5 (OK); Android first run in 11.1 (no emulator runs before); fallback: `sqflite` (record the change in spec) |
| Profit trust depends on edge-case rules | Spec §4.7 fixed; exhaustive domain tests (Phase 2.8) |
| Cyrillic case-insensitive uniqueness, Uzbek apostrophe variants | `name_key` normalization |
| Currency switch altering amounts | Fixed money scale 2 |
| CSV broken in Excel | BOM + `;` + decimal comma |
| Android OEMs delay inexact notifications | Accepted; reminder copy says "around 9:00" |
| Auto-backup restoring a DB mid-write | Default rollback journal (no WAL) or checkpoint on pause; migrations on open |
| iOS small-screen testing (only iPhone 17 Pro Max allowed) | Widget/golden tests at small sizes, owner devices; Android small AVD in 11.1 |
| Android-only bugs found late (no emulator runs before 11.1) | ✅ 11.1: every tour passes on `Pixel_7a` (API 36); the only app change was the loading spinner (#43) — the rest were tour-side (Material dialogs, the keyboard, a fresh install's first-launch screens) |
| Flutter 3.44 Material/Cupertino split into `material_ui`/`cupertino_ui` | Watch deprecations; keep Material surface small |
| Goldens are rendered on macOS with the bundled fonts | Regenerate on this machine only (`--update-goldens`); a font or Flutter upgrade means reviewing the new images |
| Simulator has "Connect Hardware Keyboard" on → no software keyboard in tours | Keyboard-up layout covered by a widget test (300 px insets); real keyboard check on a device / with the toggle off (⇧⌘K) |
| First sheet open in a debug build drops frames (first build + text input) | Re-measure in profile/release (11.3); later opens animate smoothly (checked again in Phase 5 with the real keyboard) |
| iOS launch screen was the template's white one → white flash before the first frame in dark mode | ✅ 11.4: the canvas colour, light/dark (no logo); checked frame by frame on the simulator in dark mode |
| Widget tests with the real Drift database run in the fake-async zone | Drive DB work with pumps (`test/app/app_test_utils.dart` `drive`), never `runAsync` (deadlocks on close) |
| Uzbek `intl` data quirks | Verify in Phase 1.8; helper for capitalization |
| The day changes while the app is open / suspended (month lock on the 6th, a new month) | `TodayCubit`: timer at local midnight + refresh on resume; writes re-check the lock with the clock anyway |
| Widget tests: `await cubit.close()` can hang in the fake-async zone after a test listened to the cubit's stream | Assert on `cubit.state` instead of subscribing (see `test/app/today_cubit_test.dart`) |
| `tester.pageBack()` looks for an English "Back" tooltip | Tap `find.byType(BackButton)` in uz/ru tests |
| Android notification setup (compileSdk 37, AGP 9.1.1, desugaring, boot receivers) not built yet | ✅ 11.1: the permission prompt answered through uiautomator, real notifications shown (uz/ru); after a reboot both alarms (9:00 the day before / the day) are back within 13 s without opening the app. An overloaded emulator can miss the boot broadcast: cold-boot it and don't build while testing |
| Notification small icon on Android = the launcher icon (white square on some OEMs) | ✅ 11.4: `ic_notification` (white page, transparent), kept from resource shrinking by `res/raw/keep.xml` |
| System UI in tours (share sheet, Files, file picker) can't be driven by the test | `tool/sim_tap.sh X Y` taps device points on the Mac screen; `TAP_AT:x,y[,shot]` lines in `sim_tour.sh`. Points measured on iOS 26.5 (share sheet Copy 74,855 / Save to Files 171,855; Files Save 385,114; picker first Recents file 77,262, ✕ 343,114) — re-measure after an iOS update. A same-named file in Files → On My iPhone makes "Save" ask to replace: delete it before a run |
| `flutter drive` with a target that doesn't compile runs the app already installed (an older test) | `sim_tour.sh` runs `dart analyze` on the target first and stops on errors |
| `file_picker` on iOS links photo/media pickers too → App Store may ask for photo-library purpose strings | ✅ 11.5: `file_picker_darwin` 2.6 uses only `PHPicker` (out of process, no permission) and no MediaPlayer; the release binary calls no photo-library permission API. If App Store Connect still emails ITMS-90683 at upload, add `NSPhotoLibraryUsageDescription` |
| Android backup rules (database + journal only) are untested | ✅ 11.1 (API 36, `data_extraction_rules`): `bmgr backupnow` to the local transport → uninstall → install: only `sotuv_daftari.sqlite` comes back (safety copy and marker stay out), the app opens on Home with its products. A force-stopped app is "not allowed" to back up — open it first. The Android 8–11 `fullBackupContent` path: a real phone (see below) |
| `simctl privacy` can't grant notifications | Tours click the iOS alert's button on the Mac screen (`tool/sim_tap_alert.sh` + `tool/sim_click.swift`, `TAP_ALERT:` lines): the simulator screen's frame from accessibility + the button's place in device points (iPhone 17 Pro Max, iOS 26.5); accessibility can't see inside the simulator and the alert ignores the keyboard. Needs Accessibility access for the terminal; Simulator comes to the front for a moment. A reinstall over an existing app keeps the answer — `flutter drive` uninstalls at the end, so start from a clean run |
| iOS keeps only 64 pending local notifications | Plan keeps the 60 soonest and is re-planned on every change, start and resume |
| Test bindings register no package licenses (`initLicenses` is empty) and tours skip `bootstrap` (no font licenses) | ✅ the release APK lists every package plus Onest and Phosphor |
| Tours start from whatever the simulator holds; a set-up book skips the first-launch screens | `xcrun simctl uninstall $SIM com.altzet.sotuvdaftari` before `onboarding_tour_test.dart`; the other tours pass `setUp: true` |
| A form sheet's cubit provided by a base type (`Cubit<S>`) isn't found by `context.read<ConcreteCubit>()` | `showFormSheet<C, S>` provides it as `C` (caught by the first flow test) |
| Flutter's own Uzbek / Russian name for the dimmed area above a sheet is "Kanop" / "Маска" (TalkBack reads it) | ✅ `showAppSheet` passes `barrierLabel` = "Yopish" / "Закрыть" (test in `components_test.dart`) |
| Android 8–14 can't be emulated here (4 KB-page images hang at boot; only 16 KB-page API 36+ images run) | Old-Android paths are standard platform code: `fullBackupContent` (Android 8–11, same rules as the tested `data_extraction_rules`), notifications without a runtime prompt (< 13), the pre-12 launch theme (`@color/canvas`). Check on a real Android 8–12 phone when one is at hand; small screens are covered by the widget-test audit at 360 × 640 and 320 × 568 |
| `flutter drive` uninstalls the app when the test ends (alarms, files go with it) | `--keep-app-running` when the device state matters afterwards (reboot check) |

---

## 10. Verification toolbox

```bash
# iOS simulator (only this one — global rule)
SIM=AEFEA9E8-1E5C-4AE5-9A98-BC02242866AB          # "iPhone 17 Pro Max"
xcrun simctl boot $SIM 2>/dev/null; open -a Simulator
flutter run -d $SIM
xcrun simctl ui $SIM appearance dark               # or light
xcrun simctl ui $SIM content_size extra-extra-extra-large   # ≈135 % text (default: large)
xcrun simctl io $SIM screenshot shot.png
xcrun simctl io $SIM recordVideo flow.mov           # Ctrl+C to stop
# Software keyboard on the simulator: quit Simulator, set DevicePreferences.<SIM>.ConnectHardwareKeyboard = 0 in
# com.apple.iphonesimulator (defaults export/import), reboot the same device (simctl shutdown/boot), reopen Simulator.
# Put it back the same way afterwards.
xcrun simctl uninstall $SIM com.altzet.sotuvdaftari # fresh data for a tour
tool/sim_tour.sh integration_test/quick_add_tour_test.dart OUT   # shell, products, quick add (uz/ru, light/dark, 1.3×)
tool/sim_tour.sh integration_test/home_history_tour_test.dart OUT  # Home, History, edit/delete + Undo (seeds last month)
tool/sim_tour.sh integration_test/archive_tour_test.dart OUT  # Archive, reopen/close, lock boundary 5th/6th (seeds 2 past months)
tool/sim_tour.sh integration_test/debts_expenses_tour_test.dart OUT --dart-define=SOTUV_REMINDERS_SOON=true  # Owed, payments, expenses, returns, corrections, Settings, a real notification (presses "Allow")
tool/sim_tour.sh integration_test/debts_expenses_tour_test.dart OUT --dart-define=SOTUV_TOUR_DENY=true      # fresh install: the permission refused
tool/sim_tour.sh integration_test/backup_tour_test.dart OUT  # nudge, share sheet (dismiss / Save to Files), picker → preview → restore → Undo, copy row, CSV (no sotuv-daftari-backup-<today>.json in Files first)
tool/sim_tour.sh integration_test/onboarding_tour_test.dart OUT  # first launch (uz→ru, USD, product), Settings (currency sheet, categories, about, licenses, privacy), empty states — uninstall the app first
tool/sim_tap.sh X Y [shot.png]                       # tap system UI at device points (440 × 956)
# Store screenshots: fresh install per language, then compose (writes store/screenshots/…)
xcrun simctl status_bar $SIM override --time 9:41 --batteryState charged --batteryLevel 100 --wifiBars 3 --cellularBars 4
tool/sim_tour.sh integration_test/store_screenshots_test.dart OUT/uz                                  # uninstall first
tool/sim_tour.sh integration_test/store_screenshots_test.dart OUT/ru --dart-define=SOTUV_SHOTS_LANG=ru  # uninstall first
python3 tool/store/compose_screenshots.py OUT
python3 tool/icons/make_icons.py                     # every icon file from the one drawing
python3 tool/store/make_privacy_page.py --updated YYYY-MM-DD --contact EMAIL   # after changing privacy strings

# Android — only in the pre-release pass (Phase 11.1)
flutter emulators --launch Pixel_7a                 # cold boot if it acts up: emulator -avd Pixel_7a -no-snapshot-load
adb shell settings put system font_scale 1.3
adb shell "cmd uimode night yes"                    # dark mode
adb shell settings put secure stylus_handwriting_enabled 0   # Gboard's stylus pop-up covers fields
tool/emu_tour.sh integration_test/quick_add_tour_test.dart OUT  # the Android sim_tour.sh (SHOT:, TAP_ALERT:)
adb uninstall com.altzet.sotuvdaftari               # fresh install (the first-launch screens)
# Auto Backup: open the app (a force-stopped app can't back up), then
adb shell bmgr enable true && adb shell bmgr transport com.android.localtransport/.LocalTransport
adb shell bmgr backupnow com.altzet.sotuvdaftari && adb uninstall com.altzet.sotuvdaftari
adb shell bmgr autorestore true && adb install build/app/outputs/flutter-apk/app-debug.apk
adb shell run-as com.altzet.sotuvdaftari ls files   # only sotuv_daftari.sqlite
adb shell dumpsys alarm | grep -A3 'walarm\*:com.altzet' # pending reminders (also after `adb reboot`)

# Code
dart run build_runner build                          # Drift codegen (-d is gone in build_runner 2.15)
dart run drift_dev make-migrations                   # schema snapshot (+ steps/tests from v2 on)
dart run drift_dev schema generate drift_schemas/app_database/ test/drift/app_database/generated/
flutter test --run-skipped --tags perf               # host benchmark, 50k records
flutter run -d $SIM --dart-define=SOTUV_BENCH=50000  # simulator benchmark, logs [bench]
flutter gen-l10n
flutter run -d $SIM --dart-define=SOTUV_CATALOG=true           # debug component catalog
tool/sim_tour.sh integration_test/catalog_tour_test.dart OUT --dart-define=SOTUV_CATALOG=true
flutter test test/design_system --update-goldens               # after an intended visual change
dart format --set-exit-if-changed .
flutter analyze
flutter test --coverage
```
