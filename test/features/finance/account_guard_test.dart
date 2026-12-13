import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/finance/domain/finance_errors.dart';

import 'support/finance_test_fixture.dart';

void main() {
  group('Writes refuse a deleted account', () {
    test(
      'an expense against a deleted account is refused and not written',
      () async {
        final fixture = FinanceTestFixture.create();
        await fixture.settings.load();
        await fixture.seedAccount(id: 'acc-cash', name: 'Cash');
        await fixture.service.initialize();
        addTearDown(fixture.dispose);

        await fixture.service.deleteAccount('acc-cash');

        await expectLater(
          fixture.service.addExpense(
            accountId: 'acc-cash',
            categoryId: 'cat-expense',
            amountMinorUnits: 25000,
          ),
          throwsA(isA<AccountNotFoundException>()),
        );
        expect(await fixture.repository.getTransactions(), isEmpty);
      },
    );

    test('an income against a deleted account is refused', () async {
      final fixture = FinanceTestFixture.create();
      await fixture.settings.load();
      await fixture.seedAccount(id: 'acc-cash', name: 'Cash');
      await fixture.service.initialize();
      addTearDown(fixture.dispose);

      await fixture.service.deleteAccount('acc-cash');

      await expectLater(
        fixture.service.addIncome(
          accountId: 'acc-cash',
          categoryId: 'cat-income',
          amountMinorUnits: 500000,
        ),
        throwsA(isA<AccountNotFoundException>()),
      );
      expect(await fixture.repository.getTransactions(), isEmpty);
    });

    test('a transfer is refused when either side is gone', () async {
      final fixture = FinanceTestFixture.create();
      await fixture.settings.load();
      await fixture.seedAccount(id: 'acc-cash', name: 'Cash');
      await fixture.seedAccount(id: 'acc-bank', name: 'Bank');
      await fixture.service.initialize();
      addTearDown(fixture.dispose);

      await fixture.service.deleteAccount('acc-bank');

      await expectLater(
        fixture.service.addTransfer(
          fromAccountId: 'acc-cash',
          toAccountId: 'acc-bank',
          amountMinorUnits: 10000,
        ),
        throwsA(isA<AccountNotFoundException>()),
      );
      expect(await fixture.repository.getTransactions(), isEmpty);
    });

    test('a real account still records the expense', () async {
      final fixture = FinanceTestFixture.create();
      await fixture.settings.load();
      await fixture.seedAccount(id: 'acc-cash', name: 'Cash');
      await fixture.service.initialize();
      addTearDown(fixture.dispose);

      await fixture.service.addExpense(
        accountId: 'acc-cash',
        categoryId: 'cat-expense',
        amountMinorUnits: 25000,
      );

      final transactions = await fixture.repository.getTransactions();
      expect(transactions, hasLength(1));
      expect(transactions.single.accountId, 'acc-cash');
    });
  });
}
