import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// Drift database for durable, offline-first financial persistence.
///
/// Schema versioning and migrations are handled by Drift. Amounts are stored as
/// signed integers in minor currency units; timestamps as integer epoch
/// milliseconds. No floating-point column exists anywhere in the schema.
@DriftDatabase(
  tables: [
    AccountsTable,
    CategoriesTable,
    TransactionsTable,
    AssetsTable,
    AssetValuationsTable,
    XpEventsTable,
    AchievementUnlocksTable,
    NetWorthSnapshotsTable,
    AssetContributionsTable,
    CommitmentsTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.connection);

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      // v2 is additive: create only the new tables. Existing financial rows in
      // accounts, categories and transactions are never rewritten or dropped.
      if (from < 2) {
        await m.createTable(assetsTable);
        await m.createTable(assetValuationsTable);
        await m.createTable(xpEventsTable);
        await m.createTable(achievementUnlocksTable);
      }
      // v3 is additive too: a history of what the user was worth, so a trend
      // line can be drawn from rows rather than from an assumption.
      if (from < 3) {
        await m.createTable(netWorthSnapshotsTable);
      }
      // v4 is additive: money put into an asset, recorded as its own fact so
      // it can never be confused with what the asset is worth.
      if (from < 4) {
        await m.createTable(assetContributionsTable);
      }
      // v5 is additive: known future outflows, kept apart from the balance
      // sheet because a commitment is a promise, not a debt.
      if (from < 5) {
        await m.createTable(commitmentsTable);
      }
      // v6 is additive: a credit limit on the accounts that have one. It is a
      // ceiling on borrowing, never a balance.
      if (from < 6) {
        await m.addColumn(accountsTable, accountsTable.creditLimitMinorUnits);
      }
    },
  );
}

/// Schema for the `accounts` table.
///
/// Each account carries a stable id, a type (cash/bank/wallet/savings/custom/
/// liability), an optional opening balance in integer minor units, and an
/// archive flag. Balances are always derived; no mutable balance column.
class AccountsTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get type => text()();
  TextColumn get kind => text()();
  TextColumn get currency => text()();
  IntColumn get openingMinorUnits => integer()();

  /// The borrowing ceiling on a credit or loan account. Null on accounts that
  /// have none, which is most of them.
  IntColumn get creditLimitMinorUnits => integer().nullable()();
  IntColumn get archived => integer().named('archived')();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Schema for the `categories` table.
class CategoriesTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get type => text()();
  TextColumn get icon => text()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Schema for the `transactions` table.
///
/// Each row is a single signed ledger entry. `signedAmount` is a signed integer
/// in minor currency units applied to `accountId`. Transfers, borrowing and
/// repayment produce two rows linked by `group`, each with the correct sign.
class TransactionsTable extends Table {
  TextColumn get id => text()();
  TextColumn get type => text()();
  IntColumn get signedAmount => integer()();
  TextColumn get currency => text()();
  IntColumn get date => integer()();
  TextColumn get accountId => text()();
  TextColumn get counterpartAccountId => text().nullable()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get group => text().nullable()();
  TextColumn get idempotencyKey => text().nullable().unique()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Schema for non-account assets such as gold, property or vehicles.
///
/// `quantity` is a **scaled integer** with 4 decimal places (see
/// `Asset.quantityDecimalDigits`), never a floating-point value. Financial
/// values are integer minor currency units. Purchase cost and date are
/// preserved independently from the valuation history.
class AssetsTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get type => text()();

  /// Quantity scaled by 10^4 (for example 50 grams is `500000`).
  IntColumn get quantity => integer()();
  TextColumn get unit => text()();
  IntColumn get purchaseCostMinorUnits => integer()();
  IntColumn get purchaseDate => integer()();
  TextColumn get currency => text()();
  TextColumn get notes => text().nullable()();
  IntColumn get archived => integer().named('archived')();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Append-only valuation history for an asset.
///
/// The latest row by [valuedAt] is the current market value; when no valuation
/// exists the asset purchase cost is used. A unique key on (assetId, valuedAt)
/// prevents duplicate daily valuations.
class AssetValuationsTable extends Table {
  TextColumn get id => text()();
  TextColumn get assetId => text()();
  IntColumn get valueMinorUnits => integer()();
  TextColumn get currency => text()();
  IntColumn get valuedAt => integer()();
  TextColumn get notes => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {assetId, valuedAt},
  ];
}

/// Idempotent XP event log. Total XP is always the sum of these rows.
class XpEventsTable extends Table {
  TextColumn get id => text()();
  TextColumn get eventKey => text().unique()();
  IntColumn get xp => integer()();
  TextColumn get source => text()();
  IntColumn get occurredAt => integer()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Persisted achievement unlocks. Definitions stay centralized in domain code.
class AchievementUnlocksTable extends Table {
  TextColumn get achievementId => text()();
  IntColumn get xpAwarded => integer()();
  IntColumn get unlockedAt => integer()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {achievementId};
}

/// One net worth reading per calendar day.
///
/// Written when the summary recomputes and on app start, keyed by [dayKey] so a
/// day can be captured many times and still count once. The columns are the
/// whole summary rather than the total alone, so a future screen can explain
/// which half moved without recomputing the past from data that has since
/// changed.
class NetWorthSnapshotsTable extends Table {
  TextColumn get id => text()();

  /// Local calendar day, `yyyy-mm-dd`. Unique.
  TextColumn get dayKey => text().unique()();

  IntColumn get capturedAt => integer()();
  IntColumn get netWorthMinorUnits => integer()();
  IntColumn get assetsMinorUnits => integer()();
  IntColumn get liabilitiesMinorUnits => integer()();
  IntColumn get commitmentsMinorUnits => integer()();
  TextColumn get currency => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Schema for `asset_contributions`.
///
/// One row per amount of money put into an asset, dated. Kept apart from
/// valuations because money in and value of the thing diverge: an asset can
/// gain or lose value without a penny being added.
class AssetContributionsTable extends Table {
  TextColumn get id => text()();
  TextColumn get assetId => text()();
  IntColumn get amountMinorUnits => integer()();
  TextColumn get currency => text()();
  IntColumn get contributedAt => integer()();
  TextColumn get note => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Schema for `commitments`: known future outflows that are not debts.
///
/// Rent for next month is a commitment; an unpaid loan balance is a liability.
/// They are stored apart because they are different things: a commitment
/// reduces what is available to spend and never touches net worth.
class CommitmentsTable extends Table {
  TextColumn get id => text()();
  TextColumn get label => text()();
  IntColumn get amountMinorUnits => integer()();
  TextColumn get currency => text()();
  TextColumn get kind => text()();

  /// The day it falls due. Null means the person has not set one, and the
  /// commitment then counts against what is available now rather than against
  /// a month it may not belong to.
  IntColumn get dueDate => integer().nullable()();
  IntColumn get recurring => integer()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}
