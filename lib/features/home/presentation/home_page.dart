import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_tokens/design_tokens.dart';
import '../../../core/motion/animated_figure.dart';
import '../../../core/localization/app_finance_format.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/settings/app_settings_controller.dart';
import '../../../shared/widgets/qrsh_widgets.dart';
import '../../demo/presentation/demo_finance_data.dart';
import '../../gamification/domain/gamification.dart';
import '../../finance/domain/entities/money.dart';
import '../../finance/domain/entities/transaction.dart';
import '../../finance/domain/ledger/finance_ledger.dart';
import '../../finance/finance_service.dart';
import '../../../app/providers.dart';
import '../../../core/routing/qrsh_page_route.dart';
import '../../transactions/presentation/transactions_page.dart';
import '../../finance/presentation/finance_figures.dart';

/// Home dashboard shell. Values come from the live [FinanceService] when
/// available; otherwise the clearly-labelled demonstration data is shown.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({
    super.key,
    required this.onOpenProfile,
    required this.onOpenSettings,
    this.onOpenWealth,
  });

  final VoidCallback onOpenProfile;
  final VoidCallback onOpenSettings;

  /// Where the hero figure leads: the screen that explains it. The number is
  /// the route to its own detail, as the specification puts it.
  final VoidCallback? onOpenWealth;

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  bool _valuesVisible = true;
  FinanceService? get _finance => ref.watch(financeProvider);
  AppSettingsController get _settings => ref.watch(settingsProvider);
  FinanceSummary? get _summary => _finance?.summary;

  /// The figures this screen shows, from the one place that decides between
  /// live and demonstration values.
  FinanceFigures _figures(AppStrings s) => resolveFinanceFigures(
    demoData: _settings.demoData,
    finance: _finance,
    strings: s,
  );

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final showDemo = _settings.demoData;
    final loading = _finance?.isLoading ?? false;
    final progress = _finance?.levelProgress ?? LevelSystem.progressFor(0);
    final totalXp = _finance?.totalXp ?? 0;
    final hasData =
        (_finance?.accounts.isNotEmpty ?? false) ||
        (_finance?.transactions.isNotEmpty ?? false) ||
        showDemo;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.spaceLg),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppDimensions.maxContentWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Image.asset(
                            'assets/images/qrsh_mark.png',
                            key: const ValueKey('app-header-mark'),
                            width: 40,
                            height: 40,
                            filterQuality: FilterQuality.high,
                            semanticLabel: 'QRSH',
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: s.profile,
                            icon: const Icon(Icons.person_outline),
                            onPressed: widget.onOpenProfile,
                          ),
                          IconButton(
                            tooltip: s.settings,
                            icon: const Icon(Icons.settings_outlined),
                            onPressed: widget.onOpenSettings,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.spaceMd),
                      Text(
                        s.greeting,
                        key: const ValueKey('home-greeting'),
                        style: theme.textTheme.displayMedium,
                      ),
                      const SizedBox(height: AppDimensions.spaceXs),
                      Text(
                        '${s.levelLabel(progress.level)} \u00B7 $totalXp XP',
                        key: const ValueKey('home-status'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.spaceLg),
                      _NetWorthHeader(
                        strings: s,
                        showDemo: showDemo,
                        visible: _valuesVisible,
                        onToggle: () =>
                            setState(() => _valuesVisible = !_valuesVisible),
                        value: _figures(s).hasBasis || _figures(s).isDemo
                            ? _figures(s).value(FigureKeys.netWorth)
                            : s.nothingRecordedYet,
                        isDemo: _figures(s).isDemo,
                        onDemoTap: widget.onOpenSettings,
                        onTap: widget.onOpenWealth,
                        loading: loading,
                      ),
                      const SizedBox(height: AppDimensions.spaceLg),
                      if (_figures(s).hasBasis || _figures(s).isDemo)
                        Row(
                          children: [
                            Expanded(
                              child: FinancialIndicator(
                                label: s.assets,
                                value: _figures(s).value(FigureKeys.assets),
                                hidden: !_valuesVisible,
                                tone: FinancialTone.positive,
                                compact: true,
                              ),
                            ),
                            const SizedBox(width: AppDimensions.spaceMd),
                            Expanded(
                              child: FinancialIndicator(
                                label: s.liabilities,
                                value: _figures(s)
                                    .value(FigureKeys.liabilities),
                                hidden: !_valuesVisible,
                                tone: FinancialTone.negative,
                                compact: true,
                              ),
                            ),
                          ],
                        ),
                      if (_figures(s).hasBasis || _figures(s).isDemo) ...[
                        const SizedBox(height: AppDimensions.spaceSm),
                        Text(
                          '${s.availableAfterCommitments}: '
                          '${_figures(s).value(FigureKeys.availableAfterCommitments)}',
                          key: const ValueKey('home-available-after'),
                          style: theme.textTheme.labelMedium,
                        ),
                      ],
                      const SizedBox(height: AppDimensions.spaceLg),
                      _JourneyRingCard(
                        strings: s,
                        progress: progress,
                        totalXp: totalXp,
                        onTap: null,
                      ),
                      const SizedBox(height: AppDimensions.spaceLg),
                      SectionHeader(title: s.upcomingObligations),
                      if (hasData)
                        _ObligationsPreview(
                          strings: s,
                          visible: _valuesVisible,
                          summary: _summary,
                          showDemo: showDemo,
                          total: _figures(s).value(FigureKeys.commitments),
                        )
                      else
                        QrshCard(
                          child: QrshEmptyState(
                            icon: Icons.event_outlined,
                            title: s.noObligations,
                            message: s.emptyBody,
                          ),
                        ),
                      const SizedBox(height: AppDimensions.spaceLg),
                      const SizedBox(height: AppDimensions.spaceLg),
                      SectionHeader(
                        title: s.recentActivity,
                        actionLabel: s.viewAll,
                        onAction: () => QrshPageRoute.push<void>(
                          context,
                          const TransactionsPage(),
                        ),
                      ),
                      if (hasData)
                        _ActivityPreview(
                          strings: s,
                          visible: _valuesVisible,
                          transactions: _finance?.transactions ?? const [],
                          showDemo: showDemo,
                        )
                      else
                        QrshCard(
                          child: QrshEmptyState(
                            icon: Icons.history_toggle_off,
                            title: s.noActivity,
                            message: s.emptyBody,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NetWorthHeader extends StatelessWidget {
  const _NetWorthHeader({
    required this.strings,
    required this.showDemo,
    required this.visible,
    required this.onToggle,
    required this.value,
    required this.isDemo,
    this.onDemoTap,
    this.onTap,
    this.loading = false,
  });

  final AppStrings strings;
  final bool showDemo;
  final bool visible;
  final VoidCallback onToggle;
  final String value;
  final bool isDemo;

  /// Where the demonstration banner sends the user: the switch that turns it
  /// off. A banner that only says "sample values" leaves the user looking for
  /// the control that changes it.
  final VoidCallback? onDemoTap;

  /// The whole card is the route to the figure's own screen.
  final VoidCallback? onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final card = QrshCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.netWorth,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: visible
                    ? strings.balanceVisible
                    : strings.balanceHidden,
                icon: Icon(
                  visible
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: AppDimensions.iconSm,
                ),
                onPressed: onToggle,
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceSm),
          // The figure is one line, always. A long amount shrinks to fit
          // rather than wrapping: "EGP128,430.0" over "0" reads as two
          // different numbers.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            // The one figure he watches: it says when it changed.
            child: AnimatedFigure(
              loading
                  ? strings.hidden
                  : visible
                  ? value
                  : '••••••',
              key: netWorthValueKey,
              style: AppTypography.number(
                size: 40,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.spaceSm),
          if (isDemo && onDemoTap != null)
            InkWell(
              key: const ValueKey('demo-banner-link'),
              onTap: onDemoTap,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.demoHint,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: AppDimensions.iconSm,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            )
          else
            Text(
              isDemo ? strings.demoHint : strings.netWorthHint,
              style: Theme.of(context).textTheme.labelMedium,
            ),
        ],
      ),
    );
    if (onTap == null) return card;
    return InkWell(
      key: const ValueKey('home-hero-route'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
      child: card,
    );
  }
}

