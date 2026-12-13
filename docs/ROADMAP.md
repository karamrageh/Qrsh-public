# QRSH Roadmap

> Status: Reconciled in `QRSH-GOV-001` (Phase G2) against recovered baseline
> `1.1.0+4` (`816a576`, `v1.1.0-recovered`).
> **Note:** Existing Sprint 2 code in `v1.1.0+4` is preserved for stabilization
> and validation, and does **not** authorize further Sprint 2 feature work.

## 1. Completed & verified history (Prior sprints)

- **Sprint 0 (`d8701c8`) — COMPLETE:** Isolated Flutter repo, blue tokens,
  mock `QrRepository`, CI workflow, `.env.example`, SQL/RLS template.
- **Sprint 0.1 — COMPLETE:** Initial Android build stabilization and verification.
- **Sprint 1 (`59c001d`) + Hotfix 01 (`1.0.1+2`) + Hotfix 02 (`1.0.2+3`) — COMPLETE:**
  Design system, IBM Plex Sans Arabic & Space Grotesk typography, EN/AR themes,
  5-destination shell, `AppBuildInfo`, Arabic `MaterialLocalizations` fix, and
  verified Hotfix 02 baseline (`sprint1-hotfix02-baseline`).

## 2. Recovered features — validated locally

The following features exist in the recovered codebase and were validated locally
on 2026-12-05 with the pinned Flutter 3.50.1 / Dart 3.14.0 SDK:

- Offline-first Drift SQLite financial persistence (`AppDatabase`, `DriftFinanceRepository`,
  entities, `FinanceLedger`, use cases, `FinanceService`, web SQLite worker).
- `TransactionsPage` with `Wrap` filter bar and stable `ValueKey` controls (`QRSH-002`).
- Demo-data isolation (`kDebugMode` default + `demo_isolation_test.dart`).
- Local Windows toolchain setup (`Flutter 3.50.1`, `Dart 3.14.0`, `JDK 17`,
  `API 36`, `Build-Tools 36.0.0`, `NDK 28.2.13676358`).

## 3. Approved current & next stabilization phases

- **Phase G1 (`QRSH-BASE-001/002`) — COMPLETE:** Local Git baseline `816a576`
  and tag `v1.1.0-recovered`.
- **Phase G2 (`QRSH-GOV-001`) — COMPLETE:** Governance & documentation
  reconciliation committed as `05714e8`.
- **Phase G3 — COMPLETE:** Local validation on Windows re-confirmed on
  2026-12-05 (`format`, `analyze --fatal-infos`, full `flutter test`). Debug APK
  and physical-device acceptance were previously verified for `1.1.1+5`.
- **`QRSH-SPRINT-003` — COMPLETE (local, uncommitted):** Financial Core
  Hardening — Riverpod Foundation checkpoint `bffa52d`, 29 financial-core unit
  tests plus 6 paired-deletion tests, group-safe paired deletion, Available
  Balance / Net Worth terminology, and documentation reconciliation. No schema,
  dependency, auth, or sync change.

## 4. Future work — `PROPOSAL` (Not authorized)

No item below may begin without a new explicit founder brief and approval:

- Authoritative server-side financial rules and validation.
- Supabase/PostgreSQL integration, authentication, and SQL/RLS migration rollout.
- Production release keystore signing configuration and store distribution.
- Reserved feature slices (`identity`, `catalog`, `checkout`, `ledger`) and
  real QR scanning/generation workflows.
- Accessibility/responsive polish across additional devices and automated CI
  secret scanning.
