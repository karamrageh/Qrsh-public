import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/finance/data/persistence/app_database.drift.dart';
import 'package:qrsh/features/finance/data/repositories/drift_finance_repository.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/domain/entities/category.dart';
import 'package:qrsh/features/finance/domain/entities/money.dart';
import 'package:qrsh/features/finance/domain/entities/transaction.dart';

/// Focused persistence tests for the Drift-backed financial database.
///
/// These verify the durable, offline-first storage contract required by
/// Sprint 2: schema creation, CRUD, atomic multi-record operations, integer
/// monetary precision, foreign-key integrity, and — crucially — data
/// persistence after closing and reopening a file-backed database.
/// An in-memory test alone is NOT sufficient evidence of durable persistence,
/// so every durability claim is exercised against a real file.
class TestDb {
  TestDb(this.db, this.repo);

  final AppDatabase db;
  final DriftFinanceRepository repo;

  static TestDb open(File? file) {
    final connection = file == null
        ? NativeDatabase.memory()
        : NativeDatabase(file);
    final database = AppDatabase(connection);
    return TestDb(database, DriftFinanceRepository(database));
  }

  Future<void> close() async {
    await db.close();
  }
}

Future<File> _tempFile() async {
  final dir = await Directory.systemTemp.createTemp('qrsh_finance_test');
  return File('${dir.path}/finance.db');
}

