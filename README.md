# Sotuv daftari

Offline Flutter app (iPhone + Android phones) for small shops: record what was bought and sold; the app does the
month-end math (profit, stock, debts). No backend, no account, no analytics.

- Spec (source of truth): [`docs/SPEC.md`](docs/SPEC.md)
- Work plan: [`PLAN.md`](PLAN.md) · progress: [`PROGRESS.md`](PROGRESS.md)
- Rules for contributors / AI assistants: [`CLAUDE.md`](CLAUDE.md)

## Requirements

- Flutter **3.44.x** stable (Dart 3.12)
- Xcode 26+ (iOS 15.0+ deployment target, iPhone only)
- Android SDK (minSdk 26 / Android 8.0)

## Setup

```bash
flutter pub get
```

Generated code (Drift, localizations) is committed, so a fresh clone builds without codegen. Regenerate after
changing tables or ARB files:

```bash
dart run build_runner build      # Drift
flutter gen-l10n                 # lib/l10n/*.arb -> lib/l10n/gen/
```

## Run

```bash
# iOS — the iPhone 17 Pro Max simulator
flutter run -d AEFEA9E8-1E5C-4AE5-9A98-BC02242866AB

# Android — only for the pre-release pass
flutter emulators --launch Pixel_7a && flutter run
```

## Quality gate

Must be clean before every commit:

```bash
dart format --set-exit-if-changed . && flutter analyze && flutter test
```

Golden images of the design-system components live in `test/design_system/goldens/` (rendered with the bundled
fonts on macOS). After an intended visual change: `flutter test test/design_system --update-goldens`, then look at
the new images before committing.

## Design system

Tokens, theme and components: `lib/design_system/` (import `design_system.dart`). Font **Onest** (OFL) and icons
**Phosphor** (MIT) are bundled in `assets/fonts/`. Screens use only these tokens and components — a test fails on
ad-hoc colours, font sizes, radii or numeric paddings outside `lib/design_system/`.

```bash
# Debug-only component catalog (theme / language / 1.3× text toggles in its app bar)
flutter run -d AEFEA9E8-1E5C-4AE5-9A98-BC02242866AB --dart-define=SOTUV_CATALOG=true

# Simulator tour: screenshots at every SHOT: line + a screen recording
tool/sim_tour.sh integration_test/catalog_tour_test.dart /tmp/tour --dart-define=SOTUV_CATALOG=true
tool/sim_tour.sh integration_test/quick_add_tour_test.dart /tmp/tour5   # app tour; uninstall the app first
```

## Layout

```
lib/
  app/            bootstrap, DI (get_it), router (go_router), App widget, locale resolution
  core/           framework-free helpers: Clock, formatting, money/dates (Phase 2)
  domain/         pure Dart business logic: ledger, reports, entities (Phase 2)
  data/           Drift database, repositories, backup/CSV, platform adapters
  design_system/  tokens, theme, shared components, debug-only catalog
  features/       one folder per feature: presentation/ (screens, widgets, cubits)
  l10n/           ARB files (en template; uz, ru shipped) + generated code in gen/
test/             mirrors lib/ (+ goldens in test/design_system/goldens/)
integration_test/ simulator tours (run through tool/sim_tour.sh)
assets/fonts/     Onest (OFL) and Phosphor icons (MIT), with their licenses
```
