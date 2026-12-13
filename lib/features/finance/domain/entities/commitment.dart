import 'money.dart';

/// The kind of a known future outflow.
enum CommitmentKind {
  /// Rent, or any fixed periodic housing cost.
  housing,

  /// Utilities, internet, phone.
  utility,

  /// Subscriptions and memberships.
  subscription,

  /// Instalments on something already owned.
  instalment,

  /// Anything else the user schedules.
  other,
}

/// A known future outflow that is **not** a debt.
///
/// A commitment is money the user has promised to pay but does not yet owe in
/// the balance-sheet sense. Rent for next month is a commitment; an unpaid loan
/// balance is a liability. The distinction is the reason this type exists:
/// folding commitments into liabilities understates net worth, and hiding them
/// makes the app untrustworthy.
///
/// Commitments never enter net worth. They reduce available-after-commitments
/// instead, which is the figure a user checks before spending.
class Commitment {
  const Commitment({
    required this.id,
    required this.label,
    required this.amount,
    required this.kind,
    this.dueDate,
    this.recurring = false,
  });

  /// Stable identifier. Unique per commitment.
  final String id;

  /// What the user calls it, already localised for display.
  final String label;

  /// The amount. Always positive; direction is implied by the type.
  final Money amount;

  final CommitmentKind kind;

  /// When it falls due, when known.
  final DateTime? dueDate;

  /// Whether it repeats. Recurrence is descriptive only in this version; no
  /// scheduler consumes it yet.
  final bool recurring;

  Commitment copyWith({
    String? label,
    Money? amount,
    CommitmentKind? kind,
    DateTime? dueDate,
    bool? recurring,
  }) {
    return Commitment(
      id: id,
      label: label ?? this.label,
      amount: amount ?? this.amount,
      kind: kind ?? this.kind,
      dueDate: dueDate ?? this.dueDate,
      recurring: recurring ?? this.recurring,
    );
  }

  @override
  String toString() => 'Commitment($id, $label, $amount)';
}
