import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/finance/domain/entities/money.dart';
import 'package:qrsh/features/finance/domain/entities/net_worth_snapshot.dart';
import 'package:qrsh/features/finance/domain/ledger/net_worth_trend.dart';

NetWorthSnapshot _snapshot(DateTime day, int amount) => NetWorthSnapshot(
  dayKey: NetWorthSnapshot.dayKeyFor(day),
  capturedAt: day,
  netWorth: Money(amount, Currency.egp),
  totalAssets: Money(amount, Currency.egp),
  totalLiabilities: const Money(0, Currency.egp),
  totalCommitments: const Money(0, Currency.egp),
);

void main() {
  final now = DateTime(2026, 12, 13);

  group('the trend line', () {
    test('starts at the first reading, not at the start of the range', () {
      final trend = NetWorthTrend.of(
        [
          _snapshot(DateTime(2026, 12, 3), 100000),
          _snapshot(DateTime(2026, 12, 10), 120000),
        ],
        range: TrendRange.month30,
        now: now,
      );

      // The 3rd is where the record begins; nothing is drawn for the 30 days
      // before it.
      expect(trend.firstDay, DateTime(2026, 12, 3));
      expect(trend.daysCovered, 7);
      expect(trend.points, hasLength(2));
      expect(trend.change, 20000);
    });

    test('a gap over a week breaks the line instead of bridging it', () {
      final trend = NetWorthTrend.of(
        [
          _snapshot(DateTime(2026, 12, 1), 100000),
          _snapshot(DateTime(2026, 12, 5), 105000),
          // Ten days later: past the seven-day threshold.
          _snapshot(DateTime(2026, 12, 15), 99000),
        ],
        range: TrendRange.month30,
        now: now,
      );

      expect(trend.segmentStarts, [0, 2]);
      expect(trend.hasLine, isTrue);
    });

    test('readings within the threshold stay one line', () {
      final trend = NetWorthTrend.of(
        [
          _snapshot(DateTime(2026, 12, 1), 100000),
          _snapshot(DateTime(2026, 12, 8), 105000),
        ],
        range: TrendRange.month30,
        now: now,
      );

      expect(trend.segmentStarts, [0]);
    });

    test('one reading is a point, not a line, and says so', () {
      final trend = NetWorthTrend.of(
        [_snapshot(DateTime(2026, 12, 12), 100000)],
        range: TrendRange.month30,
        now: now,
      );

      expect(trend.hasLine, isFalse);
      expect(trend.emptyReason, TrendEmptyReason.oneReading);
    });

    test('a range with nothing in it says so rather than drawing zero', () {
      final trend = NetWorthTrend.of(
        [_snapshot(DateTime(2026, 11, 1), 100000)],
        range: TrendRange.month30,
        now: now,
      );

      expect(trend.points, isEmpty);
      expect(trend.emptyReason, TrendEmptyReason.noReadings);
      expect(trend.hasLine, isFalse);
    });

    test('the all range keeps every reading and never extrapolates', () {
      final trend = NetWorthTrend.of(
        [
          _snapshot(DateTime(2025, 1, 1), 50000),
          _snapshot(DateTime(2026, 12, 13), 200000),
        ],
        range: TrendRange.all,
        now: now,
      );

      expect(trend.points, hasLength(2));
      expect(trend.firstDay, DateTime(2025, 1, 1));
      expect(trend.lastDay, DateTime(2026, 12, 13));
    });
  });
}
