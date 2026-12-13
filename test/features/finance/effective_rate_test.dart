import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/finance/domain/ledger/effective_rate.dart';

List<ScheduledPayment> _equal(int count, int amount) => [
  for (var period = 1; period <= count; period++)
    ScheduledPayment(period: period, amountMinorUnits: amount),
];

void main() {
  group('the effective rate', () {
    test(
      'a 10 percent flat 12-month plan really costs about 19 to 20 percent',
      () {
        // 12,000 over 12 months at 10% flat: 1,200 of interest, 1,100 a month.
        final rate = EffectiveRate.solve(
          netPrincipalMinorUnits: 1200000,
          payments: _equal(12, 110000),
        );

        expect(rate, isNotNull);
        expect(rate!.annualPercent, greaterThan(18));
        expect(rate.annualPercent, lessThan(20.5));
        expect(rate.costAbovePrincipalMinorUnits, 120000);
        expect(rate.totalPaidMinorUnits, 1320000);
      },
    );

    test('a plan priced at the same headline rate for a shorter term costs '
        'more per year', () {
      final twelve = EffectiveRate.solve(
        netPrincipalMinorUnits: 1200000,
        payments: _equal(12, 110000),
      )!;
      // The same 10% flat over 24 months: 1,200 of interest, 550 a month.
      final twentyFour = EffectiveRate.solve(
        netPrincipalMinorUnits: 1200000,
        payments: _equal(24, 55000),
      )!;

      // Both are "10% flat", but the shorter plan returns the principal faster,
      // so its effective rate is the higher of the two.
      expect(twelve.annualPercent, greaterThan(twentyFour.annualPercent));
    });

    test('fees are part of the cost, not a footnote', () {
      // The same schedule, but 2% of the principal is taken as a fee up front,
      // so the borrower actually receives less than the nominal principal.
      final withoutFee = EffectiveRate.solve(
        netPrincipalMinorUnits: 1200000,
        payments: _equal(12, 110000),
      )!;
      final withFee = EffectiveRate.solve(
        netPrincipalMinorUnits: 1200000 - 24000,
        payments: _equal(12, 110000),
      )!;

      expect(withFee.annualPercent, greaterThan(withoutFee.annualPercent));
    });

    test('a plan that pays back no more than it borrowed has no rate', () {
      final rate = EffectiveRate.solve(
        netPrincipalMinorUnits: 1200000,
        payments: _equal(12, 100000),
      );
      expect(rate, isNull);
    });
  });
}
