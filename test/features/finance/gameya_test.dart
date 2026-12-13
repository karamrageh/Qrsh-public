import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/finance/domain/ledger/gameya.dart';

void main() {
  group("a gam'eya", () {
    test('the fee is one fixed total, collected by the payout round', () {
      const g = Gameya(
        contributionMinorUnits: 100000,
        memberCount: 4,
        feeTotalMinorUnits: 40000,
      );

      // Collecting in round one pays the whole fee in round one.
      expect(g.feeInRound(round: 1, position: 1), 40000);
      // Collecting in round four pays a quarter of it in each of four rounds.
      expect(g.feeInRound(round: 1, position: 4), 10000);
      expect(g.feeInRound(round: 4, position: 4), 10000);
      // Nothing after the payout.
      expect(g.feeInRound(round: 5, position: 4), 0);
    });

    test('every position pays the same nominal total, to the piastre', () {
      const g = Gameya(
        contributionMinorUnits: 100000,
        memberCount: 6,
        feeTotalMinorUnits: 40001,
      );
      for (var position = 1; position <= 6; position++) {
        final fees = [
          for (var round = 1; round <= 6; round++)
            g.feeInRound(round: round, position: position),
        ].fold<int>(0, (a, b) => a + b);
        expect(fees, 40001, reason: 'position $position');
      }
    });

    test('without a fee, holding any position costs nothing', () {
      const g = Gameya(contributionMinorUnits: 100000, memberCount: 4);
      final rates = g.positions;

      expect(rates, hasLength(4));
      for (final entry in rates) {
        expect(entry.annualRate.abs(), lessThan(0.0001));
      }
    });

    test('with a fee, the cost depends on the position and is computed', () {
      const g = Gameya(
        contributionMinorUnits: 100000,
        memberCount: 6,
        feeTotalMinorUnits: 60000,
      );
      final rates = g.positions;

      // Not every seat has a single rate that describes it; the ones that do
      // must be finite, and the ends must both be there.
      expect(rates.length, greaterThanOrEqualTo(2));
      for (final entry in rates) {
        expect(entry.annualRate.isFinite, isTrue);
      }
      // The seats are not equivalent: the earliest and the latest differ. Which
      // is dearer is a result, not an assumption, so only the difference is
      // asserted here.
      expect(
        rates.first.annualRate,
        isNot(closeTo(rates.last.annualRate, 0.001)),
      );
    });

    test('a position outside the group has no flows and no rate', () {
      const g = Gameya(contributionMinorUnits: 100000, memberCount: 4);
      expect(g.flowsFor(0), isEmpty);
      expect(g.flowsFor(5), isEmpty);
      expect(g.effectiveAnnualRateFor(5), isNull);
    });
  });
}