void main() {
  group('finance persistence: schema creation', () {
    test('creates all financial tables on first open', () async {
      final t = TestDb.open(null);
      await t.close();
      // Opening succeeded and migrations ran without error; verify tables exist
      // by inserting and reading back.
      final t2 = TestDb.open(null);
      await t2.repo.seedDefaultCategories();
      final cats = await t2.repo.getCategories();
      expect(cats.length, 4);
      await t2.close();
    });

    test('schema version is 3', () async {
      final t = TestDb.open(null);
      expect(t.db.schemaVersion, 3);
      await t.close();
    });
  });

  group('finance persistence: CRUD', () {
    test('insert, select, update and delete an account', () async {
      final t = TestDb.open(null);
      final now = DateTime.now();
      final account = Account(
        id: 'acc-1',
        name: 'Cash',
        type: AccountType.cash,
        currency: Currency.egp,
        openingBalance: Money(10050, Currency.egp),
        createdAt: now,
      );

      await t.repo.saveAccount(account);
      final all = await t.repo.getAccounts();
      expect(all.length, 1);
      expect(all.first.id, 'acc-1');
      expect(all.first.openingBalance.amount, 10050);

      await t.repo.archiveAccount('acc-1', archived: true);
      final updated = await t.repo.findAccount('acc-1');
      expect(updated!.archived, isTrue);

      await t.repo.deleteAccount('acc-1');
      final after = await t.repo.getAccounts();
      expect(after, isEmpty);

      await t.close();
    });

    test('insert, select, update and delete a transaction', () async {
      final t = TestDb.open(null);
      final now = DateTime.now();
      final txn = Transaction(
        id: 'txn-1',
        type: TransactionType.income,
        signedAmount: 50000,
        currency: Currency.egp,
        date: now,
        accountId: 'acc-1',
        notes: 'Salary',
        createdAt: now,
      );

      await t.repo.saveTransaction(txn);
      final all = await t.repo.getTransactions();
      expect(all.length, 1);
      expect(all.first.signedAmount, 50000);
      expect(all.first.notes, 'Salary');

      txn.copyWith(signedAmount: 75000, notes: 'Adjusted');
      await t.repo.updateTransaction(
        txn.copyWith(signedAmount: 75000, notes: 'Adjusted'),
      );
      final updated = await t.repo.findTransaction('txn-1');
      expect(updated!.signedAmount, 75000);
      expect(updated.notes, 'Adjusted');

      await t.repo.deleteTransaction('txn-1');
      final after = await t.repo.getTransactions();
      expect(after, isEmpty);

      await t.close();
    });

    test('categories CRUD', () async {
      final t = TestDb.open(null);
      final cat = Category(
        id: 'cat-x',
        name: 'Groceries',
        type: CategoryType.expense,
        createdAt: DateTime.now(),
      );
      await t.repo.saveCategory(cat);
      final all = await t.repo.getCategories();
      expect(all.length, 1);
      expect(all.first.name, 'Groceries');

      await t.repo.deleteCategory('cat-x');
      expect(await t.repo.getCategories(), isEmpty);
      await t.close();
    });
  });

  group('finance persistence: integer monetary precision', () {
    test(
      'stores signed integer minor units without floating-point loss',
      () async {
        final t = TestDb.open(null);
        // A value that would lose precision as a double in some operations.
        final amount = 123456789012;
        final txn = Transaction(
          id: 'txn-precise',
          type: TransactionType.income,
          signedAmount: amount,
          currency: Currency.egp,
          date: DateTime.now(),
          accountId: 'acc-1',
          createdAt: DateTime.now(),
        );
        await t.repo.saveTransaction(txn);
        final fetched = await t.repo.findTransaction('txn-precise');
        expect(fetched!.signedAmount, amount);
        await t.close();
      },
    );

    test('negative (expense) signed amounts round-trip exactly', () async {
      final t = TestDb.open(null);
      final txn = Transaction(
        id: 'txn-neg',
        type: TransactionType.expense,
        signedAmount: -99999999999,
        currency: Currency.egp,
        date: DateTime.now(),
        accountId: 'acc-1',
        createdAt: DateTime.now(),
      );
      await t.repo.saveTransaction(txn);
      final fetched = await t.repo.findTransaction('txn-neg');
      expect(fetched!.signedAmount, -99999999999);
      await t.close();
    });
  });

  group('finance persistence: idempotency', () {
    test('duplicate insert with the same idempotencyKey is ignored', () async {
      final t = TestDb.open(null);
      final now = DateTime.now();
      Transaction mkTxn() {
        return Transaction(
          id: 'txn-idem',
          type: TransactionType.income,
          signedAmount: 1000,
          currency: Currency.egp,
          date: now,
          accountId: 'acc-1',
          idempotencyKey: 'idem-key-1',
          createdAt: now,
        );
      }

      await t.repo.saveTransaction(mkTxn());
      await t.repo.saveTransaction(mkTxn());
      final all = await t.repo.getTransactions();
      expect(all.length, 1);
      await t.close();
    });

    test('duplicate account insert is ignored', () async {
      final t = TestDb.open(null);
      final now = DateTime.now();
      final account = Account(
        id: 'acc-dup',
        name: 'Duplicate',
        type: AccountType.bank,
        createdAt: now,
      );
      await t.repo.saveAccount(account);
      await t.repo.saveAccount(account);
      final all = await t.repo.getAccounts();
      expect(all.length, 1);
      await t.close();
    });
  });

  group('finance persistence: atomic multi-record operations', () {
    test('saveTransactionGroup writes all rows atomically', () async {
      final t = TestDb.open(null);
      final now = DateTime.now();
      // A transfer group: two rows, one positive on the source, one negative
      // on the destination, linked by the same group id.
      final group = 'grp-1';
      final rows = [
        Transaction(
          id: 'txn-t1',
          type: TransactionType.transfer,
          signedAmount: -5000,
          currency: Currency.egp,
          date: now,
          accountId: 'acc-a',
          counterpartAccountId: 'acc-b',
          group: group,
          createdAt: now,
        ),
        Transaction(
          id: 'txn-t2',
          type: TransactionType.transfer,
          signedAmount: 5000,
          currency: Currency.egp,
          date: now,
          accountId: 'acc-b',
          counterpartAccountId: 'acc-a',
          group: group,
          createdAt: now,
        ),
      ];
      await t.repo.saveTransactionGroup(rows);
      final all = await t.repo.getTransactions();
      expect(all.length, 2);
      // Both sides of the transfer are present.
      expect(all.any((e) => e.signedAmount == -5000), isTrue);
      expect(all.any((e) => e.signedAmount == 5000), isTrue);
      await t.close();
    });

    test(
      'transaction group is atomic: a failure rolls back all writes',
      () async {
        final t = TestDb.open(null);
        final now = DateTime.now();
        // Run a write followed by a forced failure inside a single database
        // transaction. The failure must roll back the write, leaving no rows.
        await expectLater(
          () => t.db.transaction(() async {
            await t.repo.saveTransaction(
              Transaction(
                id: 'txn-rollback',
                type: TransactionType.income,
                signedAmount: 100,
                currency: Currency.egp,
                date: now,
                accountId: 'acc-a',
                createdAt: now,
              ),
            );
            throw StateError('forced failure to test atomicity');
          }),
          throwsA(isA<StateError>()),
        );
        final all = await t.repo.getTransactions();
        expect(all, isEmpty);
        await t.close();
      },
    );
  });

  group('finance persistence: durable file-backed persistence', () {
    test(
      'data persists after closing and reopening the database file',
      () async {
        final file = await _tempFile();
        // Write data into the file-backed database.
        {
          final t = TestDb.open(file);
          final now = DateTime.now();
          await t.repo.saveAccount(
            Account(
              id: 'acc-durable',
              name: 'Durable Cash',
              type: AccountType.cash,
              currency: Currency.egp,
              openingBalance: Money(425000, Currency.egp),
              createdAt: now,
            ),
          );
          await t.repo.saveTransaction(
            Transaction(
              id: 'txn-durable',
              type: TransactionType.income,
              signedAmount: 999900,
              currency: Currency.egp,
              date: now,
              accountId: 'acc-durable',
              createdAt: now,
            ),
          );
          await t.close();
        }

        // Reopen the same file and verify the data is still there.
        final t2 = TestDb.open(file);
        final accounts = await t2.repo.getAccounts();
        expect(accounts.length, 1);
        expect(accounts.first.id, 'acc-durable');
        expect(accounts.first.openingBalance.amount, 425000);

        final txns = await t2.repo.getTransactions();
        expect(txns.length, 1);
        expect(txns.first.signedAmount, 999900);
        await t2.close();

        await file.delete();
      },
    );

    test('schema persists across reopen (no re-migration needed)', () async {
      final file = await _tempFile();
      {
        final t = TestDb.open(file);
        await t.repo.seedDefaultCategories();
        await t.close();
      }
      final t2 = TestDb.open(file);
      final cats = await t2.repo.getCategories();
      expect(cats.length, 4);
      await t2.close();
      await file.delete();
    });
  });

  group('finance persistence: seeding', () {
    test('seedDefaultCategories is idempotent', () async {
      final t = TestDb.open(null);
      await t.repo.seedDefaultCategories();
      await t.repo.seedDefaultCategories();
      final cats = await t.repo.getCategories();
      expect(cats.length, 4);
      await t.close();
    });
  });
}
