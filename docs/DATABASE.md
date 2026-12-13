# QRSH Database

> Status: Local Drift schema **v2** approved for `QRSH-SPRINT-004` (2026-12-06).
> Schema v2 adds `assets`, `asset_valuations`, `xp_events` and
> `achievement_unlocks` through an additive migration. Existing v1 financial
> tables and user data are preserved. Cloud Supabase/PostgreSQL remains
> **PROPOSAL** and unconnected. See
> [ADR-002](adr/ADR-002-assets-gamification-schema.md).

## 1. Local database (Implemented in `v1.1.0+4` — Pending local verification)

### 1.1 Drift SQLite (`qrsh_finance`)

Offline-first local persistence is implemented with **Drift** (`drift`,
`drift_flutter`, `sqlite3`) in:

- `lib/features/finance/data/persistence/app_database.drift.dart` (`AppDatabase`,
  `schemaVersion => 2`, migration strategy, generated code in
  `app_database.drift.g.dart`)
- `lib/features/finance/data/persistence/finance_database_factory.dart`
  (`FinanceDatabaseFactory`, database name `qrsh_finance`; native SQLite file in
  application documents directory, WebAssembly via `web/sqlite3.wasm` and
  `web/drift_worker.js`)
- `lib/features/finance/data/persistence/finance_mappers.dart`
- `lib/features/finance/data/persistence/asset_mappers.dart`
- `lib/features/finance/data/repositories/drift_finance_repository.dart`
- `lib/features/finance/data/repositories/drift_asset_repository.dart`
- `lib/features/finance/data/repositories/drift_gamification_repository.dart`

Tables in `AppDatabase` (`schemaVersion = 2`):

| Table | Purpose | Key design constraints |
| :--- | :--- | :--- |
| `AccountsTable` | Cash/bank/wallet/savings/custom/liability accounts | Integer `openingMinorUnits`, `archived` flag, integer epoch timestamps; **no mutable balance column** (balances derived via `FinanceLedger`) |
| `CategoriesTable` | Transaction categories | Idempotent structural default category seeding on initialize |
| `TransactionsTable` | Signed ledger entries | Integer `signedAmount` in minor currency units, `group` linking dual-entry transfers/borrowing/repayment, unique `idempotencyKey`; **no floating-point column** |
| `AssetsTable` | Non-account assets (gold, property, vehicles, investments, other) | Integer scaled `quantity` (4 decimal places), `unit`, preserved integer `purchaseCostMinorUnits` / `purchaseDate`, currency, archive flag |
| `AssetValuationsTable` | Asset valuation history | Integer `valueMinorUnits`, valuation date, unique `(assetId, valuedAt)`; latest valuation is current value, fallback purchase cost |
| `XpEventsTable` | Idempotent XP event log | Unique `eventKey`; total XP is the sum of rows, never a mutable counter |
| `AchievementUnlocksTable` | Persisted achievement unlocks | `achievementId` primary key, unlock date; definitions stay centralized in domain code |

### 1.2 Local preferences (`SharedPreferences`)

`SharedPreferencesStorage` (`lib/core/settings/settings_storage.dart`) stores
non-sensitive UI preferences (theme mode, locale, onboarding completion, and
explicit demo toggle).

### 1.3 Demo-data isolation rule

`FinanceService.initialize()` never inserts demonstration accounts or
transactions into `AppDatabase`. Demonstration data (`demo_finance_data.dart`)
is strictly a presentational overlay.

### 1.4 Paired-operation deletion semantics (`QRSH-FIX-001`)

Transfers, borrowing and repayment are stored as two rows sharing `group`.
`DriftFinanceRepository.deleteTransaction(id)` now runs inside one database
transaction:

- an ungrouped row is deleted on its own;
- a grouped row deletes **all** rows with the same `group`, so the paired
  operation is never left half-deleted;
- if a group contains fewer than two rows, the request throws `StateError` and
  no data is deleted.

No schema change is required: `group` already existed in schema v1.

### 1.5 Schema v2 migration (`QRSH-SPRINT-004`)

`AppDatabase.schemaVersion` is `2`. The Drift `MigrationStrategy` uses
`onCreate` to create all tables and `onUpgrade` to add only the four new v2
tables when upgrading from schema `1`. Existing `accounts`, `categories` and
`transactions` rows are not rewritten, dropped or detached. The migration is
covered by a file-backed v1 → v2 test that asserts data preservation and new-table
usability. Full schema and precision rules are documented in
[ADR-002](adr/ADR-002-assets-gamification-schema.md).

## 2. Cloud database (`PROPOSAL` — Not connected)

- **Approved target architecture:** Supabase/PostgreSQL.
- **Current status:** No Supabase project, live connection, auth session,
  bucket, or credential exists in this repository.
- `.env.example` holds commented placeholders (`QRSH_SUPABASE_URL`,
  `QRSH_SUPABASE_ANON_KEY`) and is not parsed by the app.

### Version-controlled SQL template (`PROPOSAL`, NOT APPLIED)

`supabase/migrations/0001_foundation_schema.sql` contains an unapplied
non-financial foundation template:

| Table | Purpose | RLS |
| :--- | :--- | :--- |
| `public.profiles` | One profile per Supabase Auth user | Owner-only (`auth.uid()`) select/insert/update |
| `public.qr_items` | Personal QR library items | Owner-only (`auth.uid()`) select/insert/update/delete |

## 3. Database & migration governance

1. **Both local Drift schema changes (`schemaVersion` / migrations) and
   Supabase SQL/RLS migrations require explicit founder approval.**
2. Never place credentials, service-role keys, or real financial records inside
   SQL files, code, or Git commits.
3. Server-authoritative validation for any future cloud financial sync remains a
   `PROPOSAL`.
4. Any schema update must update this file, `docs/ARCHITECTURE.md`, and
   `docs/PROJECT_STATE.md`.
