/// Financial value types.
///
/// Money is always represented as **integer minor currency units** (e.g. cents
/// for EGP with 2 decimal digits). Floating-point arithmetic is never used for
/// monetary accounting: it is inherently lossy and cannot represent cent
/// values reliably.
library;

/// A currency definition.
///
/// The initial default currency is EGP (Egyptian Pound) with 2 decimal digits.
/// Balances are never combined across currencies without an explicit, approved
/// conversion mechanism, so each monetary value carries its own currency code.
class Currency {
  const Currency({
    required this.code,
    required this.decimalDigits,
    this.symbol = '',
    this.name = '',
  });

  /// ISO 4217-style currency code, e.g. `EGP`.
  final String code;

  /// Number of minor units per major unit. EGP uses 2.
  final int decimalDigits;

  /// Display symbol, e.g. `EGP` or `ج.م.`.
  final String symbol;

  /// Human readable name.
  final String name;

  /// The default application currency (EGP).
  static const Currency egp = Currency(
    code: 'EGP',
    decimalDigits: 2,
    symbol: 'EGP',
    name: 'Egyptian Pound',
  );

  static Currency fromCode(String code) =>
      Currency(code: code, decimalDigits: 2);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Currency && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => 'Currency($code)';
}

/// An immutable monetary amount: integer minor units + currency.
///
/// Equality requires the same currency **and** the same minor-unit amount, so
/// amounts in different currencies never compare equal or sum silently.
class Money {
  const Money(this.amount, this.currency);

  /// Signed integer amount in minor currency units.
  final int amount;

  final Currency currency;

  bool get isZero => amount == 0;
  bool get isPositive => amount > 0;
  bool get isNegative => amount < 0;

  /// Add another amount. Currencies must match exactly.
  Money operator +(Money other) {
    _requireSameCurrency(other);
    return Money(amount + other.amount, currency);
  }

  /// Subtract another amount. Currencies must match exactly.
  Money operator -(Money other) {
    _requireSameCurrency(other);
    return Money(amount - other.amount, currency);
  }

  Money operator *(int multiplier) => Money(amount * multiplier, currency);

  /// Negate the amount, keeping the currency.
  Money operator -() => Money(-amount, currency);

  Money abs() => Money(amount.abs(), currency);

  Money min(Money other) {
    _requireSameCurrency(other);
    return Money(amount < other.amount ? amount : other.amount, currency);
  }

  Money max(Money other) {
    _requireSameCurrency(other);
    return Money(amount > other.amount ? amount : other.amount, currency);
  }

  void _requireSameCurrency(Money other) {
    if (currency.code != other.currency.code) {
      throw ArgumentError(
        'Cannot combine ${currency.code} with ${other.currency.code} '
        'without an explicit conversion mechanism.',
      );
    }
  }

  /// Convert to a major-unit double for *display only*. Never used for
  /// accounting; all arithmetic stays in integer minor units.
  double toDouble() => amount / pow10(currency.decimalDigits);

  static int pow10(int digits) {
    var value = 1;
    for (var i = 0; i < digits; i++) {
      value *= 10;
    }
    return value;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Money && other.currency == currency && other.amount == amount;

  @override
  int get hashCode => Object.hash(amount, currency.code);

  @override
  String toString() => 'Money($amount, ${currency.code})';
}
