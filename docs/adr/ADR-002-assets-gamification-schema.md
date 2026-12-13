# ADR-002: Assets and Gamification Schema v2

- **Status:** Accepted
- **Date:** 2026-12-06
- **Task:** `QRSH-SPRINT-004`
- **Deciders:** Founder
- **Scope:** Local Drift schema v2, asset valuation history, XP and achievement persistence

## Context

Schema v1 stores only financial accounts, categories and signed ledger rows. It
cannot represent non-account assets with quantity, unit, purchase cost and
valuation history, and it has no durable progression records. The founder
approved asset management and functional XP/levels/achievements, including the
requirement to preserve existing user data and test the v1 → v2 migration.

## Decision

Upgrade the local Drift database to **schema version 2** by adding four tables.
No existing column, row or relationship is rewritten or dropped.

### `assets`

| Column | Type | Notes |
| :--- | :--- | :--- |
| `id` | TEXT PK | Stable UUID; editing never creates a duplicate |
| `name` | TEXT | User-entered asset name |
| `type` | TEXT | `gold`, `property`, `vehicle`, `investment`, `other` |
| `quantity` | INTEGER | Quantity in **scaled integer units**, 4 decimal places |
| `unit` | TEXT | e.g. `gram`, `piece`, `square_meter` |
| `purchaseCostMinorUnits` | INTEGER | Purchase cost in integer minor currency units |
| `purchaseDate` | INTEGER | Epoch milliseconds |
| `currency` | TEXT | ISO-style code, initially `EGP` |
| `notes` | TEXT NULL | Optional |
| `archived` | INTEGER | `0` / `1`; archived assets are excluded from totals |
| `createdAt` | INTEGER | Epoch milliseconds |
| `updatedAt` | INTEGER | Epoch milliseconds |

`quantity` is not a floating-point value. The domain scale is
`Asset.quantityDecimalDigits = 4`, so `50` grams is stored as `500000`. This
supports fractional units (for example `0.125` gram) without binary floating
point loss. Financial values remain integer minor units with 2 decimal places
for EGP.

### `asset_valuations`

| Column | Type | Notes |
| :--- | :--- | :--- |
| `id` | TEXT PK | Stable UUID |
| `assetId` | TEXT | References `assets.id` |
| `valueMinorUnits` | INTEGER | Total market value in integer minor units |
| `currency` | TEXT | Must match the asset currency |
| `valuedAt` | INTEGER | Valuation date (normalised to local midnight) |
| `notes` | TEXT NULL | Optional |
| `createdAt` | INTEGER | Epoch milliseconds |
| `updatedAt` | INTEGER | Epoch milliseconds |

A unique key on `(assetId, valuedAt)` prevents duplicate daily valuations.
Recording a valuation for an existing asset/date updates that row instead of
appending a duplicate. Older valuations are never overwritten by a new date, so
valuation history is preserved. The current value is the latest valuation by
`valuedAt`; if none exists, the preserved purchase cost is used.

### `xp_events`

| Column | Type | Notes |
| :--- | :--- | :--- |
| `id` | TEXT PK | Stable UUID |
| `eventKey` | TEXT UNIQUE | Idempotency key, e.g. `account:<id>` |
| `xp` | INTEGER | Positive XP award |
| `source` | TEXT | Event source label |
| `occurredAt` | INTEGER | Epoch milliseconds |
| `createdAt` | INTEGER | Epoch milliseconds |

The unique `eventKey` guarantees a qualifying first-time event awards XP only
once. Total XP is the sum of these rows; no mutable XP counter is stored.

### `achievement_unlocks`

| Column | Type | Notes |
| :--- | :--- | :--- |
| `achievementId` | TEXT PK | Stable achievement definition id |
| `xpAwarded` | INTEGER | XP recorded for the unlock (audit only) |
| `unlockedAt` | INTEGER | Epoch milliseconds |
| `createdAt` | INTEGER | Epoch milliseconds |

Achievement definitions (ID, name, description, condition, XP) live in
centralized domain code. The table persists only unlock status and date. Unlock
XP is recorded through `xp_events` with event key `achievement:<id>` so total XP
has one source of truth.

## Migration strategy

`AppDatabase.schemaVersion` becomes `2`. A Drift `MigrationStrategy` is used:

- `onCreate`: create all tables (fresh installs).
- `onUpgrade(from: 1, to: 2)`: create `assets`, `asset_valuations`, `xp_events`
  and `achievement_unlocks` only. Existing `accounts`, `categories` and
  `transactions` rows are untouched.
- Future upgrades must be additive and must never delete financial history
  without explicit approval.

The v1 → v2 migration is tested by opening a file-backed database at schema v1,
inserting representative account/category/transaction data, closing it, reopening
with the v2 code, and asserting that schema version is `2`, the new tables are
usable, and all original rows are unchanged.

## Validation and precision rules

- Asset name and unit must be non-empty after trimming.
- Quantity must parse as a positive decimal with at most 4 decimal places and
  fit in a signed 64-bit integer after scaling.
- Purchase cost and valuation value must be zero or a positive integer minor-unit
  amount; negative values are rejected.
- Asset and valuation currencies must match.
- Valuation dates are normalised to local midnight before the unique-key upsert.
- Archived assets remain queryable but are excluded from current asset value and
  net worth.
- Asset deletion removes the asset and its own valuation rows in one database
  transaction; it never affects accounts or transaction history.

## Consequences

- Asset edits preserve purchase cost, purchase date and all prior valuations.
- Net worth is recalculated from account balances plus current asset values.
- XP and achievement progress survive restarts and cannot be awarded twice for
  the same event key.
- The migration is additive and preserves all v1 financial data.
