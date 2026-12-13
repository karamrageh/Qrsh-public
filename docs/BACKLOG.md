# QRSH Backlog

Status values: `Done`, `Recovered-Unverified`, `Ready`, `Proposed`, `Blocked`.
Items without an explicit task authorization are **PROPOSAL**.
**Existing Sprint 2 code in `v1.1.0+4` does not authorize further Sprint 2 development.**

## 1. Completed baseline & environment tasks

| ID | Item | Status | Notes |
| :--- | :--- | :--- | :--- |
| QRSH-00.* | Sprint 0 foundation, design tokens, mock QR, CI, templates | Done | Commit `d8701c8` |
| QRSH-01.* | Sprint 1 shell, screens, EN/AR localization, Hotfix 01/02 (`1.0.2+3`) | Done | Tag `sprint1-hotfix02-baseline` |
| QRSH-ENV-002/003 | Windows workstation audit & Phases A–D toolchain setup | Done | JDK 17, Android Studio, SDK, Scrcpy |
| QRSH-SRC-001/002/003 | Source verification, recovery (`169/169`), Flutter `3.50.1` & API 36/NDK | Done | `the project Flutter SDK` |
| QRSH-BASE-001/002 | Local Git baseline commit & tag | Done | `816a576` / `v1.1.0-recovered` |
| QRSH-GOV-001 | Phase G2 governance & canonical `PROJECT_STATE.md` reconciliation | Done | Committed as `05714e8` |

## 2. Recovered features — validated locally

| ID | Item | Status | Notes |
| :--- | :--- | :--- | :--- |
| QRSH-002 | `TransactionsPage` Wrap filter bar & stable `ValueKey`s | Done | Present at `38cf4c7`; validated locally 2026-12-05 |
| QRSH-REC-S2.1 | Offline-first Drift SQLite persistence (`AppDatabase`, `FinanceService`) | Done | `format`/`analyze`/`test` validated locally 2026-12-05 |
| QRSH-REC-S2.2 | Demo-data isolation (`kDebugMode` default + `demo_isolation_test.dart`) & `1.1.0+4` | Done | Validated locally 2026-12-05 |

## 3. Known defects & technical debt

| ID | Item | Type | Notes |
| :--- | :--- | :--- | :--- |
| QRSH-DEBT-01 | `buildTypes.release` uses `signingConfigs.debug` | Defect / Security | Must never be used for production release |
| QRSH-DEBT-02 | Duplicate `adb.exe` in `scrcpy` causes doctor notice | Tech Debt | Non-blocking; `platform-tools` is first in `PATH` |
| QRSH-DEBT-03 | Global `PATH`/`FLUTTER_ROOT` still points to Flutter `3.35.5` | Tech Debt | Intentional isolation; use `the project Flutter SDK` explicitly |
| QRSH-DEBT-04 | No automated secret scanner in `.github/workflows/ci.yml` | Tech Debt | Manual Phase G1 scan clean; CI check proposed |
| QRSH-DEBT-05 | Source archive packaging omitted `assets/` & dotfiles | Tech Debt | Resolved locally via recovery; needs export script guard |

## 4. Next approved gate & future proposals

| ID | Item | Status | Notes |
| :--- | :--- | :--- | :--- |
| QRSH-BUILD-001 | Phase G3: local `format`, `analyze`, `test` validation | Done | Re-confirmed 2026-12-05 (`92/92` tests) |
| QRSH-02.1 | Authoritative server-side financial rules | Blocked | Requires legal/product decisions (`PROPOSAL`) |
| QRSH-02.2 | Supabase/PostgreSQL live setup & migration rollout | Proposed | Template only (`0001_foundation_schema.sql`) |
| QRSH-02.3 | Production release keystore signing configuration | Proposed | Required before any store/public release |
| QRSH-02.4 | Reserved feature slices (`identity`, `catalog`, `checkout`, `ledger`) & QR scanner/generator | Proposed | Placeholder folders only; not authorized |
| QRSH-02.5 | Accessibility & multi-device responsive audit | Proposed | Beyond initial `M2101K6G` smoke test |

## 5. `QRSH-SPRINT-003` — Financial Core Hardening (completed locally 2026-12-05)

| ID | Item | Status | Notes |
| :--- | :--- | :--- | :--- |
| QRSH-GIT-001 | Riverpod Foundation local checkpoint | Done | Commit `bffa52d`; no push, no tag |
| QRSH-TEST-001 | Direct financial-core tests (`FinanceLedger`, use cases, `FinanceService`) | Done | 29 new tests; suite `92/92` |
| QRSH-FIX-001 | Paired-operation deletion integrity | Done | One leg deletes the whole group atomically; incomplete groups rejected; 6 tests |
| QRSH-DOC-001 | Documentation reconciliation | Done | README, ROADMAP, BACKLOG, PRD, VISION, FINANCIAL_RULES, SECURITY, DATABASE, CHANGELOG, PROJECT_STATE |
| QRSH-DEBT-003 | Available Balance / Net Worth terminology | Done | Money shows `availableLiquidFunds`; Wealth keeps `netWorth` |
