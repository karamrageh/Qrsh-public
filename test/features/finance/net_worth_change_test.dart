import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/finance/domain/entities/money.dart';
import 'package:qrsh/features/finance/domain/entities/net_worth_snapshot.dart';
import 'package:qrsh/features/finance/domain/ledger/net_worth_change.dart';

NetWorthSnapshot _snapshot(DateTime at, int amount) => NetWorthSnapshot(
  dayKey: '${at.year}-${at.month}-${at.day}',
  capturedAt: at,
  netWorth: Money(amount, Currency.egp),
  totalAssets: Money(amount, Currency.egp),
  totalLiabilities: const Money(0, Currency.egp),
  totalCommitments: const Money(0, Currency.egp),
);

void main() {
  group('Net worth change over a month', () {
    test('says nothing rather than comparing against nothing', () {
      final change = NetWorthChange.of([
        _snapshot(DateTime(2026, 3, 1), 1000000),
        _snapshot(DateTime(2026, 3, 5), 1100000),
      ]);

      // Five days of history is not a month, so there is no month's change.
      expect(change.hasMonth, isFalse);
      expect(change.daysCovered, 4);
    });

    test('reports the change against a reading a month back', () {
      final change = NetWorthChange.of([
        _snapshot(DateTime(2026, 1, 1), 1000000),
        _snapshot(DateTime(2026, 2, 10), 1200000),
        _snapshot(DateTime(2026, 3, 12), 1450000),
      ]);

      expect(change.hasMonth, isTrue);
      // Latest against the newest reading at least 28 days older: 10 Feb.
      expect(change.change.amount, 250000);
      expect(change.daysCovered, 30);
    });

    test('a fall is negative, not an absolute movement', () {
      final change = NetWorthChange.of([
        _snapshot(DateTime(2026, 1, 1), 1000000),
        _snapshot(DateTime(2026, 2, 10), 900000),
      ]);

      expect(change.hasMonth, isTrue);
      expect(change.change.amount, -100000);
    });
  });
}
