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
  /// period.
  ///
  /// A rotating savings group is this shape rather than a loan: the member pays
  /// in every round and takes the pot in one of them. Such a schedule can have
  /// more than one rate that zeroes it, so this returns the root closest to
  /// zero and verifies it: the smallest rate is the one that describes the
  /// arrangement rather than an artefact of the arithmetic.
  ///
  /// Returns null when the flows never change sign, or when no rate in the
  /// scanned range zeroes the schedule.
  static double? irr(List<ScheduledPayment> flows, {int periodsPerYear = 12}) {
    if (flows.isEmpty) return null;
    final hasPositive = flows.any((f) => f.amountMinorUnits > 0);
    final hasNegative = flows.any((f) => f.amountMinorUnits < 0);
    if (!hasPositive || !hasNegative) return null;

    var scale = 0.0;
    for (final flow in flows) {
      scale += flow.amountMinorUnits.abs();
    }
    final tolerance = scale * 1e-9;

    double npv(double rate) {
      var total = 0.0;
      for (final flow in flows) {
        total += flow.amountMinorUnits / math.pow(1 + rate, flow.period);
      }
      return total;
    }

    // The exact case first: a schedule that returns precisely what it took has
    // a rate of zero, and no scan will land on it exactly.
    if (npv(0).abs() <= tolerance) {
      return math.pow(1, periodsPerYear).toDouble() - 1;
    }

    const steps = 4000;
    const lowest = -0.95;
    const highest = 10.0;
    final roots = <double>[];
    var previousRate = lowest;
    var previousValue = npv(previousRate);
    for (var i = 1; i <= steps; i++) {
      final rate = lowest + (highest - lowest) * (i / steps);
      final value = npv(rate);
      if (previousValue.sign != value.sign) {
        var low = previousRate;
        var high = rate;
        for (var k = 0; k < 200; k++) {
          final mid = (low + high) / 2;
          if (npv(low) * npv(mid) <= 0) {
            high = mid;
          } else {
            low = mid;
          }
          if ((high - low).abs() < 1e-12) break;
        }
        roots.add((low + high) / 2);
      }
      previousRate = rate;
      previousValue = value;
    }
    if (roots.isEmpty) return null;

    roots.sort((a, b) => a.abs().compareTo(b.abs()));
    final periodic = roots.first;
    if (npv(periodic).abs() > tolerance * 1000) return null;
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
