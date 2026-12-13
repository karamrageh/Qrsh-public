import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_tokens/design_tokens.dart';
import '../../../core/localization/app_finance_format.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/settings/app_settings_controller.dart';
import '../../../shared/widgets/qrsh_widgets.dart';
import '../../finance/finance_service.dart';
import '../../../app/providers.dart';
import '../../gamification/domain/gamification.dart';

/// Functional financial journey: persisted XP, levels, achievements and
/// activity. All progression is derived from real persisted events; demo mode
/// never fabricates progress.
class JourneyPage extends ConsumerStatefulWidget {
  const JourneyPage({super.key});

  @override
  ConsumerState<JourneyPage> createState() => _JourneyPageState();
}

class _JourneyPageState extends ConsumerState<JourneyPage> {
  FinanceService? get _finance => ref.watch(financeProvider);
  AppSettingsController get _settings => ref.watch(settingsProvider);

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final finance = _finance;
    final totalXp = finance?.totalXp ?? 0;
    final progress = LevelSystem.progressFor(totalXp);
    final stages = [s.stage1, s.stage2, s.stage3, s.stage4, s.stage5];
    final stageName = switch (progress.stageKey) {
      'stage1' => s.stage1,
      'stage2' => s.stage2,
      'stage3' => s.stage3,
      'stage4' => s.stage4,
      'stage5' => s.stage5,
      _ => s.stage1,
    };
    // The week the person is in, counted from what they actually recorded. No
    // target and no reward: the prototype draws challenge goals, and a goal
    // nobody set would be a number invented for them.
    final weekStart = _startOfWeek(DateTime.now());
    final weekXp = (finance?.xpEvents ?? const <XpEvent>[])
        .where((event) => !event.occurredAt.isBefore(weekStart))
        .fold<int>(0, (sum, event) => sum + event.xp);
    final weekMovements = (finance?.transactions ?? const [])
        .where((t) => !t.date.isBefore(weekStart))
        .length;
    final unlocked = {
      for (final unlock in finance?.achievementUnlocks ?? const [])
        unlock.achievementId,
    };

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
                  Text(s.journeySubtitle, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: AppDimensions.spaceLg),
                  QrshCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withValues(
                                  alpha: 0.12,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.radiusMd,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.workspace_premium_outlined,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: AppDimensions.spaceMd),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.levelLabel(progress.level),
                                    key: const ValueKey('journey-level'),
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  Text(
                                    stageName,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  s.totalXp,
                                  style: theme.textTheme.labelSmall,
                                ),
                                Text(
                                  '$totalXp XP',
                                  key: const ValueKey('journey-total-xp'),
                                  style: AppTypography.number(
                                    size: 16,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimensions.spaceMd),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: progress.progress,
                            minHeight: 8,
                            backgroundColor:
                                theme.colorScheme.surfaceContainerHighest,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spaceXs),
                        Text(
                          progress.isMaxLevel
                              ? s.maxLevel
                              : s.xpProgress(
                                  progress.xpIntoLevel,
                                  progress.xpForNextLevel!,
                                ),
                          style: theme.textTheme.labelMedium,
                        ),
                        if (!progress.isMaxLevel)
                          Text(
                            s.xpRemaining(progress.xpRemaining!),
                            style: theme.textTheme.labelSmall,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),
                  SectionHeader(title: s.thisWeek),
                  QrshCard(
                    key: const ValueKey('journey-this-week'),
                    child: Column(
                      children: [
                        _WeekRow(label: s.xpThisWeek, value: '$weekXp'),
                        const Divider(),
                        _WeekRow(
                          label: s.movementsThisWeek,
                          value: '$weekMovements',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),
                  SectionHeader(title: s.achievements),
                  QrshCard(
                    child: Column(
                      children: AchievementCatalog.all.map((achievement) {
                        final isUnlocked = unlocked.contains(achievement.id);
                        return ListTile(
                          key: ValueKey('achievement-${achievement.id}'),
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            isUnlocked
                                ? _achievementIcon(achievement.id)
                                : Icons.lock_outline,
                            color: isUnlocked
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outline,
                          ),
                          title: Text(s.achievementTitle(achievement.id)),
                          subtitle: Text(isUnlocked ? s.unlocked : s.locked),
                          trailing: Text(
                            '+${achievement.xp} XP',
                            style: AppTypography.number(
                              size: 13,
                              color: isUnlocked
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.outline,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),
                  SectionHeader(title: s.journeySubtitle),
                  QrshCard(
                    child: Column(
                      children: [
                        for (var i = 0; i < stages.length; i++)
                          _StageRow(
                            index: i + 1,
                            label: stages[i],
                            isFirst: i == 0,
                            isLast: i == stages.length - 1,
                            isReached: progress.level >= i + 1,
                            isCurrent: progress.level == i + 1,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),
                  if (finance == null || finance.xpEvents.isEmpty)
                    QrshCard(
                      child: QrshEmptyState(
                        icon: Icons.explore_outlined,
                        title: s.journeyTitle,
                        message: s.journeyEmpty,
                      ),
                    )
                  else ...[
                    SectionHeader(title: s.xpHistory),
                    QrshCard(
                      child: Column(
                        children: [
                          for (final event in finance.xpEvents)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.bolt_outlined),
                              title: Text(s.xpSourceLabel(event.eventKey)),
                              subtitle: Text(
                                '${s.date}: '
                                '${AppFinanceFormat.date(event.occurredAt, locale: s.locale)}',
                              ),
                              trailing: Text(
                                '+${event.xp} XP',
                                style: AppTypography.number(
                                  size: 13,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  if (_settings.demoData) ...[
                    const SizedBox(height: AppDimensions.spaceMd),
                    Text(s.demoHint, style: theme.textTheme.labelMedium),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static IconData _achievementIcon(String id) => switch (id) {
    'account_opened' => Icons.account_balance_wallet_outlined,
    'income_started' => Icons.trending_up,
    'expense_tracked' => Icons.trending_down,
    'transfer_made' => Icons.swap_horiz,
    'borrowing_tracked' => Icons.handshake_outlined,
    'repayment_made' => Icons.payments_outlined,
    'asset_added' => Icons.diamond_outlined,
    'asset_valued' => Icons.verified_outlined,
    _ => Icons.emoji_events_outlined,
  };
}

class _StageRow extends StatelessWidget {
  const _StageRow({
    required this.index,
    required this.label,
    required this.isFirst,
    required this.isLast,
    required this.isReached,
    required this.isCurrent,
  });

  final int index;
  final String label;
  final bool isFirst;
  final bool isLast;
  final bool isReached;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = isReached || isFirst;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 44,
            child: Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: active
                        ? theme.colorScheme.primary
                        : theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  alignment: Alignment.center,
                  child: isReached
                      ? const Icon(Icons.check, size: 18, color: Colors.white)
                      : Text(
                          '$index',
                          style: AppTypography.number(
                            size: 14,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: 1, color: theme.dividerColor),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppDimensions.spaceMd),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppDimensions.spaceLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: isCurrent
                        ? theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.primary,
                          )
                        : theme.textTheme.titleMedium,
                  ),
                  if (isCurrent)
                    Text(
                      AppLocalizations.of(context).currentStage,
                      style: theme.textTheme.labelMedium,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Monday, 00:00 local, for the week the person is in.
DateTime _startOfWeek(DateTime now) {
  final day = DateTime(now.year, now.month, now.day);
  return day.subtract(Duration(days: day.weekday - 1));
}

class _WeekRow extends StatelessWidget {
  const _WeekRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
        Text(
          value,
          style: AppTypography.number(
            size: 18,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