class _ObligationsPreview extends StatelessWidget {
  const _ObligationsPreview({
    required this.strings,
    required this.visible,
    required this.summary,
    required this.showDemo,
    required this.total,
  });

  final AppStrings strings;
  final bool visible;
  final FinanceSummary? summary;
  final bool showDemo;

  /// Formatted total, demo-aware. Commitments are never subtracted from net
  /// worth, so this line is the whole of what the card adds up to.
  final String total;

  @override
  Widget build(BuildContext context) {
    if (showDemo) {
      return QrshCard(
        child: Column(
          children: [
            ...DemoFinanceData.obligations(strings).map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppDimensions.spaceSm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${item.title} · ${item.due}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      visible
                          ? AppFinanceFormat.currency(
                              item.amount,
                              locale: strings.locale,
                              symbol: strings.currency,
                            )
                          : '••••',
                      style: AppTypography.number(
                        size: 14,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _totalRow(context),
          ],
        ),
      );
    }
    // Commitments, not liabilities. Rent next month is money promised, not
    // money owed, and this card is the only place Home states that figure.
    final commitments =
        summary?.totalCommitments ?? const Money(0, Currency.egp);
    return QrshCard(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppDimensions.spaceSm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    strings.commitments,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                Text(
                  visible
                      ? AppFinanceFormat.money(
                          commitments,
                          locale: strings.locale,
                          symbol: strings.currency,
                        )
                      : '••••',
                  style: AppTypography.number(
                    size: 14,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _totalRow(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Divider(color: theme.colorScheme.outlineVariant, height: 1),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppDimensions.spaceSm),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  strings.commitments,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                visible ? total : '••••',
                style: AppTypography.number(
                  size: 14,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActivityPreview extends StatelessWidget {
  const _ActivityPreview({
    required this.strings,
    required this.visible,
    required this.transactions,
    required this.showDemo,
  });

  final AppStrings strings;
  final bool visible;
  final List<Transaction> transactions;
  final bool showDemo;

  @override
  Widget build(BuildContext context) {
    if (showDemo) {
      return QrshCard(
        child: Column(
          children: DemoFinanceData.activity(strings)
              .map(
                (item) => Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDimensions.spaceSm,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            Text(
                              item.meta,
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        visible
                            ? AppFinanceFormat.currency(
                                item.amount,
                                locale: strings.locale,
                                symbol: strings.currency,
                              )
                            : '••••',
                        style: AppTypography.number(
                          size: 14,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      );
    }
    final recent = transactions.take(5).toList();
    if (recent.isEmpty) {
      return QrshCard(
        child: QrshEmptyState(
          icon: Icons.history_toggle_off,
          title: strings.noActivity,
          message: strings.emptyBody,
        ),
      );
    }
    return QrshCard(
      child: Column(
        children: recent
            .map(
              (t) => Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppDimensions.spaceSm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.type.name,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          Text(
                            AppFinanceFormat.date(
                              t.date,
                              locale: strings.locale,
                            ),
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      visible
                          ? AppFinanceFormat.money(
                              t.money(t.currency),
                              locale: strings.locale,
                              symbol: strings.currency,
                            )
                          : '••••',
                      style: AppTypography.number(
                        size: 14,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

/// The prototype's awareness card, with real figures.
///
/// The ring is the level the person is actually on and how far into it they
/// are, from the same [LevelSystem] the journey screen reads. Nothing here is a
/// fixed value: an empty account shows level one at zero XP rather than a
/// decorative percentage.
class _JourneyRingCard extends StatelessWidget {
  const _JourneyRingCard({
    required this.strings,
    required this.progress,
    required this.totalXp,
    this.onTap,
  });

  final AppStrings strings;
  final LevelProgress progress;
  final int totalXp;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final span = progress.xpForNextLevel;
    final fraction = span == null || span == 0
        ? 1.0
        : (progress.xpIntoLevel / span).clamp(0.0, 1.0);
    final remaining = progress.xpRemaining;

    return QrshCard(
      key: const ValueKey('home-journey-card'),
      onTap: onTap,
      child: Row(
        children: [
          SizedBox(
            width: 64,
            height: 64,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 64,
                  height: 64,
                  child: CircularProgressIndicator(
                    value: fraction,
                    strokeWidth: 6,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    color: theme.colorScheme.secondary,
                  ),
                ),
                Text(
                  '${(fraction * 100).round()}%',
                  style: theme.textTheme.labelLarge,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppDimensions.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.journeyProgress,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppDimensions.spaceXs),
                Text(
                  span == null
                      ? '$totalXp XP'
                      : strings.xpProgress(progress.xpIntoLevel, span),
                  key: const ValueKey('home-xp-progress'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceXs),
                Text(
                  remaining == null
                      ? strings.journeyProgressHint
                      : strings.xpRemaining(remaining),
                  key: const ValueKey('home-xp-remaining'),
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
