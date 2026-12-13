import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/domain/entities/money.dart';
import 'package:qrsh/features/finance/domain/entities/transaction.dart';
import 'package:qrsh/features/finance/domain/ledger/finance_ledger.dart';

Account _account({
  required String id,
  AccountType type = AccountType.cash,
  AccountKind kind = AccountKind.asset,
  int opening = 0,
  Currency currency = Currency.egp,
  bool archived = false,
}) {
  return Account(
    id: id,
    name: id,
    type: type,
    kind: kind,
    currency: currency,
    openingBalance: Money(opening, currency),
    archived: archived,
    createdAt: DateTime(2026, 1, 1),
  );
}

Transaction _txn({
  required String id,
  required TransactionType type,
  required int amount,
  required String accountId,
  DateTime? date,
  Currency currency = Currency.egp,
  String? group,
  String? counterpartAccountId,
}) {
  return Transaction(
    id: id,
    type: type,
    signedAmount: amount,
    currency: currency,
    date: date ?? DateTime(2026, 12, 10),
    accountId: accountId,
    counterpartAccountId: counterpartAccountId,
    group: group,
    createdAt: DateTime(2026, 12, 10),
  );
}

/// Direct unit tests for the pure-Dart accounting engine.
///
/// These lock the derivation rules that every screen and persistence test
/// relies on: balances, assets, liabilities, net worth, liquid funds, monthly
/// flow and the multi-currency safeguard.
void main() {
  final month = DateTime(2026, 12, 1);

  group('FinanceLedger balances', () {
    test('balanceOf adds signed transactions to the opening balance', () {
      final account = _account(id: 'a', opening: 100000);
      final transactions = [
        _txn(
          id: 't1',
          type: TransactionType.income,
          amount: 25000,
          accountId: 'a',
        ),
        _txn(
          id: 't2',
          type: TransactionType.expense,
          amount: -8000,
          accountId: 'a',
        ),
      ];

      final balance = FinanceLedger.balanceOf(account, transactions);

      expect(balance.amount, 117000);
      expect(balance.currency, Currency.egp);
    });

    test('balanceOf ignores transactions on other accounts', () {
      final account = _account(id: 'a', opening: 1000);
      final transactions = [
        _txn(
          id: 't1',
          type: TransactionType.income,
          amount: 5000,
          accountId: 'b',
        ),
      ];

      expect(FinanceLedger.balanceOf(account, transactions).amount, 1000);
    });
  });

  group('FinanceLedger totals', () {
    test('totalAssets sums non-archived asset accounts only', () {
      final accounts = [
        _account(id: 'cash', opening: 100000),
        _account(id: 'bank', type: AccountType.bank, opening: 50000),
        _account(
          id: 'savings',
          type: AccountType.savings,
          opening: 999,
          archived: true,
        ),
      ];

      expect(FinanceLedger.totalAssets(accounts, const []).amount, 150000);
    });

    test('totalLiabilities sums non-archived liability accounts only', () {
      final accounts = [
        _account(id: 'cash', opening: 100000),
        _account(
          id: 'loan',
          type: AccountType.liability,
          kind: AccountKind.liability,
          opening: 70000,
        ),
      ];

      expect(FinanceLedger.totalLiabilities(accounts, const []).amount, 70000);
    });

    test('netWorth is total assets minus total liabilities', () {
      final accounts = [
        _account(id: 'cash', opening: 100000),
        _account(id: 'bank', type: AccountType.bank, opening: 50000),
        _account(
          id: 'loan',
          type: AccountType.liability,
          kind: AccountKind.liability,
          opening: 70000,
        ),
      ];

      expect(FinanceLedger.netWorth(accounts, const []).amount, 80000);
    });

    test(
      'availableLiquidFunds includes only cash, bank, wallet and savings',
      () {
        final accounts = [
          _account(id: 'cash', opening: 100),
          _account(id: 'bank', type: AccountType.bank, opening: 200),
          _account(id: 'wallet', type: AccountType.wallet, opening: 300),
          _account(id: 'savings', type: AccountType.savings, opening: 400),
          _account(id: 'custom', type: AccountType.custom, opening: 5000),
          _account(
            id: 'loan',
            type: AccountType.liability,
            kind: AccountKind.liability,
            opening: 900,
          ),
        ];

        expect(
          FinanceLedger.availableLiquidFunds(accounts, const []).amount,
          1000,
        );
      },
    );

    test('archived accounts are excluded from totals', () {
      final accounts = [
        _account(id: 'active', opening: 500),
        _account(id: 'archived', opening: 1000, archived: true),
      ];

      expect(FinanceLedger.totalAssets(accounts, const []).amount, 500);
      expect(
        FinanceLedger.availableLiquidFunds(accounts, const []).amount,
        500,
      );
    });
  });

  group('FinanceLedger monthly flow', () {
    test('monthlyFlow only counts transactions inside the given month', () {
      final transactions = [
        _txn(
          id: 'dec-income',
          type: TransactionType.income,
          amount: 1000,
          accountId: 'a',
          date: DateTime(2026, 12, 3),
        ),
        _txn(
          id: 'dec-expense',
          type: TransactionType.expense,
          amount: -200,
          accountId: 'a',
          date: DateTime(2026, 12, 4),
        ),
        _txn(
          id: 'nov-income',
          type: TransactionType.income,
          amount: 5000,
          accountId: 'a',
          date: DateTime(2026, 11, 20),
        ),
      ];

      final flow = FinanceLedger.monthlyFlow(transactions, month);

      expect(flow.income.amount, 1000);
      expect(flow.expenses.amount, 200);
    });

    test('fees count as expenses', () {
      final transactions = [
        _txn(
          id: 'fee',
          type: TransactionType.fee,
          amount: -300,
          accountId: 'a',
          date: DateTime(2026, 12, 5),
        ),
      ];

      expect(
        FinanceLedger.monthlyFlow(transactions, month).expenses.amount,
        300,
      );
    });

    test('a transfer is neutral for net worth and monthly flow', () {
      final accounts = [
        _account(id: 'a', opening: 1000),
        _account(id: 'b', opening: 0),
      ];
      final transactions = [
        _txn(
          id: 'from',
          type: TransactionType.transfer,
          amount: -400,
          accountId: 'a',
          group: 'g1',
          counterpartAccountId: 'b',
        ),
        _txn(
          id: 'to',
          type: TransactionType.transfer,
          amount: 400,
          accountId: 'b',
          group: 'g1',
          counterpartAccountId: 'a',
        ),
      ];

      final flow = FinanceLedger.monthlyFlow(transactions, month);

      expect(FinanceLedger.netWorth(accounts, transactions).amount, 1000);
      expect(flow.income.amount, 0);
      expect(flow.expenses.amount, 0);
    });

    test('netCashFlow equals income minus expenses', () {
      final transactions = [
        _txn(
          id: 'income',
          type: TransactionType.income,
          amount: 1000,
          accountId: 'a',
          date: DateTime(2026, 12, 2),
        ),
        _txn(
          id: 'expense',
          type: TransactionType.expense,
          amount: -300,
          accountId: 'a',
          date: DateTime(2026, 12, 3),
        ),
      ];

      expect(FinanceLedger.netCashFlow(transactions, month).amount, 700);
    });
  });

  group('FinanceLedger summary', () {
    test('summary matches the individual calculations', () {
      final accounts = [
        _account(id: 'cash', opening: 100000),
        _account(
          id: 'loan',
          type: AccountType.liability,
          kind: AccountKind.liability,
          opening: 40000,
        ),
      ];
      final transactions = [
        _txn(
          id: 'income',
          type: TransactionType.income,
          amount: 5000,
          accountId: 'cash',
          date: DateTime(2026, 12, 2),
        ),
        _txn(
          id: 'expense',
          type: TransactionType.expense,
          amount: -1500,
          accountId: 'cash',
          date: DateTime(2026, 12, 3),
        ),
      ];

      final summary = FinanceLedger.summary(accounts, transactions, month);

      expect(
        summary.totalAssets,
        FinanceLedger.totalAssets(accounts, transactions),
      );
      expect(
        summary.totalLiabilities,
        FinanceLedger.totalLiabilities(accounts, transactions),
      );
      expect(summary.netWorth, FinanceLedger.netWorth(accounts, transactions));
      expect(
        summary.availableLiquidFunds,
        FinanceLedger.availableLiquidFunds(accounts, transactions),
      );
      expect(summary.monthlyIncome.amount, 5000);
      expect(summary.monthlyExpenses.amount, 1500);
      expect(summary.netCashFlow.amount, 3500);
    });
  });

  group('FinanceLedger multi-currency safeguard', () {
    test('combining balances from different currencies throws', () {
      final accounts = [
        _account(id: 'egp', opening: 100),
        _account(id: 'usd', currency: Currency.fromCode('USD'), opening: 100),
      ];

      expect(
        () => FinanceLedger.totalAssets(accounts, const []),
        throwsArgumentError,
      );
    });
  });
}
