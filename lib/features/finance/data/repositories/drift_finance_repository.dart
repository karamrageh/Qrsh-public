import 'package:drift/drift.dart';

import '../../domain/entities/commitment.dart';
import '../../domain/entities/money.dart';
import '../../domain/entities/net_worth_snapshot.dart';

import '../../domain/entities/account.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/finance_repository.dart';
import '../../../../core/persistence/app_database.dart';
import '../persistence/finance_mappers.dart';

/// Drift-backed implementation of [FinanceRepository].
///
/// Durable, offline-first persistence. Multi-record operations are wrapped in
/// a single database transaction so they are atomic: they either fully succeed
/// or leave no partial state.
class DriftFinanceRepository implements FinanceRepository {
  DriftFinanceRepository(this._db);

  final AppDatabase _db;

  // -- Accounts ---------------------------------------------------------------
  @override
  Future<List<Account>> getAccounts() async {
    final rows = await _db.managers.accountsTable.get();
    return rows.map(FinanceMappers.toDomainAccount).toList();
  }

  @override
  Future<Account?> findAccount(String id) async {
    final row = await _db.managers.accountsTable
        .filter((t) => t.id.equals(id))
        .getSingleOrNull();
    return row == null ? null : FinanceMappers.toDomainAccount(row);
  }

  @override
  Future<void> saveAccount(Account account) async {
    final row = FinanceMappers.toRowAccount(account);
    await _db.managers.accountsTable.create(
      (o) => row,
      onConflict: DoNothing(),
    );
  }

  @override
  Future<void> updateAccount(Account account) async {
    final row = FinanceMappers.toRowAccount(account);
    await _db.managers.accountsTable.replace(row);
  }

  @override
  Future<void> archiveAccount(String id, {required bool archived}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.managers.accountsTable
        .filter((t) => t.id.equals(id))
        .update(
          (o) => o(archived: Value(archived ? 1 : 0), updatedAt: Value(now)),
        );
  }

  /// Permanently deletes an account only when no ledger row references it.
  ///
  /// Accounts with any history are rejected so a transaction can never be
  /// orphaned or silently detached. Callers should offer archiving instead.
  /// The history check and the delete run inside one database transaction, so
  /// a concurrent write cannot slip a ledger row between them.
  @override
  Future<void> deleteAccount(String id) async {
    await _db.transaction(() async {
      final historyCount = await countTransactionsForAccount(id);
      if (historyCount > 0) {
        throw StateError(
          'Cannot permanently delete account $id: $historyCount '
          'transaction(s) reference it. Archive the account instead.',
        );
      }
      await _db.managers.accountsTable.filter((t) => t.id.equals(id)).delete();
    });
  }

  @override
  Future<int> countTransactionsForAccount(String id) async {
    final primary = await _db.managers.transactionsTable
        .filter((t) => t.accountId.equals(id))
        .get();
    final counterpart = await _db.managers.transactionsTable
        .filter((t) => t.counterpartAccountId.equals(id))
        .get();
    return {
      ...primary.map((row) => row.id),
      ...counterpart.map((row) => row.id),
    }.length;
  }

  // -- Categories ------------------------------------------------------------
  @override
  Future<List<Category>> getCategories() async {
    final rows = await _db.managers.categoriesTable.get();
    return rows.map(FinanceMappers.toDomainCategory).toList();
  }

  @override
  Future<Category?> findCategory(String id) async {
    final row = await _db.managers.categoriesTable
        .filter((t) => t.id.equals(id))
        .getSingleOrNull();
    return row == null ? null : FinanceMappers.toDomainCategory(row);
  }

  @override
  Future<void> saveCategory(Category category) async {
    final row = FinanceMappers.toRowCategory(category);
    await _db.managers.categoriesTable.create(
      (o) => row,
      onConflict: DoNothing(),
    );
  }

  @override
  Future<void> deleteCategory(String id) async {
    await _db.managers.categoriesTable.filter((t) => t.id.equals(id)).delete();
  }

