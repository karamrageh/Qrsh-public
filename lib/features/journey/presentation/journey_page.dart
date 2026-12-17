import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/design_tokens/design_tokens.dart';
import '../../../core/localization/app_finance_format.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/routing/qrsh_page_route.dart';
import '../../../shared/widgets/qrsh_widgets.dart';
import '../../finance/domain/entities/money.dart';
import '../../gamification/domain/gamification.dart';
import '../../shell/presentation/quick_add_sheet.dart';
import '../../transactions/presentation/transactions_page.dart';
import '../../wealth/presentation/wealth_page.dart';
import '../domain/journey_progress.dart';
import 'journey_sheets.dart';
import 'stage_flourish.dart';

/// رحلة: the record of what the user has done with money, and the evidence it
/// is getting better.
///
/// Four blocks, in this order, and nothing else: the change since the first
/// reading, the stage they are in with the numbers that decide it, the record
/// of days, and the milestones they have earned. There is no score on this
/// screen: the ladder it described could not be climbed, and a figure that
/// cannot move is worse than no figure.
///
/// Every block carries a number and goes somewhere real. Where a block has
/// nothing to show it states the number it is missing and the action that
/// produces it.
class JourneyPage extends ConsumerStatefulWidget {
  const JourneyPage({super.key, this.onOpenWealth, this.onOpenMoney});

  /// Where the change block leads. The shell switches to the Wealth tab; a
  /// test or a pushed copy falls back to pushing the screen itself.
  final VoidCallback? onOpenWealth;

  /// Where the stage sheet's account and month rows lead.
  final VoidCallback? onOpenMoney;

  @override
  ConsumerState<JourneyPage> createState() => _JourneyPageState();
}

class _JourneyPageState extends ConsumerState<JourneyPage> {
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final finance = ref.watch(financeProvider);

    final progress = JourneyProgress.of(
      accounts: finance.accounts,
      transactions: finance.transactions,
      snapshots: finance.netWorthSnapshots,
      events: finance.xpEvents,
      now: DateTime.now(),
      demo: settings.demoData,
    );

    return Scaffold(
      appBar: AppBar(title: Text(s.journeyTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.spaceLg),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppDimensions.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ChangeBlock(
                    progress: progress,
                    strings: s,
                    onOpenWealth: widget.onOpenWealth ?? _pushWealth,
                    onRecordFirst: _openQuickAdd,
                  ),
                  const SizedBox(height: AppDimensions.spaceMd),
                  _StageBlock(
                    progress: progress,
                    strings: s,
                    onOpenSheet: () => _openStageSheet(progress, s),
                  ),
                  const SizedBox(height: AppDimensions.spaceMd),
                  _RecordBlock(
                    progress: progress,
                    strings: s,
                    onOpenDay: _openDay,
                    onOpenMonth: () => _openMonthSheet(progress, s),
                    onRepair: (day) => _openQuickAdd(day: day),
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),
                  SectionHeader(title: s.journeyMilestones),
                  _MilestonesBlock(
                    progress: progress,
                    strings: s,
                    onOpenMilestone: _openMilestoneDestination,
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _pushWealth() {
    QrshPageRoute.push<void>(context, const WealthPage());
  }

  Future<void> _openQuickAdd({DateTime? day}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => QuickAddSheet(initialDate: day),
    );
  }

  Future<void> _openDay(DateTime day) {
    return QrshPageRoute.push<void>(
      context,
      TransactionsPage(initialDate: day),
    );
  }

  void _openStageSheet(JourneyProgress progress, AppStrings s) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => JourneyStageSheet(progress: progress, strings: s),
    );
  }

  void _openMonthSheet(JourneyProgress progress, AppStrings s) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => JourneyMonthSheet(
        progress: progress,
        strings: s,
        onOpenDay: (day) {
          Navigator.pop(context);
          _openDay(day);
        },
      ),
    );
  }

  /// A milestone goes to the thing it records, not to a badge.
  void _openMilestoneDestination(JourneyMilestone milestone) {
    switch (milestone.eventKey) {
      case XpEventKeys.firstAccount:
      case XpEventKeys.firstIncome:
      case XpEventKeys.firstExpense:
      case XpEventKeys.firstTransfer:
      case XpEventKeys.firstBorrowing:
      case XpEventKeys.firstRepayment:
        widget.onOpenMoney?.call();
      case XpEventKeys.firstAsset:
      case XpEventKeys.firstAssetValuation:
        widget.onOpenWealth?.call();
    }
  }
}

String _money(AppStrings s, Money value) =>
    AppFinanceFormat.money(value, locale: s.locale, symbol: s.currency);

String _date(AppStrings s, DateTime when) =>
    AppFinanceFormat.date(when, locale: s.locale);

/// Block one: net worth now against net worth at the first reading.
class _ChangeBlock extends StatelessWidget {
  const _ChangeBlock({
    required this.progress,
    required this.strings,
    required this.onOpenWealth,
    required this.onRecordFirst,
  });

