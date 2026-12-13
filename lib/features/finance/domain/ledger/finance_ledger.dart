/// Pure-Dart accounting engine.
///
/// Balances and financial summaries are **derived** from opening balances plus
/// signed transactions. No balance is stored independently, so the ledger can
/// never drift from the transaction record.
library;

import '../entities/account.dart';
import '../entities/asset.dart';
import '../entities/commitment.dart';
import '../entities/money.dart';
import '../entities/transaction.dart';
import 'commitment_ledger.dart';

/// Derived balance of a single account.
class AccountBalance {
  const AccountBalance({required this.account, required this.balance});

  final Account account;
  final Money balance;

  bool get isArchived => account.archived;
}

/// Aggregate financial figures for the dashboard.
class FinanceSummary {
  const FinanceSummary({
    required this.totalAssets,
    required this.totalLiabilities,
    required this.netWorth,
    required this.availableLiquidFunds,
    required this.monthlyIncome,
    required this.monthlyExpenses,
    required this.netCashFlow,
    this.totalCommitments = const Money(0, Currency.egp),
    this.creditLimit = const Money(0, Currency.egp),
    this.creditUsed = const Money(0, Currency.egp),
    this.creditAvailable = const Money(0, Currency.egp),
    this.hasCreditLimit = false,
  });

  final Money totalAssets;
  final Money totalLiabilities;
  final Money netWorth;
  final Money availableLiquidFunds;
  final Money monthlyIncome;
  final Money monthlyExpenses;
  final Money netCashFlow;

  /// Known future outflows: rent, utilities, subscriptions, instalments.
  ///
  /// Deliberately **not** part of [netWorth]. A commitment is money promised,
  /// not money owed, so subtracting it from the balance sheet understates what
  /// the user owns. It reduces [availableAfterCommitments] instead.
  final Money totalCommitments;

  /// The borrowing ceiling across accounts that have one. Not money: it never
  /// enters a balance, net worth, or what is available to spend.
  final Money creditLimit;

  /// How much of that ceiling is already borrowed.
  final Money creditUsed;

  /// What could still be borrowed. Stated as borrowing capacity, never as a
  /// balance, and never added to the user's money.
  final Money creditAvailable;

  /// Whether any account actually has a limit, so a screen can tell "no
  /// credit accounts" from "a credit account with no limit set".
  final bool hasCreditLimit;

  /// Liquid funds with this month's known commitments set aside.
  ///
  /// This is the figure a user checks before spending. [netWorth] answers what
  /// they own; this answers what they can use.
  Money get availableAfterCommitments =>
      availableLiquidFunds - totalCommitments;
}

/// Computes balances and summaries from a set of accounts and transactions.
abstract final class FinanceLedger {
  /// Balance of a single account: opening balance + signed transaction deltas.
  static Money balanceOf(Account account, List<Transaction> transactions) {
    var total = account.openingBalance;
    // A balance is stated in the account's own direction: an asset account
    // holds what it holds, and a liability account owes what it owes. A
    // transaction's sign is the direction money moved, so on a liability
    // account a purchase (a negative delta) increases the amount owed.
    final direction = account.kind == AccountKind.liability ? -1 : 1;
    for (final t in transactions) {
      if (t.accountId == account.id) {
        total = total + Money(direction * t.signedAmount, account.currency);
      }
    }
    return total;
  }

  /// Balances for every account, archived ones included.
  static List<AccountBalance> balances(
    List<Account> accounts,
    List<Transaction> transactions,
  ) {
    return [
      for (final account in accounts)
        AccountBalance(
          account: account,
          balance: balanceOf(account, transactions),
        ),
    ];
  }

  /// Sum every asset balance (financial accounts + non-investment assets).
  static Money totalAssets(
    List<Account> accounts,
    List<Transaction> transactions,
  ) {
    var total = const Money(0, Currency.egp);
    for (final b in balances(accounts, transactions)) {
      if (b.account.kind == AccountKind.asset && !b.account.archived) {
        total = _addSameCurrency(total, b.balance);
      }
    }
    return total;
  }

  /// What is owed, as a positive amount.
  ///
  /// A purchase on a credit account is a negative delta, so the account's
  /// balance is negative and the amount owed is its magnitude. Summing the
  /// signed balances instead would subtract a debt from liabilities and make
  /// net worth rise every time someone spent on a card.
  ///
  /// A liability account holding a positive balance (an overpayment) is not
  /// counted as an asset here: it is money the issuer holds, and calling it an
  /// asset would inflate the balance sheet on a technicality.
  static Money totalLiabilities(
    List<Account> accounts,
    List<Transaction> transactions,
  ) {
    var total = const Money(0, Currency.egp);
    for (final b in balances(accounts, transactions)) {
      if (b.account.kind == AccountKind.liability && !b.account.archived) {
        final owed = b.balance.amount;
        if (owed <= 0) continue;
        total = _addSameCurrency(total, Money(owed, b.balance.currency));
      }
    }
    return total;
  }

