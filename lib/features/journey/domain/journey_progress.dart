import '../../finance/domain/entities/account.dart';
import '../../finance/domain/entities/money.dart';
import '../../finance/domain/entities/net_worth_snapshot.dart';
import '../../finance/domain/entities/transaction.dart';
import '../../gamification/domain/gamification.dart';

/// The rules the Journey screen is judged by, in one place.
///
/// Every threshold here is a named constant so the screen can print the
/// denominator it used rather than implying one.
abstract final class JourneyRules {
  /// The last stage: this many months of expenses. Six, not twelve: twelve is
  /// the common rule and a decade-long climb, and the founder's call is that
  /// the last stage has to be reachable. One constant, printed on screen.
  static const int monthsOfExpenses = 6;

  /// Stage two: distinct days carrying an entry in one calendar month.
  static const int stage2Days = 10;

  /// Consecutive closed months a stage of stability or growth needs.
  static const int monthsInARow = 2;

  /// How long after a missed day it can still be filled, restoring the streak.
  static const int repairWindowDays = 2;

  /// The days shown in the week strip.
  static const int weekDays = 7;
}

/// One of the five stages, with the numbers that decide it.
class JourneyStage {
  const JourneyStage({
    required this.index,
    required this.done,
    required this.target,
    this.completedOn,
  });

  /// 1 to 5.
  final int index;

  /// How far the user has got, in the criterion's own unit.
  final int done;

  /// The denominator. Never zero.
  final int target;

  /// The day the stage was completed, when it has been.
  final DateTime? completedOn;

  bool get isComplete => done >= target;

  double get fraction => (done / target).clamp(0.0, 1.0);
}

/// The change since the first record, or the reason there is no change yet.
class JourneyChange {
  const JourneyChange({
    required this.first,
    required this.latest,
    required this.recordedDays,
    required this.spanDays,
    required this.series,
  });

  final NetWorthSnapshot? first;
  final NetWorthSnapshot? latest;

  /// Distinct days the user has recorded something, for the coverage line.
  final int recordedDays;

  /// Days between the first and the latest reading, inclusive.
  final int spanDays;

  /// The net worth series for the sparkline, oldest first.
  final List<Money> series;

  bool get hasChange => first != null && latest != null && first != latest;
  bool get hasFirst => first != null;

  /// Latest minus first. Zero when there is no change to state.
  Money get difference {
    final a = first;
    final b = latest;
    if (a == null || b == null) return const Money(0, Currency.egp);
    return Money(b.netWorth.amount - a.netWorth.amount, b.netWorth.currency);
  }

  bool get isUp => difference.amount > 0;

  /// True when the record is thinner than the calendar span it covers, so the
  /// screen says so instead of implying a daily history it does not have.
  bool get needsCoverageLine => recordedDays < spanDays;
}

/// The streak, the week, and the one missed day that can still be filled.
class JourneyRecord {
  const JourneyRecord({
    required this.streak,
    required this.longest,
    required this.week,
    required this.todayIndex,
    required this.repairDay,
    required this.monthDays,
    required this.monthDaysInMonth,
  });

  /// Counted days in the run that ends today, or yesterday while today is
  /// still open. Zero means the run has not started.
  final int streak;

  final int longest;

  /// Seven cells, oldest first. True where the day carries an entry.
  final List<bool> week;

  /// Which cell is today, so the screen can ring it.
  final int todayIndex;

  /// A missed day inside the repair window that has no entry, or null.
  final DateTime? repairDay;

  final int monthDays;
  final int monthDaysInMonth;

  bool get started => streak > 0;
  bool get longestIsMore => longest > streak;
}

/// A milestone the user has earned, read from the events already recorded.
class JourneyMilestone {
  const JourneyMilestone({
    required this.eventKey,
    required this.occurredAt,
    required this.xp,
  });

  final String eventKey;
  final DateTime occurredAt;

