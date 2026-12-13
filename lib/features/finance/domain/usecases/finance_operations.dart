/// Pure-Dart use cases that build and persist signed ledger rows for each
/// supported operation.
///
/// Every operation that affects more than one record (transfer, borrowing,
/// repayment) is written through [FinanceRepository.saveTransactionGroup],
/// which the repository applies atomically. Duplicate submissions are prevented
/// with an idempotency key: reusing a key with identical content is a no-op,
/// while a reused key with different content is rejected.
library;

import 'package:uuid/uuid.dart';

import '../entities/account.dart';
import '../entities/money.dart';
import '../entities/transaction.dart';
import '../repositories/finance_repository.dart';

Uuid _uuid = const Uuid();

String newId() => _uuid.v4();

/// Validates and normalises an amount entered by the user.
///
/// [amountMinorUnits] is an integer in minor currency units. Rejects
/// non-positive values for operations that move money.
int requirePositive(int amountMinorUnits, {String field = 'amount'}) {
  if (amountMinorUnits <= 0) {
    throw ArgumentError('$field must be a positive integer minor-unit amount');
  }
  return amountMinorUnits;
}

/// Adds income: increases an asset account and net worth.
class AddIncome {
  const AddIncome(this._repository);
  final FinanceRepository _repository;

  Future<Transaction> call({
    required String accountId,
    required int amountMinorUnits,
    required DateTime date,
    String? categoryId,
    String? notes,
    String? idempotencyKey,
  }) async {
    final amount = requirePositive(amountMinorUnits);
    final id = newId();
    final transaction = Transaction(
      id: id,
      type: TransactionType.income,
      signedAmount: amount,
      currency: Currency.egp,
      date: date,
      accountId: accountId,
      categoryId: categoryId,
      notes: notes,
      idempotencyKey: idempotencyKey,
      createdAt: date,
    );
    await _repository.saveTransaction(transaction);
    return transaction;
  }
}

/// Adds an expense: decreases an asset account and net worth.
class AddExpense {
  const AddExpense(this._repository);
  final FinanceRepository _repository;

  Future<Transaction> call({
    required String accountId,
    required int amountMinorUnits,
    required DateTime date,
    String? categoryId,
    String? notes,
    String? idempotencyKey,
  }) async {
    final amount = requirePositive(amountMinorUnits);
    final id = newId();
    final transaction = Transaction(
      id: id,
      type: TransactionType.expense,
      signedAmount: -amount,
      currency: Currency.egp,
      date: date,
      accountId: accountId,
      categoryId: categoryId,
      notes: notes,
      idempotencyKey: idempotencyKey,
      createdAt: date,
    );
    await _repository.saveTransaction(transaction);
    return transaction;
  }
}

/// Adds a borrowing fee, treated as an expense.
class AddFee {
  const AddFee(this._repository);
  final FinanceRepository _repository;

  Future<Transaction> call({
    required String accountId,
    required int amountMinorUnits,
    required DateTime date,
    String? categoryId,
    String? notes,
    String? idempotencyKey,
  }) async {
    final amount = requirePositive(amountMinorUnits);
    final id = newId();
    final transaction = Transaction(
      id: id,
      type: TransactionType.fee,
      signedAmount: -amount,
      currency: Currency.egp,
      date: date,
      accountId: accountId,
      categoryId: categoryId,
      notes: notes,
      idempotencyKey: idempotencyKey,
      createdAt: date,
    );
    await _repository.saveTransaction(transaction);
    return transaction;
  }
}

/// Moves money between two accounts. Net worth and income/expense are unchanged.
class AddTransfer {
  const AddTransfer(this._repository);
  final FinanceRepository _repository;

  Future<List<Transaction>> call({
    required String fromAccountId,
    required String toAccountId,
    required int amountMinorUnits,
    required DateTime date,
    String? categoryId,
    String? notes,
    String? idempotencyKey,
  }) async {
    requirePositive(amountMinorUnits);
    if (fromAccountId == toAccountId) {
      throw ArgumentError('Transfer source and destination must differ');
    }
    final group = newId();
    final from = Transaction(
      id: newId(),
      type: TransactionType.transfer,
      signedAmount: -amountMinorUnits,
      currency: Currency.egp,
      date: date,
      accountId: fromAccountId,
      counterpartAccountId: toAccountId,
      categoryId: categoryId,
      notes: notes,
      group: group,
      idempotencyKey: idempotencyKey,
      createdAt: date,
    );
    final to = Transaction(
      id: newId(),
      type: TransactionType.transfer,
      signedAmount: amountMinorUnits,
      currency: Currency.egp,
      date: date,
      accountId: toAccountId,
      counterpartAccountId: fromAccountId,
      categoryId: categoryId,
      notes: notes,
      group: group,
      idempotencyKey: idempotencyKey,
      createdAt: date,
    );
    await _repository.saveTransactionGroup([from, to]);
    return [from, to];
  }
}