  final JourneyProgress progress;
  final AppStrings strings;
  final VoidCallback onOpenWealth;
  final VoidCallback onRecordFirst;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final change = progress.change;
    final s = strings;

    // Day 0: no reading at all. Not a zero, and not an empty card: the number
    // that is missing, and the one action that produces it.
    if (!change.hasFirst) {
      return QrshCard(
        key: const ValueKey('journey-change-empty'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.journeyFirstNotRecorded, style: theme.textTheme.titleSmall),
            const SizedBox(height: AppDimensions.spaceXs),
            Text(
              s.daysOfTarget(0, 1),
              style: AppTypography.number(
                size: 32,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppDimensions.spaceSm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: QrshSecondaryButton(
                key: const ValueKey('journey-record-first'),
                label: s.journeyRecordFirstAccount,
                onPressed: onRecordFirst,
              ),
            ),
          ],
        ),
      );
    }

    // Day 1: one reading. The figure is that reading, and there is no change
    // to state, so no arrow and no sparkline.
    if (!change.hasChange) {
      return QrshCard(
        key: const ValueKey('journey-change-first'),
        onTap: onOpenWealth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.journeyFirstOnly,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppDimensions.spaceXs),
            Text(
              _money(s, change.latest!.netWorth),
              style: AppTypography.number(
                size: 32,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppDimensions.spaceXs),
            Text(
              _date(s, change.latest!.capturedAt),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    final difference = change.difference;
    final up = change.isUp;
    final tone = up ? theme.colorScheme.tertiary : theme.colorScheme.error;
    return QrshCard(
      key: const ValueKey('journey-change'),
      onTap: onOpenWealth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.journeySinceFirst,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: AppDimensions.iconSm,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceXs),
          Row(
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    _money(s, difference),
                    key: const ValueKey('journey-change-figure'),
                    maxLines: 1,
                    style: AppTypography.number(size: 32, color: tone),
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.spaceSm),
              Text(
                up ? s.journeyRose : s.journeyFell,
                style: theme.textTheme.bodyLarge?.copyWith(color: tone),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceXs),
          Text(
            s.journeyFromToAmount(
              _money(s, change.first!.netWorth),
              _date(s, change.first!.capturedAt),
              _money(s, change.latest!.netWorth),
            ),
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (change.needsCoverageLine) ...[
            const SizedBox(height: AppDimensions.spaceXs),
            Text(
              s.journeyCoverageLine(change.recordedDays),
              key: const ValueKey('journey-coverage'),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (change.series.length >= 2) ...[
            const SizedBox(height: AppDimensions.spaceSm),
            SizedBox(
              height: 48,
              child: CustomPaint(
                painter: JourneySparklinePainter(
                  values: change.series.map((m) => m.amount).toList(),
                  color: tone,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Block two: the stage in progress, with the numbers that decide it.
class _StageBlock extends StatelessWidget {
  const _StageBlock({
    required this.progress,
    required this.strings,
    required this.onOpenSheet,
  });

  final JourneyProgress progress;
  final AppStrings strings;
  final VoidCallback onOpenSheet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = strings;
    final stage = progress.stage;
    final names = [s.stage1, s.stage2, s.stage3, s.stage4, s.stage5];
    final criteria = [
      s.stage1Criterion,
      s.stage2Criterion,
      s.stage3Criterion,
      s.stage4Criterion,
      s.stage5Criterion,
    ];
    final index = progress.currentStage;
    final nextIndex = index + 1;
    final completedOn = stage.completedOn;

    return StageFlourish(
      completed: completedOn != null,
      child: QrshCard(
        key: const ValueKey('journey-stage'),
        onTap: onOpenSheet,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(names[index], style: theme.textTheme.titleLarge),
            const SizedBox(height: 2),
            Text(
              s.stagePosition(index + 1, names.length),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppDimensions.spaceXs),
            Text(
              criteria[index],
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppDimensions.spaceSm),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusFull,
                    ),
                    child: LinearProgressIndicator(
                      value: stage.fraction,
                      minHeight: 6,
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceSm),
                Text(
                  s.daysOfTarget(stage.done, stage.target),
                  key: const ValueKey('journey-stage-numbers'),
                  style: AppTypography.number(size: 14),
                ),
              ],
            ),
            if (completedOn != null) ...[
              const SizedBox(height: AppDimensions.spaceXs),
              Text(
                s.journeyStageCompletedLine(index + 1, _date(s, completedOn)),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.tertiary,
                ),
              ),
            ] else if (nextIndex < names.length) ...[
              const SizedBox(height: AppDimensions.spaceXs),
              Text(
                s.journeyNextLine(names[nextIndex], criteria[nextIndex]),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Block three: the streak, this week, and the one missed day that can still
/// be filled.
class _RecordBlock extends StatelessWidget {
  const _RecordBlock({
    required this.progress,
    required this.strings,
    required this.onOpenDay,
    required this.onOpenMonth,
    required this.onRepair,
  });

  final JourneyProgress progress;
  final AppStrings strings;
  final ValueChanged<DateTime> onOpenDay;
  final VoidCallback onOpenMonth;
  final ValueChanged<DateTime> onRepair;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = strings;
    final record = progress.record;
    final today = DateTime.now();
    final startOfWeek = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(Duration(days: JourneyRules.weekDays - 1));

    return QrshCard(
      key: const ValueKey('journey-record'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            key: const ValueKey('journey-month-open'),
            onTap: onOpenMonth,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    s.journeyThisWeek,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                Flexible(
                  child: Text(
                    s.journeyMonthLine(
                      record.monthDays,
                      record.monthDaysInMonth,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  size: AppDimensions.iconSm,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.spaceSm),
          Row(
            children: [
              for (var i = 0; i < record.week.length; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.spaceXs / 2,
                    ),
                    child: _DayCell(
                      recorded: record.week[i],
                      isToday: i == record.todayIndex,
                      onTap: () =>
                          onOpenDay(startOfWeek.add(Duration(days: i))),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceMd),
          if (!record.started) ...[
            Text(
              s.journeyStreakNone,
              key: const ValueKey('journey-streak-none'),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppDimensions.spaceXs),
            Text(
              s.journeyStreakNoneHint,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ] else ...[
            Text(
              s.journeyStreakLine(record.streak),
              key: const ValueKey('journey-streak'),
              style: AppTypography.number(
                size: 24,
                color: theme.colorScheme.onSurface,
              ),
            ),
            if (record.longestIsMore) ...[
              const SizedBox(height: AppDimensions.spaceXs),
              Text(
                s.journeyLongestLine(record.longest),
                key: const ValueKey('journey-longest'),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
          if (record.repairDay case final day?) ...[
            const SizedBox(height: AppDimensions.spaceSm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: QrshSecondaryButton(
                key: const ValueKey('journey-repair'),
                label: s.journeyRepairLine(_date(s, day)),
                onPressed: () => onRepair(day),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.recorded,
    required this.isToday,
    required this.onTap,
  });

  final bool recorded;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: recorded ? 'recorded' : 'no entry',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        child: Container(
          height: 36,
          decoration: BoxDecoration(
            color: recorded ? theme.colorScheme.primary : null,
            borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
            border: Border.all(
              color: isToday
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline,
              width: isToday ? AppDimensions.focusRingWidth : 1,
            ),
          ),
        ),
      ),
    );
  }
}

/// Block four: the milestones actually earned, and the next one.
class _MilestonesBlock extends StatelessWidget {
  const _MilestonesBlock({
    required this.progress,
    required this.strings,
    required this.onOpenMilestone,
  });

  final JourneyProgress progress;
  final AppStrings strings;
  final ValueChanged<JourneyMilestone> onOpenMilestone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = strings;
    final earned = progress.milestones.take(3).toList(growable: false);
    final next = progress.nextMilestoneKey;

    if (earned.isEmpty) {
      return QrshCard(
        key: const ValueKey('journey-milestones-empty'),
        child: QrshEmptyState(
          icon: Icons.flag_outlined,
          title: s.journeyNoMilestones,
          message: s.stage1Criterion,
          dense: true,
        ),
      );
    }

    return QrshCard(
      key: const ValueKey('journey-milestones'),
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < earned.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 16),
            InkWell(
              key: ValueKey('journey-milestone-${earned[i].eventKey}'),
              onTap: () => onOpenMilestone(earned[i]),
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.spaceMd),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _milestoneName(s, earned[i].eventKey),
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _date(s, earned[i].occurredAt),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      size: AppDimensions.iconSm,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (next != null) ...[
            const Divider(height: 1, indent: 16),
            Padding(
              padding: const EdgeInsets.all(AppDimensions.spaceMd),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${s.journeyNextMilestone}: ${_milestoneName(s, next)}',
                      key: const ValueKey('journey-next-milestone'),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

String _milestoneName(AppStrings s, String key) => switch (key) {
  XpEventKeys.firstAccount => s.milestoneFirstAccount,
  XpEventKeys.firstIncome => s.milestoneFirstIncome,
  XpEventKeys.firstExpense => s.milestoneFirstExpense,
  XpEventKeys.firstTransfer => s.milestoneFirstTransfer,
  XpEventKeys.firstBorrowing => s.milestoneFirstBorrowing,
  XpEventKeys.firstRepayment => s.milestoneFirstRepayment,
  XpEventKeys.firstAsset => s.milestoneFirstAsset,
  XpEventKeys.firstAssetValuation => s.milestoneFirstValuation,
  _ => s.journeyMilestones,
};

/// The 48pt line under the change figure. No axis, no labels, no grid.
class JourneySparklinePainter extends CustomPainter {
  const JourneySparklinePainter({required this.values, required this.color});

  final List<int> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    var min = values.first;
    var max = values.first;
    for (final value in values) {
      if (value < min) min = value;
      if (value > max) max = value;
    }
    final span = (max - min).abs();
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = size.width * (i / (values.length - 1));
      final y = span == 0
          ? size.height / 2
          : size.height - ((values[i] - min) / span) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(JourneySparklinePainter old) =>
      old.values != values || old.color != color;
}
