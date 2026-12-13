import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/domain/entities/money.dart';
import 'package:qrsh/features/finance/domain/entities/transaction.dart';
import 'package:qrsh/features/finance/domain/usecases/finance_operations.dart';

import 'support/finance_test_fixture.dart';

/// Tests for paired-operation deletion integrity (QRSH-FIX-001).
///
/// A transfer, borrowing or repayment is one logical operation stored as two
/// rows sharing a `group`. Deleting either leg must remove the whole group
/// atomically, never leaving an orphaned counterpart that corrupts balances.
void main() {
  final date = DateTime(2026, 12, 10);

  late FinanceTestFixture fixture;

  setUp(() async {
    fixture = FinanceTestFixture.create();
    await fixture.seedAccount(id: 'cash', openingMinorUnits: 100000);
    await fixture.seedAccount(id: 'bank', type: AccountType.bank);
    await fixture.seedAccount(
      id: 'loan',
      type: AccountType.liability,
      kind: AccountKind.liability,
    );
  });

  tearDown(() async {
    await fixture.dispose();
  });

  Future<List<Transaction>> groupedRows(String group) async {
    final all = await fixture.repository.getTransactions();
    return all.where((t) => t.group == group).toList();
  }

  test('deleting one transfer leg deletes both legs', () async {
    final rows = await AddTransfer(fixture.repository).call(
      fromAccountId: 'cash',
      toAccountId: 'bank',
      amountMinorUnits: 40000,
      date: date,
    );
    final group = rows.first.group!;

    await fixture.repository.deleteTransaction(rows.first.id);

    expect(await groupedRows(group), isEmpty);
    expect(await fixture.repository.getTransactions(), isEmpty);
  });

  test('deleting one borrowing leg deletes both legs', () async {
    final rows = await AddBorrowing(fixture.repository).call(
      assetAccountId: 'cash',
      liabilityAccountId: 'loan',
      amountMinorUnits: 50000,
      date: date,
    );
    final group = rows.first.group!;

    await fixture.repository.deleteTransaction(rows.last.id);

    expect(await groupedRows(group), isEmpty);
  });

  test('deleting one repayment leg deletes both legs', () async {
    final rows = await AddRepayment(fixture.repository).call(
      assetAccountId: 'cash',
      liabilityAccountId: 'loan',
      amountMinorUnits: 20000,
      date: date,
    );
    final group = rows.first.group!;

    await fixture.repository.deleteTransaction(rows.first.id);

    expect(await groupedRows(group), isEmpty);
  });

  test('deleting an ungrouped transaction removes only that row', () async {
    final single = await AddExpense(fixture.repository)
        .call(accountId: 'cash', amountMinorUnits: 1000, date: date);
    final other = await AddIncome(fixture.repository)
        .call(accountId: 'cash', amountMinorUnits: 2000, date: date);

    await fixture.repository.deleteTransaction(single.id);

    expect(await fixture.repository.findTransaction(single.id), isNull);
    expect(await fixture.repository.findTransaction(other.id), isNotNull);
  });

  test('an incomplete group is rejected and preserved', () async {
    final orphan = Transaction(
      id: 'orphan-leg',
      type: TransactionType.transfer,
      signedAmount: -5000,
      currency: Currency.egp,
      date: date,
      accountId: 'cash',
      counterpartAccountId: 'bank',
      group: 'broken-group',
      createdAt: date,
    );
    await fixture.repository.saveTransaction(orphan);

    await expectLater(
      fixture.repository.deleteTransaction(orphan.id),
      throwsStateError,
    );

    final stored = await fixture.repository.findTransaction(orphan.id);
    expect(stored, isNotNull);
    expect(stored?.group, 'broken-group');
  });

  test('a group deletion leaves no partial state', () async {
    final rows = await AddTransfer(fixture.repository).call(
      fromAccountId: 'cash',
      toAccountId: 'bank',
      amountMinorUnits: 25000,
      date: date,
    );
    final group = rows.first.group!;
    final before = await fixture.repository.getTransactions();
    expect(before, hasLength(2));

    await fixture.repository.deleteTransaction(rows.last.id);

    final after = await fixture.repository.getTransactions();
    expect(after, isEmpty);
    expect(await groupedRows(group), isEmpty);
  });
}
