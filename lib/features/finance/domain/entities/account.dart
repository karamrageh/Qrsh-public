import 'money.dart';

/// The kind of balance an account carries.
///
/// Asset accounts increase net worth; liability accounts decrease it. Keeping
/// the kind explicit prevents financial accounts and investment assets from
/// being double-counted in net-worth calculations.
enum AccountKind { asset, liability }

/// The type of a financial account.
///
/// Cash, bank, wallet, savings and custom map to [AccountKind.asset].
/// A custom account can be declared a liability (e.g. a debt) explicitly.
enum AccountType {
  cash,
  bank,
  wallet,
  savings,
  custom,
  liability;

  /// The kind of balance this type carries. A credit card, a loan and an
  /// instalment plan are all money owed; everything else is money held.
  AccountKind get kind => this == AccountType.liability
      ? AccountKind.liability
      : AccountKind.asset;

  static AccountType fromString(String value) => switch (value) {
    'cash' => AccountType.cash,
    'bank' => AccountType.bank,
    'wallet' => AccountType.wallet,
    'savings' => AccountType.savings,
    'custom' => AccountType.custom,
    'liability' => AccountType.liability,
    _ => throw ArgumentError('Unknown account type: $value'),
  };

  String get label => name;
}

/// A financial account.
///
/// Balances are **derived** from transactions and opening balances; an account
/// never stores an independently mutable balance that could drift from the
/// transaction record.
class Account {
  const Account({
    required this.id,
    required this.name,
    required this.type,
    this.kind = AccountKind.asset,
    this.currency = Currency.egp,
    this.openingBalance = const Money(0, Currency.egp),
    this.creditLimit,
    this.archived = false,
    required this.createdAt,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? createdAt;

  final String id;
  final String name;
  final AccountType type;
  final AccountKind kind;
  final Currency currency;
  final Money openingBalance;

  /// The borrowing limit, on the kinds of account that have one. A limit is not
  /// money: it never enters a balance, net worth, or what is available to
  /// spend. It is only the ceiling on what could be borrowed.
  final Money? creditLimit;
  final bool archived;
  final DateTime createdAt;
  final DateTime updatedAt;

  Account copyWith({
    String? name,
    AccountType? type,
    AccountKind? kind,
    Currency? currency,
    Money? openingBalance,
    Money? creditLimit,
    bool? archived,
    DateTime? updatedAt,
  }) {
    return Account(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      kind: kind ?? this.kind,
      currency: currency ?? this.currency,
      openingBalance: openingBalance ?? this.openingBalance,
      creditLimit: creditLimit ?? this.creditLimit,
      archived: archived ?? this.archived,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Account &&
          other.id == id &&
          other.name == name &&
          other.type == type &&
          other.kind == kind &&
          other.currency == currency &&
          other.openingBalance == openingBalance &&
          other.archived == archived &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    type,
    kind,
    currency,
    openingBalance,
    archived,
    createdAt,
    updatedAt,
  );
}
