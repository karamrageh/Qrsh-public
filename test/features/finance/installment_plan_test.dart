import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/finance/domain/ledger/installment_plan.dart';

InstallmentPlan _plan({
  required RateType type,
  double rate = 0.10,
  int principal = 1200000,
  int term = 12,
  int fee = 0,
}) => InstallmentPlan(
  principalMinorUnits: principal,
  termPeriods: term,
  frequency: PaymentFrequency.monthly,
  rateType: type,
  annualRate: rate,
  feeMinorUnits: fee,
);

void main() {
  group('an installment plan', () {
    test('a flat rate spreads the interest over the whole principal', () {
      final cost = InstallmentCost.of(_plan(type: RateType.flat))!;

      // 12,000 at 10% flat over 12 months: 1,100 a month, 13,200 in total.
      expect(cost.installmentMinorUnits, 110000);
      expect(cost.totalPaidMinorUnits, 1320000);
      expect(cost.costAbovePrincipalMinorUnits, 120000);
    });

    test('the effective rate is far above the headline on a flat plan', () {
      final cost = InstallmentCost.of(_plan(type: RateType.flat))!;
      expect(cost.effectiveAnnualPercent, greaterThan(18));
      expect(cost.effectiveAnnualPercent, lessThan(20.5));
    });

    test('the same headline on a declining balance costs the headline', () {
      final cost = InstallmentCost.of(_plan(type: RateType.declining))!;
      // A declining-balance plan at 10% really is about 10% a year. The small
      // excess over 10 is the installment being rounded to whole piastres: the
      // rate is solved from the schedule that will actually be paid.
      expect(cost.effectiveAnnualPercent, closeTo(10, 0.6));
      expect(cost.installmentMinorUnits, lessThan(110000));
    });

    test(
      'a fee raises the effective rate without changing the installment',
      () {
        final without = InstallmentCost.of(_plan(type: RateType.flat))!;
        final withFee = InstallmentCost.of(
          _plan(type: RateType.flat, fee: 24000),
        )!;

        expect(withFee.installmentMinorUnits, without.installmentMinorUnits);
        expect(
          withFee.effectiveAnnualPercent,
          greaterThan(without.effectiveAnnualPercent),
        );
      },
    );

    test(
      'a variable rate is calculated from the rate entered, nothing more',
      () {
        final cost = InstallmentCost.of(_plan(type: RateType.variable))!;
        expect(cost.effectiveAnnualPercent, closeTo(10, 0.6));
      },
    );

    test('an empty plan has no cost', () {
      expect(
        InstallmentCost.of(
          const InstallmentPlan(
            principalMinorUnits: 0,
            termPeriods: 0,
            frequency: PaymentFrequency.monthly,
            rateType: RateType.flat,
            annualRate: 0.1,
          ),
        ),
        isNull,
      );
    });
  });
}
