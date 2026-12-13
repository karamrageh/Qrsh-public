import 'package:drift/drift.dart';

import '../../domain/entities/account.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/money.dart';
import '../../domain/entities/transaction.dart';

import '../../../../core/persistence/app_database.dart';

/// Maps Drift generated row types to the pure-Dart domain entities.
///
/// The persistence layer never leaks Drift types into the domain; only these
/// mappers cross the boundary.
abstract final class FinanceMappers {
  // -- Accounts -------------------------------------------------------------
  static Account toDomainAccount(AccountsTableData row) {
    final currency = Currency.fromCode(row.currency);
    return Account(
      id: row.id,
      name: row.name,
      type: AccountType.fromString(row.type),
      kind: row.kind == 'liability' ? AccountKind.liability : AccountKind.asset,
      currency: currency,
      openingBalance: Money(row.openingMinorUnits, currency),
      creditLimit: row.creditLimitMinorUnits == null
          ? null
          : Money(row.creditLimitMinorUnits!, currency),
      archived: row.archived == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt),
    );
  }

  static AccountsTableCompanion toRowAccount(Account account) {
    return AccountsTableCompanion.insert(
      id: account.id,
      name: account.name,
      type: account.type.name,
      kind: account.kind == AccountKind.liability ? 'liability' : 'asset',
      currency: account.currency.code,
      openingMinorUnits: account.openingBalance.amount,
      creditLimitMinorUnits: Value(account.creditLimit?.amount),
      archived: account.archived ? 1 : 0,
      createdAt: account.createdAt.millisecondsSinceEpoch,
      updatedAt: account.updatedAt.millisecondsSinceEpoch,
    );
  }

  // -- Categories ----------------------------------------------------------
  static Category toDomainCategory(CategoriesTableData row) {
    return Category(
      id: row.id,
      name: row.name,
      type: categoryTypeFromString(row.type),
      icon: row.icon,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
    );
  }

  static CategoriesTableCompanion toRowCategory(Category category) {
    return CategoriesTableCompanion.insert(
      id: category.id,
      name: category.name,
      type: category.type.name,
      icon: category.icon,
      createdAt: category.createdAt.millisecondsSinceEpoch,
    );
  }

  // -- Transactions --------------------------------------------------------
  static Transaction toDomainTransaction(TransactionsTableData row) {
    return Transaction(
      id: row.id,
      type: TransactionType.fromString(row.type),
      signedAmount: row.signedAmount,
      currency: Currency.fromCode(row.currency),
      date: DateTime.fromMillisecondsSinceEpoch(row.date),
      accountId: row.accountId,
      counterpartAccountId: row.counterpartAccountId,
      categoryId: row.categoryId,
      notes: row.notes,
      group: row.group,
      idempotencyKey: row.idempotencyKey,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt),
    );
  }

  static TransactionsTableCompanion toRowTransaction(Transaction transaction) {
    return TransactionsTableCompanion.insert(
      id: transaction.id,
      type: transaction.type.name,
      signedAmount: transaction.signedAmount,
      currency: transaction.currency.code,
      date: transaction.date.millisecondsSinceEpoch,
      accountId: transaction.accountId,
      counterpartAccountId: Value(transaction.counterpartAccountId),
      categoryId: Value(transaction.categoryId),
      notes: Value(transaction.notes),
      group: Value(transaction.group),
      idempotencyKey: Value(transaction.idempotencyKey),
      createdAt: transaction.createdAt.millisecondsSinceEpoch,
      updatedAt: transaction.updatedAt.millisecondsSinceEpoch,
    );
  }
}
