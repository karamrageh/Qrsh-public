# QRSH Sprint 2 Plan — Financial Core & Local Persistence

Status: AUTHORIZED by QRSH-002 (Product Owner approval, 2026-11-27).
Baseline: Sprint 1 Hotfix 02 accepted — version `1.0.2+3`, APK commit `3a3a198`,
repo commit `900cd99`, tag `sprint1-hotfix02-baseline` (`61d5ae7`).

## 1. Goal

Transform QRSH from a static financial UI prototype into a functional
**offline-first** personal finance application: real domain models, durable local
persistence, real accounting rules, a real dashboard, functional Quick Add, and
transaction history — while preserving the verified Sprint 1 design system,
navigation, localization, settings and themes.

## 2. Baseline preservation (done first)

- Verified repository state at `900cd99`; no rebuild from scratch.
- Local tag `sprint1-hotfix02-baseline` created.
- Baseline artifacts preserved under `artifacts/baseline/`:
  - `QRSH-Sprint1-Hotfix02-Baseline-Source.zip`
  - `QRSH-Sprint1-Hotfix02-Baseline.bundle`
  - `QRSH-Sprint1-Hotfix02-Baseline-arm64-debug.apk`
    (SHA-256 `8ae2627272213e40187021c55eee2b7c0ec8699bdd1d63f87bac89c3fb72f20e`).
- All 19 existing tests must remain passing.

## 3. Database decision (verified)

**Choice: Drift + SQLite** (`drift`, `drift_flutter`, `sqlite3`).

Compatibility verification performed before implementation:

- `flutter pub get` resolves `drift 2.35.4`, `drift_flutter 0.3.1`,
  `sqlite3 3.9.2` on Flutter 3.50.1 / Dart 3.14.0.
- Web build with Drift compiles successfully (`flutter build web` ✓).
- `sqlite3` FFI executes on the test VM, so Drift persistence is testable in
  `flutter test` (verified with an in-memory database probe).

Why Drift:

- Durable offline-first SQLite with a typed schema, constraints and migrations.
- Repository-oriented: maps cleanly onto a `FinanceRepository` interface so a
  future Supabase implementation can satisfy the same contract.
- No cloud resource is created; no backend is contacted.

Separation of demo and real data:

- `DemoFinanceData` remains the **only** source of fabricated values and is shown
  solely when `settings.demoData == true`.
- Real user data lives exclusively in the Drift database and is shown when
  `settings.demoData == false`.
- The two never mix; a new user (demo off) sees zero balances and empty states.

## 4. Domain model (pure Dart, no Flutter)

`lib/features/finance/domain/`

- `money.dart`: `Money` value object (integer minor units + currency code).
  Money is **never** floating point. `Currency` holds code, decimal digits,
  symbol. EGP is the initial default.
- `account.dart`: `Account` entity. `AccountType` (cash, bank, wallet,
  savings, custom, liability). `AccountKind` (asset, liability). Opening
  balance, archived flag, currency, timestamps.
- `category.dart`: `Category` entity + `CategoryType` (income, expense,
  transfer, fee, borrowing, repayment).
- `transaction.dart`: `Transaction` entity + `TransactionType`. Internal
  transfers carry a group id linking both sides.
- `repositories/finance_repository.dart`: abstract repository contract.
- `usecases/`: transactional use cases (add income/expense, transfer,
  borrow, repay, fee, account CRUD, archive).
- `ledger.dart`: the accounting engine. Derives balances from transactions +
  opening balances (single source of truth — no independently mutable
  balances).

## 5. Accounting rules (implemented + tested)

| Operation | Asset effect | Liability effect | Net worth | Income/Expense |
| --- | --- | --- | --- | --- |
| Income | +amount | — | + | Income |
| Expense | -amount | — | - | Expense |
| Internal transfer | move A→B | — | unchanged | none |
| Borrowing | +amount | +amount | unchanged | none |
| Principal repayment | -amount | -amount | unchanged | none |
| Borrowing fee | -amount | — | - | Expense |
| Opening balance | +amount | +amount (if liability) | unchanged | none (not income) |

- No double-counting of financial accounts vs investment assets.
- Currency conversion is **not** performed; balances from different currencies
  are never combined without an explicit conversion mechanism.

## 6. Persistence schema (Drift)

Tables: `accounts`, `categories`, `transactions`, `schema_version` (Drift
migration tracking).

- Stable string ids (uuid), integer minor-unit amounts, ISO currency codes,
  integer epoch-millisecond timestamps.
- Constraints: unique ids, unique idempotency keys, account/category/transaction
  foreign keys.
- Schema versioning + migrations via Drift's `@DriftDatabase`.
- Atomic financial operations inside Drift transactions.
- Repository interface implemented by the Drift repository.

Schema and migrations documented in `docs/SPRINT2_VERIFICATION.md`.

## 7. UI integration (preserve Sprint 1)

- Home: real derived values (net worth, income, expenses, cash flow, liquid
  funds). Demo values only when demo mode is on.
- Money: real accounts + transaction history (search, filters, edit, delete).
- Wealth: real assets / liabilities / net worth.
- Quick Add: functional in real mode (income, expense, transfer, borrowing,
  repayment, fee) with account/category/amount/date/notes and duplicate
  prevention. Stays preview-only in demo mode (no fabricated records).
- Preserved: Material localization delegates, RTL/LTR, light/dark, persisted
  language, currency formatting, build info screen.

## 8. Testing

Preserve all 19 existing tests. Add tests for: currency precision, opening
balances, income/expenses, transfers, borrowing/repayments, fees, net worth,
duplicate prevention, atomic operations, persistence after restart, migration,
transaction edit/delete, account archiving, demo isolation, Arabic/English
rendering, light/dark themes, and the Arabic `MaterialLocalizations` regression.

## 9. Version

`1.1.0+4` (versionCode 4 > every previously delivered build). Application ID
`com.qrsh.qrsh` and signing config unchanged.

## 10. Deliverables

APK, source ZIP, bundle, checksums, release notes, verification logs,
PROJECT_STATE.md, README.md, CHANGELOG.md, SPRINT2_PLAN.md,
SPRINT2_VERIFICATION.md, schema/migration docs. Local commit:
`QRSH-002 Sprint 2: financial core and local persistence`. STOP after Sprint 2.

## 11. Conflict check

No material conflict. `ROADMAP.md`/`AGENTS.md` label Sprint 2 as PROPOSAL /
not-authorized; QRSH-002 explicitly authorizes it, so the authorization supersedes
the gate. No Supabase resource is created; no cloud backend is added.