  /// Limit, used and available across the accounts that carry a limit.
  ///
  /// Used is the amount owed on those accounts, so it matches the liability
  /// figure rather than being computed from a second rule.
  static ({
    Money limit,
    Money used,
    Money available,
    bool hasLimit,
  })
  creditPosition(List<Account> accounts, List<Transaction> transactions) {
    var limit = const Money(0, Currency.egp);
    var used = const Money(0, Currency.egp);
    var hasLimit = false;
    for (final b in balances(accounts, transactions)) {
      final ceiling = b.account.creditLimit;
      if (b.account.archived || ceiling == null) continue;
      hasLimit = true;
      limit = _addSameCurrency(limit, ceiling);
      final owed = b.balance.amount;
      if (owed > 0) {
        used = _addSameCurrency(used, Money(owed, b.balance.currency));
      }
    }
    final available = limit - used;
    return (
      limit: limit,
      used: used,
      available: available.amount < 0
          ? const Money(0, Currency.egp)
          : available,
      hasLimit: hasLimit,
    );
  }

  /// Assets minus liabilities.
  static Money netWorth(
    List<Account> accounts,
    List<Transaction> transactions,
  ) {
    return totalAssets(accounts, transactions) -
        totalLiabilities(accounts, transactions);
  }

  /// Liquid funds: cash + bank + wallet + savings balances (not long-term).
  static Money availableLiquidFunds(
    List<Account> accounts,
    List<Transaction> transactions,
  ) {
    var total = const Money(0, Currency.egp);
    for (final b in balances(accounts, transactions)) {
      final type = b.account.type;
      if (!b.account.archived &&
          b.account.kind == AccountKind.asset &&
          (type == AccountType.cash ||
              type == AccountType.bank ||
              type == AccountType.wallet ||
              type == AccountType.savings)) {
        total = _addSameCurrency(total, b.balance);
      }
    }
    return total;
  }

  /// Income and expense totals for a given month.
  static ({Money income, Money expenses}) monthlyFlow(
    List<Transaction> transactions,
    DateTime month,
  ) {
    var income = const Money(0, Currency.egp);
    var expenses = const Money(0, Currency.egp);
    for (final t in transactions) {
      if (!_inMonth(t.date, month)) continue;
      if (t.type.isIncome) {
        income = _addSameCurrency(income, Money(t.signedAmount, t.currency));
      } else if (t.type.isExpense) {
        // signedAmount is negative for expenses/fees; add the magnitude.
        expenses = _addSameCurrency(
          expenses,
          Money(-t.signedAmount, t.currency),
        );
      }
    }
    return (income: income, expenses: expenses);
  }

  /// Income and expense totals between two dates, [from] inclusive and [to]
  /// exclusive. Used by the period selector, which asks for a span rather than
  /// a calendar month.
  static ({Money income, Money expenses}) flowBetween(
    List<Transaction> transactions,
    DateTime from,
    DateTime to,
  ) {
    var income = const Money(0, Currency.egp);
    var expenses = const Money(0, Currency.egp);
    for (final t in transactions) {
      if (t.date.isBefore(from) || !t.date.isBefore(to)) continue;
      if (t.type.isIncome) {
        income = _addSameCurrency(income, Money(t.signedAmount, t.currency));
      } else if (t.type.isExpense) {
        expenses = _addSameCurrency(
          expenses,
          Money(-t.signedAmount, t.currency),
        );
      }
    }
    return (income: income, expenses: expenses);
  }

  /// Net cash flow = monthly income - monthly expenses.
  static Money netCashFlow(List<Transaction> transactions, DateTime month) {
    final flow = monthlyFlow(transactions, month);
    return flow.income - flow.expenses;
  }

  /// Full dashboard summary for a month.
  ///
  /// [assets], [valuations] and [commitments] are optional so existing
  /// account-only callers remain valid. Current asset values are added to
  /// account assets; net worth is always account assets + asset holdings -
  /// liabilities, and never subtracts commitments.
  static FinanceSummary summary(
    List<Account> accounts,
    List<Transaction> transactions,
    DateTime month, {
    List<Asset> assets = const [],
    List<AssetValuation> valuations = const [],
    List<Commitment> commitments = const [],
  }) {
    final accountAssets = totalAssets(accounts, transactions);
    final assetHoldings = AssetLedger.totalValue(assets, valuations);
    final combinedAssets = accountAssets + assetHoldings;
    final liabilities = totalLiabilities(accounts, transactions);
    final credit = creditPosition(accounts, transactions);
    final flow = monthlyFlow(transactions, month);
    return FinanceSummary(
      totalAssets: combinedAssets,
      totalLiabilities: liabilities,
      creditLimit: credit.limit,
      creditUsed: credit.used,
      creditAvailable: credit.available,
      hasCreditLimit: credit.hasLimit,
      netWorth: combinedAssets - liabilities,
      availableLiquidFunds: availableLiquidFunds(accounts, transactions),
      monthlyIncome: flow.income,
      monthlyExpenses: flow.expenses,
      netCashFlow: flow.income - flow.expenses,
      // Only what is due in this month, plus anything with no date, reduces
      // what is available now. Counting every future commitment would claim
      // next year's rent is already spoken for.
      totalCommitments: CommitmentLedger.total([
        ...CommitmentLedger.dueInMonth(commitments, month),
        for (final commitment in commitments)
          if (commitment.dueDate == null) commitment,
      ]),
    );
  }

  static bool _inMonth(DateTime date, DateTime month) =>
      date.year == month.year && date.month == month.month;

  /// Adds two amounts, raising if currencies differ. Combining balances from
  /// different currencies without an explicit conversion mechanism is forbidden.
  static Money _addSameCurrency(Money a, Money b) => a + b;
}
