import '../entities/money.dart';
import '../entities/net_worth_snapshot.dart';

/// How net worth has moved over the last month, from recorded readings only.
///
/// The rule that keeps it honest: a month's change needs a reading from about
/// a month ago. With less history than that there is nothing to compare, so
/// [hasMonth] is false and the screen says so rather than comparing today's
/// figure with yesterday's and calling it a month.
class NetWorthChange {
  const NetWorthChange({
    required this.change,
    required this.hasMonth,
    required this.daysCovered,
  });

  /// Latest reading minus the reading about a month earlier. Zero when there
  /// is no month of history; callers check [hasMonth] first.
  final Money change;

  /// Whether a reading from at least [minimumDays] ago exists.
  final bool hasMonth;

  /// How far back the older reading actually is, in days.
  final int daysCovered;

  /// A month is 28 days for this purpose: four weeks of readings is enough to
  /// state a change, and waiting for a calendar month would hide the figure
  /// for the first month of every new user's use of the app.
  static const int minimumDays = 28;

  static NetWorthChange of(List<NetWorthSnapshot> snapshots, {DateTime? now}) {
    if (snapshots.length < 2) {
      return const NetWorthChange(
        change: Money(0, Currency.egp),
        hasMonth: false,
        daysCovered: 0,
      );
    }
    final ordered = List<NetWorthSnapshot>.of(snapshots)
      ..sort((a, b) => a.capturedAt.compareTo(b.capturedAt));
    final latest = ordered.last;
    final cutoff = latest.capturedAt.subtract(
      const Duration(days: minimumDays),
    );

    NetWorthSnapshot? older;
    for (final snapshot in ordered) {
      if (snapshot.capturedAt.isAfter(cutoff)) break;
      older = snapshot;
    }
    if (older == null) {
      return NetWorthChange(
        change: const Money(0, Currency.egp),
        hasMonth: false,
        daysCovered: latest.capturedAt
            .difference(ordered.first.capturedAt)
            .inDays,
      );
    }
    return NetWorthChange(
      change: Money(
        latest.netWorth.amount - older.netWorth.amount,
        latest.netWorth.currency,
      ),
      hasMonth: true,
      daysCovered: latest.capturedAt.difference(older.capturedAt).inDays,
    );
  }
}
