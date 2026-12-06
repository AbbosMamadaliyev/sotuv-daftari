# Progress

Plan: [`PLAN.md`](PLAN.md) · Spec: [`docs/SPEC.md`](docs/SPEC.md) (v1.1)

Format: for every phase — **Done**, **Verified** (how), **Not verified / waiting** (what still needs the owner or a device).

## ▶ Next step
**Phase 1 — Project setup & foundations**, starting at task 1.1 (`PLAN.md` §7). No open questions — every known
decision is recorded in spec §13 / §4.7 and `PLAN.md` §3. Start when the owner says "start".

## Status

| Phase | Title | Status |
|---|---|---|
| 0 | Preparation (spec, plan, decisions) | ✅ done 2026-12-07 |
| 1 | Project setup & foundations | ⏭ next — ready, waiting for the owner's "start" |
| 2 | Domain core | ⏳ |
| 3 | Database (Drift) | ⏳ |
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
