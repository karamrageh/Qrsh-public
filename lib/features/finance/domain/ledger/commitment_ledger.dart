/// Commitment arithmetic.
///
/// Pure functions, no state, no storage. Commitments are deliberately kept out
/// of the balance sheet: [CommitmentLedger.total] is what a user subtracts from
/// spendable cash to answer "what is actually mine this month", and it is never
/// what net worth subtracts.
library;

import '../entities/commitment.dart';
import '../entities/money.dart';

abstract final class CommitmentLedger {
  /// Sum of every commitment, in the currency of the first entry.
  ///
  /// Mixing currencies raises through [Money]'s own arithmetic, because
  /// combining currencies without an explicit conversion is forbidden.
  static Money total(List<Commitment> commitments) {
    if (commitments.isEmpty) return const Money(0, Currency.egp);
    var sum = Money(0, commitments.first.amount.currency);
    for (final commitment in commitments) {
      sum = sum + commitment.amount;
    }
    return sum;
  }

  /// Commitments falling due on or before [until], inclusive.
  static List<Commitment> dueBy(List<Commitment> commitments, DateTime until) {
    return [
      for (final commitment in commitments)
        if (commitment.dueDate != null && !commitment.dueDate!.isAfter(until))
          commitment,
    ];
  }

  /// Commitments falling due inside the month containing [month].
  static List<Commitment> dueInMonth(
    List<Commitment> commitments,
    DateTime month,
  ) {
    return [
      for (final commitment in commitments)
        if (commitment.dueDate != null &&
            commitment.dueDate!.year == month.year &&
            commitment.dueDate!.month == month.month)
          commitment,
    ];
  }

  /// Commitments grouped by kind, for the wealth screen's breakdown.
  static Map<CommitmentKind, Money> byKind(List<Commitment> commitments) {
    final result = <CommitmentKind, Money>{};
    for (final commitment in commitments) {
      final existing = result[commitment.kind];
      result[commitment.kind] = existing == null
          ? commitment.amount
          : existing + commitment.amount;
    }
    return result;
  }
}
