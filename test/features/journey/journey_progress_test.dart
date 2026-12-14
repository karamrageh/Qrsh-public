import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/domain/entities/money.dart';
import 'package:qrsh/features/finance/domain/entities/net_worth_snapshot.dart';
import 'package:qrsh/features/finance/domain/entities/transaction.dart';
import 'package:qrsh/features/gamification/domain/gamification.dart';
import 'package:qrsh/features/journey/domain/journey_progress.dart';

Account _account() => Account(
  id: 'a1',
  name: 'Cash',
  type: AccountType.cash,
  createdAt: DateTime(2026, 1, 1),
);

Transaction _expense(DateTime when, int amount) => Transaction(
  id: 't-${when.toIso8601String()}-$amount',
  type: TransactionType.expense,
  signedAmount: -amount,
  currency: Currency.egp,
  date: when,
  accountId: 'a1',
  createdAt: when,
  updatedAt: when,
);

NetWorthSnapshot _snapshot(DateTime when, int worth) => NetWorthSnapshot(
  dayKey: NetWorthSnapshot.dayKeyFor(when),
  capturedAt: when,
  netWorth: Money(worth, Currency.egp),
  totalAssets: Money(worth, Currency.egp),
  totalLiabilities: const Money(0, Currency.egp),
  totalCommitments: const Money(0, Currency.egp),
);

void main() {
  final now = DateTime(2026, 12, 14, 10);

  test('day 0 states no change rather than a zero', () {
    final progress = JourneyProgress.of(
      accounts: const [],
      transactions: const [],
      snapshots: const [],
      events: const [],
      now: now,
    );

    expect(progress.change.hasFirst, isFalse);
    expect(progress.change.difference.amount, 0);
    expect(progress.record.streak, 0);
    expect(progress.record.started, isFalse);
    expect(progress.stages.first.target, 2);
  });

  test('one reading is the first reading, with no change', () {
    final progress = JourneyProgress.of(
      accounts: [_account()],
      transactions: const [],
      snapshots: [_snapshot(DateTime(2026, 12, 10), 100000)],
      events: const [],
      now: now,
    );

    expect(progress.change.hasFirst, isTrue);
    expect(progress.change.hasChange, isFalse);
    expect(progress.change.series.length, 1);
  });

  test('the change is latest minus first, signed', () {
    final progress = JourneyProgress.of(
      accounts: [_account()],
      transactions: const [],
      snapshots: [
        _snapshot(DateTime(2026, 11, 1), 9800000),
        _snapshot(DateTime(2026, 12, 14), 10343000),
      ],
      events: const [],
      now: now,
    );

    expect(progress.change.difference.amount, 543000);
    expect(progress.change.isUp, isTrue);
    expect(progress.change.spanDays, 44);
  });

  test('the streak ends yesterday while today is still open', () {
    final progress = JourneyProgress.of(
      accounts: [_account()],
      transactions: [
        _expense(DateTime(2026, 12, 12), 1000),
        _expense(DateTime(2026, 12, 13), 1000),
      ],
      snapshots: const [],
      events: const [],
      now: now,
    );

    expect(progress.record.streak, 2);
    expect(progress.record.week.last, isFalse);
    // Nothing has been missed: today is still open, and the two days before it
    // both carry an entry.
    expect(progress.record.repairDay, isNull);
  });

  test('a day with no entry inside the window can be repaired', () {
    final progress = JourneyProgress.of(
      accounts: [_account()],
      transactions: [
        _expense(DateTime(2026, 12, 10), 1000),
        _expense(DateTime(2026, 12, 11), 1000),
        _expense(DateTime(2026, 12, 13), 1000),
      ],
      snapshots: const [],
      events: const [],
      now: now,
    );

    // The twelfth is the most recent missed day, and it is inside the window.
    expect(progress.record.repairDay, DateTime(2026, 12, 12));
    expect(progress.record.streak, 1);
  });

  test('the longest run survives a broken streak', () {
    final progress = JourneyProgress.of(
      accounts: [_account()],
      transactions: [
        for (var day = 1; day <= 5; day++)
          _expense(DateTime(2026, 12, day), 1000),
        _expense(DateTime(2026, 12, 13), 1000),
      ],
      snapshots: const [],
      events: const [],
      now: now,
    );

    expect(progress.record.streak, 1);
    expect(progress.record.longest, 5);
    expect(progress.record.longestIsMore, isTrue);
  });

  test('stage one completes on an account and a transaction', () {
    final progress = JourneyProgress.of(
      accounts: [_account()],
      transactions: [_expense(DateTime(2026, 12, 13), 1000)],
      snapshots: const [],
      events: const [],
      now: now,
    );

    expect(progress.stages.first.isComplete, isTrue);
    expect(progress.currentStage, greaterThan(0));
  });

  test('stage two counts days in a month against its denominator', () {
    final progress = JourneyProgress.of(
      accounts: [_account()],
      transactions: [
        for (var day = 1; day <= 7; day++)
          _expense(DateTime(2026, 12, day), 1000),
      ],
      snapshots: const [],
      events: const [],
      now: now,
    );

    expect(progress.stages[1].done, 7);
    expect(progress.stages[1].target, JourneyRules.stage2Days);
    expect(progress.stages[1].isComplete, isFalse);
  });

  test('stage five is six months of expenses, and says the target', () {
    final progress = JourneyProgress.of(
      accounts: [_account()],
      transactions: [
        _expense(DateTime(2026, 9, 5), 600000),
        _expense(DateTime(2026, 10, 5), 600000),
        _expense(DateTime(2026, 11, 5), 600000),
      ],
      snapshots: [_snapshot(DateTime(2026, 12, 1), 3600000)],
      events: const [],
      now: now,
    );

    expect(progress.monthlyExpenses.amount, 600000);
    expect(progress.stageFiveTarget.amount, 3600000);
    expect(progress.stages[4].target, 3600000);
    expect(progress.stages[4].isComplete, isTrue);
  });

  test('demo mode never counts toward the record', () {
    final progress = JourneyProgress.of(
      accounts: [_account()],
      transactions: [_expense(DateTime(2026, 12, 13), 1000)],
      snapshots: [_snapshot(DateTime(2026, 12, 13), 100000)],
      events: const [],
      now: now,
      demo: true,
    );

    expect(progress.record.streak, 0);
    expect(progress.change.hasFirst, isFalse);
    expect(progress.stages.first.done, 0);
  });

  test('milestones are the events already recorded, newest first', () {
    final progress = JourneyProgress.of(
      accounts: [_account()],
      transactions: const [],
      snapshots: const [],
      events: [
        XpEvent(
          id: '1',
          eventKey: XpEventKeys.firstAccount,
          xp: 50,
          source: 'account',
          occurredAt: DateTime(2026, 12, 1),
          createdAt: DateTime(2026, 12, 1),
        ),
        XpEvent(
          id: '2',
          eventKey: XpEventKeys.firstIncome,
          xp: 30,
          source: 'income',
          occurredAt: DateTime(2026, 12, 5),
          createdAt: DateTime(2026, 12, 5),
        ),
      ],
      now: now,
    );

    expect(progress.milestones.first.eventKey, XpEventKeys.firstIncome);
    expect(progress.milestones.first.xp, 30);
    expect(progress.nextMilestoneKey, XpEventKeys.firstExpense);
  });
}
