import 'dart:math' as math;

/// One payment in a schedule: how much, and which period it falls in.
class ScheduledPayment {
  const ScheduledPayment({
    required this.period,
    required this.amountMinorUnits,
  });

  /// Zero-based period index. Period 0 is the moment the money is received.
  final int period;
  final int amountMinorUnits;
}

/// What a schedule actually costs, as an annual rate.
class EffectiveRate {
  const EffectiveRate({
    required this.periodicRate,
    required this.annualRate,
    required this.totalPaidMinorUnits,
    required this.principalMinorUnits,
  });

  /// The rate per period (a month, for a monthly plan), as a fraction.
  final double periodicRate;

  /// The same rate expressed per year, as a fraction. This is the number that
  /// makes two offers comparable.
  final double annualRate;

  final int totalPaidMinorUnits;
  final int principalMinorUnits;

  /// Everything paid above the principal, in minor units.
  int get costAbovePrincipalMinorUnits =>
      totalPaidMinorUnits - principalMinorUnits;

  double get annualPercent => annualRate * 100;

  /// Solves for the rate that makes the present value of [payments] equal to
  /// what was actually received, [netPrincipalMinorUnits].
  ///
  /// This is the point of the whole calculation: a headline rate is quoted on
  /// the original principal for the whole term, while the principal is only
  /// outstanding for part of it. The rate that makes the cash flows balance is
  /// the real cost, and it is the only figure two offers can be compared on.
  ///
  /// Returns null when the payments never exceed the principal (a free loan, or
  /// a schedule that pays back less than it received), because there is no
  /// positive rate to solve for and inventing one would be a lie.
  /// The rate that makes the present value of a signed cash-flow schedule
  /// zero: positive amounts received, negative amounts paid, each at its
  /// period. Used where there is no single principal and a single schedule of
  /// payments, which is the gam'eya's shape.
  ///
  /// Returns null when the flows never change sign (nothing to solve) or when
  /// no rate in the bracket works.
  static double? irr(List<ScheduledPayment> flows, {int periodsPerYear = 12}) {
    if (flows.isEmpty) return null;
    final hasPositive = flows.any((f) => f.amountMinorUnits > 0);
    final hasNegative = flows.any((f) => f.amountMinorUnits < 0);
    if (!hasPositive || !hasNegative) return null;

    double npv(double rate) {
      var total = 0.0;
      for (final flow in flows) {
        total += flow.amountMinorUnits / math.pow(1 + rate, flow.period);
      }
      return total;
    }

    // Scan for a bracket rather than assuming one: a rotating savings group's
    // schedule changes sign at a single round, so the present value can be
    // positive on both sides of a naive starting range.
    const steps = 2000;
    const lowest = -0.99;
    const highest = 50.0;
    var low = 0.0;
    var high = 0.0;
    var bracketed = false;
    var previousRate = lowest;
    var previousValue = npv(previousRate);
    if (previousValue.abs() < 1e-9) {
      return math.pow(1 + previousRate, periodsPerYear).toDouble() - 1;
    }
    for (var i = 1; i <= steps; i++) {
      final rate = lowest + (highest - lowest) * (i / steps);
      final value = npv(rate);
      if (value.abs() < 1e-9) {
        return math.pow(1 + rate, periodsPerYear).toDouble() - 1;
      }
      if (previousValue.sign != value.sign) {
        low = previousRate;
        high = rate;
        bracketed = true;
        break;
      }
      previousRate = rate;
      previousValue = value;
    }
    if (!bracketed) return null;

    for (var i = 0; i < 200; i++) {
      final mid = (low + high) / 2;
      final value = npv(mid);
      if (npv(low) * value <= 0) {
        high = mid;
      } else {
        low = mid;
      }
      if ((high - low).abs() < 1e-12) break;
    }
    final periodic = (low + high) / 2;
    return math.pow(1 + periodic, periodsPerYear).toDouble() - 1;
  }

  static EffectiveRate? solve({
    required int netPrincipalMinorUnits,
    required List<ScheduledPayment> payments,
    int periodsPerYear = 12,
  }) {
    if (netPrincipalMinorUnits <= 0 || payments.isEmpty) return null;
    final totalPaid = payments.fold<int>(
      0,
      (sum, p) => sum + p.amountMinorUnits,
    );
    if (totalPaid <= netPrincipalMinorUnits) return null;

    double presentValue(double rate) {
      var total = 0.0;
      for (final payment in payments) {
        total += payment.amountMinorUnits / math.pow(1 + rate, payment.period);
      }
      return total;
    }

    // The present value falls as the rate rises, so bisection on a bracket that
    // contains the answer is enough and cannot diverge.
    var low = -0.5;
    var high = 1.0;
    while (presentValue(high) > netPrincipalMinorUnits && high < 100) {
      high *= 2;
    }
    if (presentValue(high) > netPrincipalMinorUnits) return null;

    for (var i = 0; i < 200; i++) {
      final mid = (low + high) / 2;
      final value = presentValue(mid);
      if (value > netPrincipalMinorUnits) {
        low = mid;
      } else {
        high = mid;
      }
      if ((high - low).abs() < 1e-10) break;
    }
    final periodic = (low + high) / 2;
    final annual = math.pow(1 + periodic, periodsPerYear).toDouble() - 1;

    return EffectiveRate(
      periodicRate: periodic,
      annualRate: annual,
      totalPaidMinorUnits: totalPaid,
      principalMinorUnits: netPrincipalMinorUnits,
    );
  }
}
