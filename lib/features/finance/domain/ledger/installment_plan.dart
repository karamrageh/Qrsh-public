import 'dart:math' as math;

import 'effective_rate.dart';

/// How often the installment falls due.
enum PaymentFrequency {
  monthly(periodsPerYear: 12),
  quarterly(periodsPerYear: 4),
  weekly(periodsPerYear: 52);

  const PaymentFrequency({required this.periodsPerYear});

  final int periodsPerYear;
}

/// How the interest is charged.
enum RateType {
  /// Interest on the original principal for the whole term. The headline rate
  /// on most Egyptian installment offers, and the one that hides the real cost.
  flat,

  /// Interest on what is still outstanding, which is what the headline rate
  /// claims to mean.
  declining,

  /// A rate that moves. The app can only calculate with the rate entered, and
  /// says so rather than pretending to know the future.
  variable,
}

/// An installment or debt offer, as the person entered it.
class InstallmentPlan {
  const InstallmentPlan({
    required this.principalMinorUnits,
    required this.termPeriods,
    required this.frequency,
    required this.rateType,
    required this.annualRate,
    this.feeMinorUnits = 0,
    this.startDate,
  });

  final int principalMinorUnits;
  final int termPeriods;
  final PaymentFrequency frequency;
  final RateType rateType;

  /// The rate the offer quotes, as a fraction per year (0.10 for 10%).
  final double annualRate;

  /// Fees charged for the plan, in minor units. They reduce what the borrower
  /// actually receives, which is what makes them part of the cost.
  final int feeMinorUnits;
  final DateTime? startDate;
}

/// What the plan actually costs, calculated from the offer as entered.
class InstallmentCost {
  const InstallmentCost({
    required this.installmentMinorUnits,
    required this.totalPaidMinorUnits,
    required this.netReceivedMinorUnits,
    required this.rate,
    required this.plan,
  });

  final int installmentMinorUnits;
  final int totalPaidMinorUnits;
  final int netReceivedMinorUnits;
  final EffectiveRate rate;
  final InstallmentPlan plan;

  int get costAbovePrincipalMinorUnits =>
      totalPaidMinorUnits - plan.principalMinorUnits;

  double get effectiveAnnualPercent => rate.annualPercent;

  /// The installment, total paid, cost above principal and effective annual
  /// rate for [plan], or null when the numbers cannot produce one.
  ///
  /// Nothing here is a quote: every figure is a calculation from what the person
  /// entered, and the screen says so.
  static InstallmentCost? of(InstallmentPlan plan) {
    if (plan.principalMinorUnits <= 0 || plan.termPeriods <= 0) return null;
    final periodsPerYear = plan.frequency.periodsPerYear;
    final periodicRate = plan.annualRate / periodsPerYear;

    final int installment;
    switch (plan.rateType) {
      case RateType.flat:
        // Interest on the original principal for the whole term.
        final totalInterest =
            plan.principalMinorUnits *
            plan.annualRate *
            plan.termPeriods /
            periodsPerYear;
        installment =
            ((plan.principalMinorUnits + totalInterest) / plan.termPeriods)
                .round();
      case RateType.declining:
      case RateType.variable:
        if (periodicRate == 0) {
          installment = (plan.principalMinorUnits / plan.termPeriods).round();
        } else {
          final factor =
              1 - math.pow(1 + periodicRate, -plan.termPeriods).toDouble();
          installment = (plan.principalMinorUnits * periodicRate / factor)
              .round();
        }
    }

    final payments = [
      for (var period = 1; period <= plan.termPeriods; period++)
        ScheduledPayment(period: period, amountMinorUnits: installment),
    ];
    final rate = EffectiveRate.solve(
      netPrincipalMinorUnits: plan.principalMinorUnits - plan.feeMinorUnits,
      payments: payments,
      periodsPerYear: periodsPerYear,
    );
    if (rate == null) return null;

    return InstallmentCost(
      installmentMinorUnits: installment,
      totalPaidMinorUnits: installment * plan.termPeriods,
      netReceivedMinorUnits: plan.principalMinorUnits - plan.feeMinorUnits,
      rate: rate,
      plan: plan,
    );
  }
}
