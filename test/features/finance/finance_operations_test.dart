import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/domain/entities/money.dart';
import 'package:qrsh/features/finance/domain/entities/transaction.dart';
import 'package:qrsh/features/finance/domain/usecases/finance_operations.dart';

import 'support/finance_test_fixture.dart';

/// Direct unit tests for the financial use cases.
///
/// These verify the signed-row contract that the ledger and every screen rely
/// on: income/expense/fee signs, paired transfer/borrowing/repayment groups,
/// input validation, and exact minor-unit persistence.
void main() {
  final date = DateTime(2026, 12, 10);

  late FinanceTestFixture fixture;

  setUp(() async {
    fixture = FinanceTestFixture.create();
    await fixture.seedAccount(
      id: 'cash',
      name: 'Cash',
      openingMinorUnits: 100000,
    );
    await fixture.seedAccount(
      id: 'bank',
      name: 'Bank',
      type: AccountType.bank,
      openingMinorUnits: 0,
    );
    await fixture.seedAccount(
      id: 'loan',
      name: 'Loan',
      type: AccountType.liability,
      kind: AccountKind.liability,
      openingMinorUnits: 0,
    );
  });

  tearDown(() async {
    await fixture.dispose();
  });

  group('single-row operations', () {
    test('AddIncome writes a positive signed amount', () async {
      final transaction = await AddIncome(fixture.repository)
          .call(accountId: 'cash', amountMinorUnits: 25000, date: date);

      expect(transaction.type, TransactionType.income);
      expect(transaction.signedAmount, 25000);
      expect(transaction.currency, Currency.egp);
      expect(transaction.accountId, 'cash');

      final stored = await fixture.repository.findTransaction(transaction.id);
      expect(stored?.signedAmount, 25000);
    });

    test('AddExpense writes a negative signed amount', () async {
      final transaction = await AddExpense(fixture.repository)
          .call(accountId: 'cash', amountMinorUnits: 8000, date: date);

      expect(transaction.type, TransactionType.expense);
      expect(transaction.signedAmount, -8000);
    });

    test('AddFee writes a negative amount with the fee type', () async {
      final transaction = await AddFee(fixture.repository)
          .call(accountId: 'cash', amountMinorUnits: 1500, date: date);

      expect(transaction.type, TransactionType.fee);
      expect(transaction.signedAmount, -1500);
    });

    test('requirePositive rejects zero and negative amounts', () {
      expect(() => requirePositive(0), throwsArgumentError);
      expect(() => requirePositive(-1), throwsArgumentError);
      expect(requirePositive(10), 10);
    });
  });

  group('paired operations', () {
    test(
      'AddTransfer writes two rows in one group with opposite signs',
      () async {
        final rows = await AddTransfer(fixture.repository).call(
          fromAccountId: 'cash',
          toAccountId: 'bank',
          amountMinorUnits: 40000,
          date: date,
        );

        expect(rows, hasLength(2));
        expect(rows[0].group, isNotNull);
        expect(rows[0].group, rows[1].group);
        expect(rows.map((t) => t.signedAmount), [-40000, 40000]);
        expect(rows.map((t) => t.type), everyElement(TransactionType.transfer));

        final stored = await fixture.repository.getTransactions();
        expect(stored.where((t) => t.group == rows[0].group), hasLength(2));
      },
    );

    test('AddTransfer rejects transferring to the same account', () async {
      expect(
        () => AddTransfer(fixture.repository).call(
          fromAccountId: 'cash',
          toAccountId: 'cash',
          amountMinorUnits: 1000,
          date: date,
        ),
        throwsArgumentError,
      );

      expect(await fixture.repository.getTransactions(), isEmpty);
    });

    test('AddBorrowing increases both the asset and the liability', () async {
      final rows = await AddBorrowing(fixture.repository).call(
        assetAccountId: 'cash',
        liabilityAccountId: 'loan',
        amountMinorUnits: 50000,
        date: date,
      );

      expect(rows, hasLength(2));
      expect(rows[0].group, rows[1].group);
      expect(rows.map((t) => t.signedAmount), [50000, 50000]);
      expect(rows.map((t) => t.type), everyElement(TransactionType.borrowing));
    });

    test('AddRepayment decreases both the asset and the liability', () async {
      final rows = await AddRepayment(fixture.repository).call(
        assetAccountId: 'cash',
        liabilityAccountId: 'loan',
        amountMinorUnits: 20000,
        date: date,
      );

      expect(rows, hasLength(2));
      expect(rows[0].group, rows[1].group);
      expect(rows.map((t) => t.signedAmount), [-20000, -20000]);
      expect(rows.map((t) => t.type), everyElement(TransactionType.repayment));
    });
  });

  group('account creation and idempotency', () {
    test('CreateAccount rejects an empty name', () async {
      expect(
        () =>
            CreateAccount(fixture.repository)
                .call(name: '   ', type: AccountType.cash),
        throwsArgumentError,
      );
    });

    test(
      'CreateAccount stores the opening balance exactly in minor units',
      () async {
        final account = await CreateAccount(fixture.repository).call(
          name: 'Savings',
          type: AccountType.savings,
          openingBalance: const Money(123456, Currency.egp),
        );

        expect(account.openingBalance.amount, 123456);
        expect(account.openingBalance.currency, Currency.egp);

        final stored = await fixture.repository.findAccount(account.id);
        expect(stored?.openingBalance.amount, 123456);
      },
    );

    test('an idempotency key supplied to a use case is preserved', () async {
      final transaction = await AddExpense(fixture.repository).call(
        accountId: 'cash',
        amountMinorUnits: 1000,
        date: date,
        idempotencyKey: 'client-key-1',
      );

      expect(transaction.idempotencyKey, 'client-key-1');

      final stored = await fixture.repository.findTransaction(transaction.id);
      expect(stored?.idempotencyKey, 'client-key-1');
    });
  });
}
