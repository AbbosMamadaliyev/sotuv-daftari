# Sotuv daftari — project instructions

Offline Flutter app (Android + iOS phones) for small shops: record what was bought and sold; the app does the
month-end math (profit, stock, debts). No backend, no account, no analytics.

## Read first, every session
1. `PROGRESS.md` — where we are and the **next step**.
2. `PLAN.md` — how and in what order (phases, tasks, technical decisions, verification).
3. `docs/SPEC.md` (v1.1) — **source of truth**: data model §3, business rules §4 incl. **edge cases §4.7**, UX §6,
   decisions log §13, working agreement §14.

## Working with the owner
- Talk in Uzbek (Latin script). Code, comments, commit messages and docs: English.
- Owner is an experienced developer and doesn't want long question lists.
- **Priority: ship fast, keep it simple, don't deepen features — but handle every edge case.**
- **Decide yourself** (spec #31): pick the optimal, simplest option, record it in `docs/SPEC.md` §13 + changelog and
  `PLAN.md`, mention it in one line in the report. Ask only for owner-only inputs (`PLAN.md` §8) or irreversible /
  data-risking choices.
- Reports are short: done, verified, decisions taken, anything needed from the owner.

## Git
- Work directly on `main`; commit after the quality gate is green; push to `main` once the remote exists.
  No branches, no CI/GitHub Actions. Remote: the owner sends the GitHub link later.

## Hard rules
- State: **Cubit / flutter_bloc** (never Riverpod). States: immutable **Equatable** (no Freezed). DI: **get_it**.
  Navigation: **go_router**. DB: **Drift** (`build_runner` only for Drift codegen). Never add `sqlite3_flutter_libs`.
- Money: **never `double`**. `Money` = `int` minor units, fixed scale 2. Quantities: whole pieces.
- All math (stock, moving-average cost, profit, debts, month lock) is **pure Dart in `lib/domain/`**, unit-tested.
- No hard-coded user-facing strings — ARB files in `lib/l10n/` (uz + ru shipped).
- Screens use only `lib/design_system/` tokens and components — no ad-hoc colors, font sizes, magic numbers.
- General-purpose: nothing toy-specific anywhere (UI, names, examples, identifiers).
- Release 1.0 scope only; 1.1 items (Insights, PDF, PIN, compare chart, photos) wait for Phase 12.
- Never write code that can lose or silently overwrite user data.

## Commands
```bash
dart run build_runner build         # Drift codegen
flutter gen-l10n
dart format --set-exit-if-changed . && flutter analyze && flutter test
flutter test test/design_system --update-goldens   # only after an intended visual change; review the images
tool/sim_tour.sh <integration test> <out dir> [--dart-define=…]   # simulator screenshots + recording
```

## Running
- iOS: only the **iPhone 17 Pro Max** simulator, UDID `AEFEA9E8-1E5C-4AE5-9A98-BC02242866AB`
  (boot it if needed; don't use other models or open extra simulator windows).
- Android: **don't run the emulator during regular phases** (owner, 2026-12-07). Android is run and checked **once,
  before release** (Phase 11): `flutter emulators --launch Pixel_7a`.
- UI work is done only after an iOS simulator check: light + dark, uz + ru, text scale ≥ 1.3, screen-recorded flow.
  See `PLAN.md` §2 and §10.
