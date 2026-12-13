import 'money.dart';

/// The kind of financial operation a transaction performs.
///
/// Each operation is stored as one or more rows with a **signed** amount
/// representing the delta applied to a specific account. Balances are derived
/// by summing signed amounts, so there is a single source of truth and no
/// independently mutable balance that can drift from the records.
enum TransactionType {
  income,
  expense,
  transfer,
  borrowing,
  repayment,
  fee;

  static TransactionType fromString(String value) => switch (value) {
    'income' => TransactionType.income,
    'expense' => TransactionType.expense,
    'transfer' => TransactionType.transfer,
    'borrowing' => TransactionType.borrowing,
    'repayment' => TransactionType.repayment,
    'fee' => TransactionType.fee,
    _ => throw ArgumentError('Unknown transaction type: $value'),
  };

  /// Whether this operation type counts as income for totals.
  bool get isIncome => this == TransactionType.income;

  /// Whether this operation type counts as an expense for totals.
  bool get isExpense =>
      this == TransactionType.expense || this == TransactionType.fee;
}

/// A single signed ledger entry.
///
/// [signedAmount] is a signed integer in minor currency units representing the
/// change applied to [accountId]. Internal transfers, borrowing and repayment
/// produce two rows linked by [group]; each row carries the correct sign for
/// its own account, so both sides are always consistent.
class Transaction {
  const Transaction({
    required this.id,
    required this.type,
    required this.signedAmount,
    required this.currency,
    required this.date,
    required this.accountId,
    this.counterpartAccountId,
    this.categoryId,
    this.notes,
    this.group,
    this.idempotencyKey,
    required this.createdAt,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? createdAt;

  final String id;
  final TransactionType type;

  /// Signed minor-unit amount applied to [accountId].
  final int signedAmount;
  final Currency currency;
  final DateTime date;
  final String accountId;
  final String? counterpartAccountId;
  final String? categoryId;
  final String? notes;

  /// Groups both sides of an internal transfer / borrowing / repayment.
  final String? group;

  /// Optional client-supplied key that makes submissions idempotent.
  final String? idempotencyKey;
  final DateTime createdAt;
  final DateTime updatedAt;

  Money money(Currency? override) => Money(signedAmount, override ?? currency);

  Transaction copyWith({
    TransactionType? type,
    int? signedAmount,
    Currency? currency,
    DateTime? date,
    String? notes,
    DateTime? updatedAt,
  }) {
    return Transaction(
      id: id,
      type: type ?? this.type,
      signedAmount: signedAmount ?? this.signedAmount,
      currency: currency ?? this.currency,
      date: date ?? this.date,
      accountId: accountId,
      counterpartAccountId: counterpartAccountId,
      categoryId: categoryId,
      notes: notes ?? this.notes,
      group: group,
      idempotencyKey: idempotencyKey,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Transaction &&
          other.id == id &&
          other.type == type &&
          other.signedAmount == signedAmount &&
          other.currency == currency &&
          other.date == date &&
          other.accountId == accountId &&
          other.counterpartAccountId == counterpartAccountId &&
          other.categoryId == categoryId &&
          other.notes == notes &&
          other.group == group &&
          other.idempotencyKey == idempotencyKey &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    type,
    signedAmount,
    currency,
    date,
    accountId,
    counterpartAccountId,
    categoryId,
    notes,
    group,
    idempotencyKey,
    createdAt,
    updatedAt,
  );
}
