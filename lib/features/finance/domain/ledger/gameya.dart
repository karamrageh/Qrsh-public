import 'effective_rate.dart';

/// An Egyptian rotating savings group: a fixed contribution, a fixed number of
/// members, one payout each round, and a turn order.
///
/// Nothing here is income or expense. A member pays in and later takes the pot;
/// the money moves between what they hold and what they are owed or owe. What
/// differs by turn is the cost of the arrangement, and that is what this
/// calculates.
class Gameya {
  const Gameya({
    required this.contributionMinorUnits,
    required this.memberCount,
    this.feeTotalMinorUnits = 0,
    this.roundsPerYear = 12,
    this.remainderMinorUnits = 0,
  });

  /// What every member pays every round.
  final int contributionMinorUnits;

  /// Members, and therefore rounds: one payout per round.
  final int memberCount;

  /// The administrative fee, a fixed total per member. Its timing is what makes
  /// positions differ, so it is never spread as a flat per-round deduction from
  /// everyone.
  final int feeTotalMinorUnits;

  final int roundsPerYear;

  /// A gam'eya entered the way a member actually knows it: the size of the pot,
  /// the monthly instalment, and the fee.
  ///
  /// Many Egyptian gam'eyas are run by companies that manage the group, so the
  /// member is never told how many people are in it. The count is derived here,
  /// and when the pot does not divide evenly by the instalment the remainder is
  /// kept and reported rather than rounded away: inventing a member who does
  /// not exist would put a number on the screen that is simply false.
  factory Gameya.fromPot({
    required int potMinorUnits,
    required int installmentMinorUnits,
    int feeTotalMinorUnits = 0,
    int roundsPerYear = 12,
  }) {
    final members = installmentMinorUnits <= 0
        ? 0
        : potMinorUnits ~/ installmentMinorUnits;
    return Gameya(
      contributionMinorUnits: installmentMinorUnits,
      memberCount: members,
      feeTotalMinorUnits: feeTotalMinorUnits,
      roundsPerYear: roundsPerYear,
      remainderMinorUnits: installmentMinorUnits <= 0
          ? 0
          : potMinorUnits % installmentMinorUnits,
    );
  }

  /// What the pot leaves over when divided by the instalment. Zero when the
  /// division is exact.
  final int remainderMinorUnits;

  /// Whether the pot divided exactly by the instalment.
  bool get isExact => remainderMinorUnits == 0;

  /// What the member whose turn it is receives: every member's contribution for
  /// that round. The fee is charged to the member separately, not taken out of
  /// the pot.
  int get payoutMinorUnits => contributionMinorUnits * memberCount;

  /// The fee charged to the member in [round], for a member whose payout falls
  /// in [position].
  ///
  /// A fixed total collected in equal instalments across the rounds up to and
  /// including the payout round: collecting in round one pays the whole fee in
  /// round one, collecting in round four pays a quarter of it in each of the
  /// first four. The nominal total is identical for every position; only the
  /// timing differs, and the remainder is placed in the earliest rounds so the
  /// total is exact to the piastre.
  int feeInRound({required int round, required int position}) {
    if (feeTotalMinorUnits == 0 || position < 1 || round > position) return 0;
    final base = feeTotalMinorUnits ~/ position;
    final remainder = feeTotalMinorUnits % position;
    return round <= remainder ? base + 1 : base;
  }

  /// The member's signed cash flows by round: contributions and fee out, the
  /// pot in on their own round.
  List<ScheduledPayment> flowsFor(int position) {
    if (position < 1 || position > memberCount) return const [];
    return [
      for (var round = 1; round <= memberCount; round++)
        ScheduledPayment(
          period: round - 1,
          amountMinorUnits:
              -contributionMinorUnits -
              feeInRound(round: round, position: position) +
              (round == position ? payoutMinorUnits : 0),
        ),
    ];
  }

  /// What the arrangement costs a member in [position], as an annual rate.
  ///
  /// The early seat is borrowing from the members who come after it, and the
  /// late seat is lending to the ones before. Neither is automatically better:
  /// the fee's timing is what decides, so both are computed and neither is
  /// asserted.
  double? effectiveAnnualRateFor(int position) =>
      EffectiveRate.irr(flowsFor(position), periodsPerYear: roundsPerYear);

  /// Every position with its effective annual rate, in turn order.
  ///
  /// A middle seat can have no single rate that describes it: its cash flows
  /// change direction in a way no one annual rate reproduces. Those positions
  /// are left out rather than given a number that would not mean anything, and
  /// the screen says how many of them there are.
  List<({int position, double annualRate})> get positions {
    final result = <({int position, double annualRate})>[];
    for (var position = 1; position <= memberCount; position++) {
      final rate = effectiveAnnualRateFor(position);
      if (rate == null) continue;
      result.add((position: position, annualRate: rate));
    }
    return result;
  }
}