/// New borrowing: increases an asset account and a liability account equally.
/// Net worth is unchanged. Fees are separate expenses.
class AddBorrowing {
  const AddBorrowing(this._repository);
  final FinanceRepository _repository;

  Future<List<Transaction>> call({
    required String assetAccountId,
    required String liabilityAccountId,
    required int amountMinorUnits,
    required DateTime date,
    String? categoryId,
    String? notes,
    String? idempotencyKey,
  }) async {
    requirePositive(amountMinorUnits);
    final group = newId();
    final toAsset = Transaction(
      id: newId(),
      type: TransactionType.borrowing,
      signedAmount: amountMinorUnits,
      currency: Currency.egp,
      date: date,
      accountId: assetAccountId,
      counterpartAccountId: liabilityAccountId,
      categoryId: categoryId,
      notes: notes,
      group: group,
      idempotencyKey: idempotencyKey,
      createdAt: date,
    );
    final toLiability = Transaction(
      id: newId(),
      type: TransactionType.borrowing,
      signedAmount: amountMinorUnits,
      currency: Currency.egp,
      date: date,
      accountId: liabilityAccountId,
      counterpartAccountId: assetAccountId,
      categoryId: categoryId,
      notes: notes,
      group: group,
      idempotencyKey: idempotencyKey,
      createdAt: date,
    );
    await _repository.saveTransactionGroup([toAsset, toLiability]);
    return [toAsset, toLiability];
  }
}

/// Debt principal repayment: reduces an asset account and a liability account
/// equally. Net worth is unchanged.
class AddRepayment {
  const AddRepayment(this._repository);
  final FinanceRepository _repository;

  Future<List<Transaction>> call({
    required String assetAccountId,
    required String liabilityAccountId,
    required int amountMinorUnits,
    required DateTime date,
    String? categoryId,
    String? notes,
    String? idempotencyKey,
  }) async {
    requirePositive(amountMinorUnits);
    final group = newId();
    final fromAsset = Transaction(
      id: newId(),
      type: TransactionType.repayment,
      signedAmount: -amountMinorUnits,
      currency: Currency.egp,
      date: date,
      accountId: assetAccountId,
      counterpartAccountId: liabilityAccountId,
      categoryId: categoryId,
      notes: notes,
      group: group,
      idempotencyKey: idempotencyKey,
      createdAt: date,
    );
    final fromLiability = Transaction(
      id: newId(),
      type: TransactionType.repayment,
      signedAmount: -amountMinorUnits,
      currency: Currency.egp,
      date: date,
      accountId: liabilityAccountId,
      counterpartAccountId: assetAccountId,
      categoryId: categoryId,
      notes: notes,
      group: group,
      idempotencyKey: idempotencyKey,
      createdAt: date,
    );
    await _repository.saveTransactionGroup([fromAsset, fromLiability]);
    return [fromAsset, fromLiability];
  }
}

/// Creates an account with an optional opening balance.
class CreateAccount {
  const CreateAccount(this._repository);
  final FinanceRepository _repository;

  Future<Account> call({
    required String name,
    required AccountType type,
    AccountKind? kind,
    Currency currency = Currency.egp,
    Money openingBalance = const Money(0, Currency.egp),
    Money? creditLimit,
    DateTime? date,
  }) async {
    if (name.trim().isEmpty) {
      throw ArgumentError('Account name must not be empty');
    }
    final account = Account(
      id: newId(),
      name: name,
      type: type,
      // The type decides the kind unless the caller says otherwise: a credit
      // card created as an asset account is a debt hiding in assets.
      kind: kind ?? type.kind,
      creditLimit: creditLimit,
      currency: currency,
      openingBalance: openingBalance,
      createdAt: date ?? DateTime.now(),
    );
    await _repository.saveAccount(account);
    return account;
  }
}
