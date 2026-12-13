import '../entities/net_worth_snapshot.dart';

/// The span the trend line is asked to show.
enum TrendRange {
  month30(days: 30),
  month90(days: 90),
  year1(days: 365),
  all(days: null);

  const TrendRange({required this.days});

  /// How far back the range reaches. Null means every reading ever recorded.
  final int? days;
}

/// Why a range cannot be drawn. The screen turns these into sentences.
enum TrendEmptyReason {
  /// Nothing was recorded in this span.
  noReadings,

  /// One reading is a point, not a line.
  oneReading,
}

class TrendPoint {
  const TrendPoint({required this.day, required this.amount});

  final DateTime day;
  final int amount;
}

/// A trend line built only from readings the user actually recorded.
///
/// The rules, all of which exist so the line never claims more than the record:
///
/// * the line starts at the first reading inside the range, never at the start
///   of the range. A flat run from the 1st to the first reading would be a
///   month of invented history.
/// * a gap in the readings stays a gap. Consecutive points more than
///   [gapDays] apart start a new segment, so the painter draws a break instead
///   of a straight line across days nobody measured.
/// * nothing is interpolated or extrapolated at either end.
class NetWorthTrend {
  const NetWorthTrend({
    required this.range,
    required this.points,
    required this.segmentStarts,
    required this.emptyReason,
  });

  /// Consecutive readings further apart than this are a break in the line.
  static const int gapDays = 7;

  final TrendRange range;

  /// Recorded readings inside the range, oldest first. No synthetic points.
  final List<TrendPoint> points;

  /// Indexes into [points] where a new segment begins: the first point, and
  /// every point that follows a gap.
  final List<int> segmentStarts;

  /// Set when there is nothing to draw.
  final TrendEmptyReason? emptyReason;

  bool get hasLine => emptyReason == null && points.length >= 2;

  DateTime? get firstDay => points.isEmpty ? null : points.first.day;
  DateTime? get lastDay => points.isEmpty ? null : points.last.day;

  /// How many days the line actually spans, from its first reading to its
  /// last. This is what the caption states, so the user can tell a week of
  /// data from a year of it.
  int get daysCovered {
    final first = firstDay;
    final last = lastDay;
    if (first == null || last == null) return 0;
    return last.difference(first).inDays;
  }

  /// Change across the drawn line, and the day it is measured from.
  int get change =>
      points.length < 2 ? 0 : points.last.amount - points.first.amount;

  static NetWorthTrend of(
    List<NetWorthSnapshot> snapshots, {
    required TrendRange range,
    DateTime? now,
  }) {
    final ordered = List<NetWorthSnapshot>.of(snapshots)
      ..sort((a, b) => a.capturedAt.compareTo(b.capturedAt));
    final today = now ?? DateTime.now();
    final cutoff = range.days == null
        ? null
        : DateTime(
            today.year,
            today.month,
            today.day,
          ).subtract(Duration(days: range.days!));

    final selected = [
      for (final snapshot in ordered)
        if (cutoff == null || !snapshot.capturedAt.isBefore(cutoff))
          TrendPoint(
            day: DateTime(
              snapshot.capturedAt.year,
              snapshot.capturedAt.month,
              snapshot.capturedAt.day,
            ),
            amount: snapshot.netWorth.amount,
          ),
    ];

    if (selected.isEmpty) {
      return NetWorthTrend(
        range: range,
        points: const [],
        segmentStarts: const [],
        emptyReason: TrendEmptyReason.noReadings,
      );
    }
    if (selected.length == 1) {
      return NetWorthTrend(
        range: range,
        points: selected,
        segmentStarts: const [0],
        emptyReason: TrendEmptyReason.oneReading,
      );
    }

    final starts = <int>[0];
    for (var i = 1; i < selected.length; i++) {
      final gap = selected[i].day.difference(selected[i - 1].day).inDays;
      if (gap > gapDays) starts.add(i);
    }

    return NetWorthTrend(
      range: range,
      points: selected,
      segmentStarts: starts,
      emptyReason: null,
    );
  }
}
