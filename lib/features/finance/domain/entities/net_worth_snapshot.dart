import 'money.dart';

/// What the user was worth on one calendar day.
///
/// Stored rather than derived, because a past net worth cannot be recomputed:
/// the accounts and transactions that produced it have moved since. One row per
/// day, keyed by [dayKey], so the summary can recompute as often as it likes and
/// a day still counts once.
class NetWorthSnapshot {
  const NetWorthSnapshot({
    required this.dayKey,
    required this.capturedAt,
    required this.netWorth,
    required this.totalAssets,
    required this.totalLiabilities,
    required this.totalCommitments,
  });

  /// Local calendar day, `yyyy-mm-dd`.
  final String dayKey;

  /// When this reading was taken. The last reading of a day wins.
  final DateTime capturedAt;

  final Money netWorth;
  final Money totalAssets;
  final Money totalLiabilities;

  /// Recorded alongside the total so a later screen can explain which half
  /// moved. Never part of [netWorth].
  final Money totalCommitments;

  static String dayKeyFor(DateTime when) {
    final month = when.month.toString().padLeft(2, '0');
    final day = when.day.toString().padLeft(2, '0');
    return '${when.year}-$month-$day';
  }

  @override
  String toString() => 'NetWorthSnapshot($dayKey, $netWorth)';
}