  /// What the milestone was worth when it was recorded. Kept as the record of
  /// the event, not as a score.
  final int xp;
}

/// Everything the Journey screen shows, computed from what is already stored.
class JourneyProgress {
  const JourneyProgress({
    required this.change,
    required this.stages,
    required this.currentStage,
    required this.record,
    required this.milestones,
    required this.nextMilestoneKey,
    required this.currentNetWorth,
    required this.monthlyExpenses,
    required this.stageFiveTarget,
  });

  final JourneyChange change;
  final List<JourneyStage> stages;

  /// Index into [stages] of the stage in progress, or the last one when all
  /// five are complete.
  final int currentStage;

  final JourneyRecord record;
  final List<JourneyMilestone> milestones;

  /// The first event key the user has not recorded, or null when all are done.
  final String? nextMilestoneKey;

  final Money currentNetWorth;
  final Money monthlyExpenses;

  /// What net worth has to reach for stage five, at the recorded expenses.
  final Money stageFiveTarget;

  JourneyStage get stage => stages[currentStage];

  /// Reads accounts, transactions, snapshots and the recorded milestone events.
  ///
  /// [demo] never contributes: demonstration figures are not the user's record,
  /// and counting them would make the streak and the stages a fiction.
  factory JourneyProgress.of({
    required List<Account> accounts,
    required List<Transaction> transactions,
    required List<NetWorthSnapshot> snapshots,
    required List<XpEvent> events,
    required DateTime now,
    bool demo = false,
  }) {
    final liveAccounts = demo
        ? const <Account>[]
        : accounts.where((a) => !a.archived).toList(growable: false);
    final liveTransactions = demo ? const <Transaction>[] : transactions;
    final liveSnapshots = demo
        ? const <NetWorthSnapshot>[]
        : (snapshots.toList()..sort((a, b) => a.dayKey.compareTo(b.dayKey)));
    final liveEvents = demo ? const <XpEvent>[] : events;

    final days = _recordedDays(liveTransactions, liveSnapshots);
    final today = DateTime(now.year, now.month, now.day);

    return JourneyProgress(
      change: _change(liveSnapshots, days, today),
      stages: _stages(
        accounts: liveAccounts,
        transactions: liveTransactions,
        snapshots: liveSnapshots,
        now: now,
      ),
      currentStage: 0,
      record: _record(days, today),
      milestones: _milestones(liveEvents),
      nextMilestoneKey: _nextMilestone(liveEvents),
      currentNetWorth: liveSnapshots.isEmpty
          ? const Money(0, Currency.egp)
          : liveSnapshots.last.netWorth,
      monthlyExpenses: _monthlyExpenses(liveTransactions, now),
      stageFiveTarget: _stageFiveTarget(liveTransactions, now),
    )._withCurrentStage();
  }

  JourneyProgress _withCurrentStage() {
    final index = stages.indexWhere((stage) => !stage.isComplete);
    return JourneyProgress(
      change: change,
      stages: stages,
      currentStage: index < 0 ? stages.length - 1 : index,
      record: record,
      milestones: milestones,
      nextMilestoneKey: nextMilestoneKey,
      currentNetWorth: currentNetWorth,
      monthlyExpenses: monthlyExpenses,
      stageFiveTarget: stageFiveTarget,
    );
  }

  // -- Days -----------------------------------------------------------------

  /// Distinct days carrying an entry: a transaction dated that day, or a net
  /// worth reading taken that day. Opening the app is not an entry.
  static Set<DateTime> _recordedDays(
    List<Transaction> transactions,
    List<NetWorthSnapshot> snapshots,
  ) {
    final days = <DateTime>{};
    for (final t in transactions) {
      days.add(DateTime(t.date.year, t.date.month, t.date.day));
    }
    for (final s in snapshots) {
      days.add(
        DateTime(s.capturedAt.year, s.capturedAt.month, s.capturedAt.day),
      );
    }
    return days;
  }

  // -- Change ---------------------------------------------------------------

