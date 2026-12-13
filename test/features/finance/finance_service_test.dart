import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/finance_test_fixture.dart';

/// Direct tests for [FinanceService]: initialization, reactive summary
/// updates, demo isolation, demo formatting and disposal.
void main() {
  late FinanceTestFixture fixture;

  setUp(() {
    fixture = FinanceTestFixture.create();
  });

  tearDown(() async {
    await fixture.dispose();
  });

  test(
    'initialize loads accounts, default categories and transactions',
    () async {
      await fixture.seedAccount(
        id: 'cash',
        name: 'Cash',
        openingMinorUnits: 100000,
      );

      await fixture.service.initialize();

      expect(fixture.service.isInitialized, isTrue);
      expect(fixture.service.isLoading, isFalse);
      expect(fixture.service.accounts, hasLength(1));
      expect(fixture.service.accounts.single.id, 'cash');
      expect(fixture.service.categories, hasLength(4));
      expect(
        fixture.service.categories.map((c) => c.id),
        containsAll(['cat-income', 'cat-expense', 'cat-transfer', 'cat-fee']),
      );
      expect(fixture.service.transactions, isEmpty);
      expect(fixture.service.summary.availableLiquidFunds.amount, 100000);
    },
  );

  test('addExpense refreshes the summary immediately', () async {
    await fixture.seedAccount(
      id: 'cash',
      name: 'Cash',
      openingMinorUnits: 100000,
    );
    await fixture.service.initialize();

    await fixture.service.addExpense(
      accountId: 'cash',
      categoryId: 'cat-expense',
      amountMinorUnits: 8000,
    );

    expect(fixture.service.transactions, hasLength(1));
    expect(fixture.service.summary.monthlyExpenses.amount, 8000);
    expect(fixture.service.summary.netCashFlow.amount, -8000);
    expect(fixture.service.summary.availableLiquidFunds.amount, 92000);
  });

  test('initialize never seeds demo accounts or demo transactions', () async {
    await fixture.service.initialize();

    expect(fixture.service.accounts, isEmpty);
    expect(fixture.service.transactions, isEmpty);
    expect(fixture.service.summary.netWorth.amount, 0);
  });

  test('demoValues returns every expected key with formatted values', () {
    final values = fixture.service.demoValues(const Locale('en'), 'EGP');

    expect(
      values.keys,
      containsAll([
        'netWorth',
        'totalBalance',
        'income',
        'expenses',
        'assets',
        'liabilities',
        'liquid',
        'netCashFlow',
      ]),
    );
    expect(values['totalBalance'], contains('103,430.00'));
    // Net worth is assets minus real liabilities. Rent and internet are
    // commitments, not debts, so nothing is subtracted: 128,430.00.
    //
    // This assertion used to read 121,480.00, which was assets minus next
    // month's bills. The founder ruled that a commitment is not a liability,
    // so the expectation moved with the definition rather than the definition
    // moving to keep the test green.
    expect(values['netWorth'], contains('128,430.00'));
    expect(values['liabilities'], contains('0.00'));
    expect(fixture.service.demoSummary.totalCommitments.amount, 695000);
  });

  test('dispose closes the database without throwing', () async {
    await fixture.service.initialize();

    expect(fixture.dispose, returnsNormally);

    await expectLater(
      fixture.database.managers.accountsTable.get(),
      throwsA(anything),
    );
  });
}
