import 'package:material_ui/material_ui.dart';

import '../../../core/design_tokens/design_tokens.dart';
import '../../../core/localization/app_finance_format.dart';
import '../../../core/localization/app_strings.dart';
import '../domain/journey_progress.dart';

/// All five stages, each with its criterion, its status and its own number.
///
/// A completed stage keeps its date and is never hidden: the record of what was
/// done is the point of the screen.
class JourneyStageSheet extends StatelessWidget {
  const JourneyStageSheet({
    super.key,
    required this.progress,
    required this.strings,
  });

  final JourneyProgress progress;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = strings;
    final names = [s.stage1, s.stage2, s.stage3, s.stage4, s.stage5];
    final criteria = [
      s.stage1Criterion,
      s.stage2Criterion,
      s.stage3Criterion,
      s.stage4Criterion,
      s.stage5Criterion,
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.journeyStageOf, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppDimensions.spaceMd),
            for (var i = 0; i < names.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: AppDimensions.spaceMs),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            names[i],
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        Text(
                          progress.stages[i].isComplete
                              ? s.journeyStageDone
                              : i == progress.currentStage
                              ? s.journeyStageCurrent
                              : s.journeyStageNext,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: progress.stages[i].isComplete
                                ? theme.colorScheme.tertiary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      criteria[i],
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s.daysOfTarget(
                        progress.stages[i].done,
                        progress.stages[i].target,
                      ),
                      style: AppTypography.number(size: 14),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The current month, one cell per day, each opening that day's movements.
class JourneyMonthSheet extends StatelessWidget {
  const JourneyMonthSheet({
    super.key,
    required this.progress,
    required this.strings,
    required this.onOpenDay,
  });

  final JourneyProgress progress;
  final AppStrings strings;
  final ValueChanged<DateTime> onOpenDay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = strings;
    final now = DateTime.now();
    final first = DateTime(now.year, now.month);
    final days = progress.record.monthDaysInMonth;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.journeyMonthView,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                Text(
                  s.journeyMonthLine(progress.record.monthDays, days),
                  key: const ValueKey('journey-month-count'),
                  style: AppTypography.number(size: 14),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spaceMd),
            Wrap(
              spacing: AppDimensions.spaceXs,
              runSpacing: AppDimensions.spaceXs,
              children: [
                for (var day = 1; day <= days; day++)
                  InkWell(
                    onTap: () => onOpenDay(first.add(Duration(days: day - 1))),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusSm,
                        ),
                        border: Border.all(color: theme.colorScheme.outline),
                      ),
                      child: Text(
                        AppFinanceFormat.date(
                          first.add(Duration(days: day - 1)),
                          locale: s.locale,
                        ).split('-').last,
                        style: theme.textTheme.labelMedium,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
