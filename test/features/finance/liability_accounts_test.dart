import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/domain/entities/money.dart';

import 'support/finance_test_fixture.dart';

void main() {
  group('a credit account', () {
    test(
      'is created as a liability, whatever the caller forgot to say',
      () async {
        final f = FinanceTestFixture.create();
        addTearDown(f.dispose);
        await f.settings.setDemoData(false);

        final card = await f.service.createAccount(
          name: 'Visa',
          type: AccountType.liability,
        );

        expect(card.kind, AccountKind.liability);
      },
    );

    test('spending on it lowers net worth and never raises it', () async {
      final f = FinanceTestFixture.create();
      addTearDown(f.dispose);
      await f.settings.setDemoData(false);
      final cash = await f.service.createAccount(
        name: 'Cash',
        type: AccountType.cash,
      );
      await f.service.addIncome(
        accountId: cash.id,
        categoryId: 'cat-income',
        amountMinorUnits: 100000,
      );
      final card = await f.service.createAccount(
        name: 'Visa',
        type: AccountType.liability,
        creditLimit: const Money(500000, Currency.egp),
      );

      final before = f.service.summary;
      await f.service.addExpense(
        accountId: card.id,
        categoryId: 'cat-expense',
        amountMinorUnits: 30000,
      );
      final after = f.service.summary;

      // 1,000.00 owned, 300.00 owed: net worth 700.00. Before the fix this read
      // 1,300.00, because a negative liability balance was being subtracted.
      expect(before.netWorth, const Money(100000, Currency.egp));
      expect(after.netWorth, const Money(70000, Currency.egp));
      expect(after.totalLiabilities, const Money(30000, Currency.egp));
      expect(after.totalAssets, const Money(100000, Currency.egp));
    });

    test('leaves cash and what is available to spend untouched', () async {
      final f = FinanceTestFixture.create();
      addTearDown(f.dispose);
      await f.settings.setDemoData(false);
      final cash = await f.service.createAccount(
        name: 'Cash',
        type: AccountType.cash,
      );
      await f.service.addIncome(
        accountId: cash.id,
        categoryId: 'cat-income',
        amountMinorUnits: 100000,
      );
      final card = await f.service.createAccount(
        name: 'Visa',
        type: AccountType.liability,
      );

      await f.service.addExpense(
        accountId: card.id,
        categoryId: 'cat-expense',
        amountMinorUnits: 30000,
      );

      expect(
        f.service.accountBalances[cash.id],
        const Money(100000, Currency.egp),
      );
      expect(
        f.service.summary.availableLiquidFunds,
        const Money(100000, Currency.egp),
      );
      // Credit capacity never joins what is available to spend.
      expect(
        f.service.summary.availableAfterCommitments,
        const Money(100000, Currency.egp),
      );
    });

    test(
      'reports limit, used and available as three separate figures',
      () async {
        final f = FinanceTestFixture.create();
        addTearDown(f.dispose);
        await f.settings.setDemoData(false);
        final card = await f.service.createAccount(
          name: 'Visa',
          type: AccountType.liability,
          creditLimit: const Money(500000, Currency.egp),
        );
        await f.service.addExpense(
          accountId: card.id,
          categoryId: 'cat-expense',
          amountMinorUnits: 120000,
        );

        final summary = f.service.summary;
        expect(summary.hasCreditLimit, isTrue);
        expect(summary.creditLimit, const Money(500000, Currency.egp));
        expect(summary.creditUsed, const Money(120000, Currency.egp));
        expect(summary.creditAvailable, const Money(380000, Currency.egp));
        // The available credit is capacity, not money: it is in none of the
        // figures that answer "what do I have".
        expect(summary.totalAssets, const Money(0, Currency.egp));
        expect(summary.availableLiquidFunds, const Money(0, Currency.egp));
      },
    );

    test('an account without a limit does not invent one', () async {
      final f = FinanceTestFixture.create();
      addTearDown(f.dispose);
      await f.settings.setDemoData(false);
      await f.service.createAccount(name: 'Cash', type: AccountType.cash);

      expect(f.service.summary.hasCreditLimit, isFalse);
      expect(f.service.summary.creditAvailable, const Money(0, Currency.egp));
    });
  });
}