  static JourneyChange _change(
    List<NetWorthSnapshot> snapshots,
    Set<DateTime> days,
    DateTime today,
  ) {
    if (snapshots.isEmpty) {
      return JourneyChange(
        first: null,
        latest: null,
        recordedDays: days.length,
        spanDays: 1,
        series: const [],
      );
    }
    final first = snapshots.first;
    final latest = snapshots.last;
    final span =
        DateTime(
              latest.capturedAt.year,
              latest.capturedAt.month,
              latest.capturedAt.day,
            )
            .difference(
              DateTime(
                first.capturedAt.year,
                first.capturedAt.month,
                first.capturedAt.day,
              ),
            )
            .inDays +
        1;
    return JourneyChange(
      first: first,
      latest: latest,
      recordedDays: days.length,
      spanDays: span < 1 ? 1 : span,
      series: snapshots.map((s) => s.netWorth).toList(growable: false),
    );
  }

  // -- Record ---------------------------------------------------------------

  static JourneyRecord _record(Set<DateTime> days, DateTime today) {
    var streak = 0;
    var cursor = today;
    // A day that is still open does not break the run: start from today when
    // it has an entry, and from yesterday when it does not.
    if (!days.contains(today)) {
      cursor = today.subtract(const Duration(days: 1));
    }
    while (days.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    var longest = streak;
    if (days.isNotEmpty) {
      final sorted = days.toList()..sort();
      var run = 1;
      for (var i = 1; i < sorted.length; i++) {
        final gap = sorted[i].difference(sorted[i - 1]).inDays;
        run = gap == 1 ? run + 1 : 1;
        if (run > longest) longest = run;
      }
    }

    final week = <bool>[];
    for (var i = JourneyRules.weekDays - 1; i >= 0; i--) {
      week.add(days.contains(today.subtract(Duration(days: i))));
    }

    DateTime? repair;
    for (var i = 1; i <= JourneyRules.repairWindowDays; i++) {
      final day = today.subtract(Duration(days: i));
      if (!days.contains(day)) {
        repair = day;
        break;
      }
    }

    final monthDays = days
        .where((d) => d.year == today.year && d.month == today.month)
        .length;

    return JourneyRecord(
      streak: streak,
      longest: longest,
      week: week,
      todayIndex: JourneyRules.weekDays - 1,
      repairDay: repair,
      monthDays: monthDays,
      monthDaysInMonth: DateTime(today.year, today.month + 1, 0).day,
    );
  }

  // -- Stages ---------------------------------------------------------------

  static List<JourneyStage> _stages({
    required List<Account> accounts,
    required List<Transaction> transactions,
    required List<NetWorthSnapshot> snapshots,
    required DateTime now,
  }) {
    // Stage 1: one account and one transaction, two facts.
    final facts =
        (accounts.isNotEmpty ? 1 : 0) + (transactions.isNotEmpty ? 1 : 0);

    // Stage 2: distinct days carrying an entry in a calendar month, best month
    // so far, because a month already spent is still evidence.
    final perMonth = <String, Set<int>>{};
    for (final t in transactions) {
      final key = '${t.date.year}-${t.date.month}';
      perMonth.putIfAbsent(key, () => <int>{}).add(t.date.day);
    }
    final bestMonthDays = perMonth.isEmpty
        ? 0
        : perMonth.values
              .map((days) => days.length)
              .reduce((a, b) => a > b ? a : b);

    // Stage 3: consecutive closed months with a non-negative net cash flow.
    final flows = <String, int>{};
    for (final t in transactions) {
      final month = DateTime(t.date.year, t.date.month);
      if (!month.isBefore(DateTime(now.year, now.month))) continue;
      final key = '${t.date.year}-${t.date.month}';
      flows[key] = (flows[key] ?? 0) + t.signedAmount;
    }
    final stableMonths = _consecutiveMonths(
      flows.keys.toList()..sort(),
      (key) => flows[key]! >= 0,
    );

    // Stage 4: consecutive closed months where the last reading of the month
    // is higher than the last reading of the month before.
    final lastOfMonth = <String, int>{};
    for (final s in snapshots) {
      lastOfMonth['${s.capturedAt.year}-${s.capturedAt.month}'] =
          s.netWorth.amount;
    }
    final monthKeys = lastOfMonth.keys.toList()..sort();
    var growing = 0;
    var run = 0;
    for (var i = 1; i < monthKeys.length; i++) {
      final up = lastOfMonth[monthKeys[i]]! > lastOfMonth[monthKeys[i - 1]]!;
      run = up ? run + 1 : 0;
      if (run > growing) growing = run;
    }

    // Stage 5: net worth against months of expenses.
    final expenses = _monthlyExpenses(transactions, now);
    final target = expenses.amount * JourneyRules.monthsOfExpenses;
    final netWorth = snapshots.isEmpty ? 0 : snapshots.last.netWorth.amount;

    return [
      JourneyStage(index: 1, done: facts, target: 2),
      JourneyStage(
        index: 2,
        done: bestMonthDays > JourneyRules.stage2Days
            ? JourneyRules.stage2Days
            : bestMonthDays,
        target: JourneyRules.stage2Days,
      ),
      JourneyStage(
        index: 3,
        done: stableMonths,
        target: JourneyRules.monthsInARow,
      ),
      JourneyStage(index: 4, done: growing, target: JourneyRules.monthsInARow),
      JourneyStage(
        index: 5,
        done: target <= 0 ? 0 : netWorth.clamp(0, target).toInt(),
        target: target <= 0 ? 1 : target,
      ),
    ];
  }

  /// The longest run of consecutive months, oldest first, that satisfies
  /// [counts], capped at the stage's requirement.
  static int _consecutiveMonths(
    List<String> sortedKeys,
    bool Function(String) counts,
  ) {
    var best = 0;
    var run = 0;
    for (final key in sortedKeys) {
      run = counts(key) ? run + 1 : 0;
      if (run > best) best = run;
    }
    return best > JourneyRules.monthsInARow ? JourneyRules.monthsInARow : best;
  }

  /// Average monthly expenses over the last three closed months, when there are
  /// any; otherwise the expenses of the months that do exist.
  static Money _monthlyExpenses(List<Transaction> transactions, DateTime now) {
    final totals = <String, int>{};
    for (final t in transactions) {
      if (t.signedAmount >= 0) continue;
      final month = DateTime(t.date.year, t.date.month);
      if (!month.isBefore(DateTime(now.year, now.month))) continue;
      final key = '${t.date.year}-${t.date.month}';
      totals[key] = (totals[key] ?? 0) + -t.signedAmount;
    }
    if (totals.isEmpty) return const Money(0, Currency.egp);
    final keys = totals.keys.toList()..sort();
    final recent = keys.length > 3 ? keys.sublist(keys.length - 3) : keys;
    final sum = recent.fold<int>(0, (total, key) => total + totals[key]!);
    return Money(sum ~/ recent.length, Currency.egp);
  }

  static Money _stageFiveTarget(List<Transaction> transactions, DateTime now) {
    final expenses = _monthlyExpenses(transactions, now);
    return Money(expenses.amount * JourneyRules.monthsOfExpenses, Currency.egp);
  }

  // -- Milestones -----------------------------------------------------------

  static List<JourneyMilestone> _milestones(List<XpEvent> events) {
    final sorted = events.toList()
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    return sorted
        .map(
          (e) => JourneyMilestone(
            eventKey: e.eventKey,
            occurredAt: e.occurredAt,
            xp: e.xp,
          ),
        )
        .toList(growable: false);
  }

  static String? _nextMilestone(List<XpEvent> events) {
    final earned = events.map((e) => e.eventKey).toSet();
    for (final key in XpEventKeys.all) {
      if (!earned.contains(key)) return key;
    }
    return null;
  }
}