  // -- Transactions ----------------------------------------------------------
  @override
  Future<List<Transaction>> getTransactions() async {
    final rows = await _db.managers.transactionsTable.get();
    return rows.map(FinanceMappers.toDomainTransaction).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Future<Transaction?> findTransaction(String id) async {
    final row = await _db.managers.transactionsTable
        .filter((t) => t.id.equals(id))
        .getSingleOrNull();
    return row == null ? null : FinanceMappers.toDomainTransaction(row);
  }

  @override
  Future<void> saveTransaction(Transaction transaction) async {
    final row = FinanceMappers.toRowTransaction(transaction);
    await _db.managers.transactionsTable.create(
      (o) => row,
      onConflict: DoNothing(),
    );
  }

  @override
  Future<void> updateTransaction(Transaction transaction) async {
    final row = FinanceMappers.toRowTransaction(transaction);
    await _db.managers.transactionsTable.replace(row);
  }

  /// Deletes a transaction, or the complete paired operation it belongs to.
  ///
  /// A transfer, borrowing or repayment is stored as two rows sharing a
  /// `group`. Deleting one leg on its own would orphan the other leg and
  /// corrupt derived balances, so a grouped request deletes the whole group
  /// inside a single atomic transaction. If the group is incomplete (fewer
  /// than two rows) the deletion is rejected and no data is removed.
  @override
  Future<void> deleteTransaction(String id) async {
    await _db.transaction(() async {
      final row = await _db.managers.transactionsTable
          .filter((t) => t.id.equals(id))
          .getSingleOrNull();
      if (row == null) return;

      final group = row.group;
      if (group == null || group.isEmpty) {
        await _db.managers.transactionsTable
            .filter((t) => t.id.equals(id))
            .delete();
        return;
      }

      final groupRows = await _db.managers.transactionsTable
          .filter((t) => t.group.equals(group))
          .get();
      if (groupRows.length < 2) {
        throw StateError(
          'Cannot safely delete transaction $id: its group "$group" does not '
          'contain the full paired operation. No data was deleted.',
        );
      }

      await _db.managers.transactionsTable
          .filter((t) => t.group.equals(group))
          .delete();
    });
  }

  @override
  Future<void> saveTransactionGroup(List<Transaction> transactions) async {
    await _db.transaction(() async {
      for (final t in transactions) {
        final row = FinanceMappers.toRowTransaction(t);
        await _db.managers.transactionsTable.create(
          (o) => row,
          onConflict: DoNothing(),
        );
      }
    });
  }

  @override
  Future<void> seedDefaultCategories() async {
    final existing = await _db.managers.categoriesTable.get();
    if (existing.isNotEmpty) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final defaults = [
      CategoriesTableCompanion.insert(
        id: 'cat-income',
        name: 'Income',
        type: 'income',
        icon: '',
        createdAt: now,
      ),
      CategoriesTableCompanion.insert(
        id: 'cat-expense',
        name: 'Expense',
        type: 'expense',
        icon: '',
        createdAt: now,
      ),
      CategoriesTableCompanion.insert(
        id: 'cat-transfer',
        name: 'Transfer',
        type: 'transfer',
        icon: '',
        createdAt: now,
      ),
      CategoriesTableCompanion.insert(
        id: 'cat-fee',
        name: 'Fee',
        type: 'fee',
        icon: '',
        createdAt: now,
      ),
    ];
    await _db.managers.categoriesTable.bulkCreate((_) => defaults);
  }

  @override
  Future<void> saveNetWorthSnapshot(NetWorthSnapshot snapshot) async {
    await _db
        .into(_db.netWorthSnapshotsTable)
        .insertOnConflictUpdate(
          NetWorthSnapshotsTableCompanion.insert(
            id: snapshot.dayKey,
            dayKey: snapshot.dayKey,
            capturedAt: snapshot.capturedAt.millisecondsSinceEpoch,
            netWorthMinorUnits: snapshot.netWorth.amount,
            assetsMinorUnits: snapshot.totalAssets.amount,
            liabilitiesMinorUnits: snapshot.totalLiabilities.amount,
            commitmentsMinorUnits: snapshot.totalCommitments.amount,
            currency: snapshot.netWorth.currency.code,
          ),
        );
  }

  @override
  Future<List<NetWorthSnapshot>> getNetWorthSnapshots({int limit = 30}) async {
    final query = _db.select(_db.netWorthSnapshotsTable)
      ..orderBy([(t) => OrderingTerm.desc(t.capturedAt)])
      ..limit(limit);
    final rows = await query.get();
    return rows.reversed
        .map(
          (row) => NetWorthSnapshot(
            dayKey: row.dayKey,
            capturedAt: DateTime.fromMillisecondsSinceEpoch(row.capturedAt),
            netWorth: Money(row.netWorthMinorUnits, Currency.egp),
            totalAssets: Money(row.assetsMinorUnits, Currency.egp),
            totalLiabilities: Money(row.liabilitiesMinorUnits, Currency.egp),
            totalCommitments: Money(row.commitmentsMinorUnits, Currency.egp),
          ),
        )
        .toList(growable: false);
  }

  // -- Commitments -----------------------------------------------------------
  @override
  Future<List<Commitment>> getCommitments() async {
    final rows = await _db.managers.commitmentsTable.get();
    return rows.map(_toCommitment).toList()..sort((a, b) {
      final left = a.dueDate;
      final right = b.dueDate;
      if (left == null && right == null) return a.label.compareTo(b.label);
      if (left == null) return 1;
      if (right == null) return -1;
      return left.compareTo(right);
    });
  }

  @override
  Future<void> saveCommitment(Commitment commitment) async {
    await _db.managers.commitmentsTable.create(
      (row) => row(
        id: commitment.id,
        label: commitment.label,
        amountMinorUnits: commitment.amount.amount,
        currency: commitment.amount.currency.code,
        kind: commitment.kind.name,
        dueDate: Value(commitment.dueDate?.millisecondsSinceEpoch),
        recurring: commitment.recurring ? 1 : 0,
        createdAt: DateTime.now().millisecondsSinceEpoch,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  @override
  Future<void> updateCommitment(Commitment commitment) async {
    await _db.managers.commitmentsTable
        .filter((t) => t.id.equals(commitment.id))
        .update(
          (row) => row(
            label: Value(commitment.label),
            amountMinorUnits: Value(commitment.amount.amount),
            currency: Value(commitment.amount.currency.code),
            kind: Value(commitment.kind.name),
            dueDate: Value(commitment.dueDate?.millisecondsSinceEpoch),
            recurring: Value(commitment.recurring ? 1 : 0),
            updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
          ),
        );
  }

  @override
  Future<void> deleteCommitment(String id) async {
    await _db.managers.commitmentsTable.filter((t) => t.id.equals(id)).delete();
  }

  Commitment _toCommitment(CommitmentsTableData row) {
    return Commitment(
      id: row.id,
      label: row.label,
      amount: Money(row.amountMinorUnits, Currency.fromCode(row.currency)),
      kind: CommitmentKind.values.firstWhere(
        (value) => value.name == row.kind,
        orElse: () => CommitmentKind.other,
      ),
      dueDate: row.dueDate == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row.dueDate!),
      recurring: row.recurring != 0,
    );
  }
}
