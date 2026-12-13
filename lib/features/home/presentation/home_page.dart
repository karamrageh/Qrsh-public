import 'package:material_ui/material_ui.dart';

import '../../../core/design_tokens/design_tokens.dart';
import '../../../core/localization/app_finance_format.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/settings/app_settings_controller.dart';
import '../../../shared/widgets/qrsh_widgets.dart';
import '../../demo/presentation/demo_finance_data.dart';
import '../../finance/domain/entities/money.dart';
import '../../finance/domain/entities/transaction.dart';
import '../../finance/domain/ledger/finance_ledger.dart';
import '../../finance/finance_service.dart';
import '../../finance/presentation/net_worth_display.dart';

/// Home dashboard shell. Values come from the live [FinanceService] when
/// available; otherwise the clearly-labelled demonstration data is shown.
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.settings,
    this.finance,
    required this.onOpenProfile,
    required this.onOpenSettings,
  });

  final AppSettingsController settings;
  final FinanceService? finance;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenSettings;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _valuesVisible = true;
  FinanceService? get _finance => widget.finance;
  FinanceSummary? get _summary => _finance?.summary;

  @override
  void dispose() {
    _finance?.removeListener(_onFinanceChange);
    super.dispose();
  }

  void _onFinanceChange() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _finance?.addListener(_onFinanceChange);
  }

  /// Resolves the value to display: real summary when available, demo values
  /// when demo mode is on, or a zero placeholder otherwise.
  ({String text, bool isDemo, bool hasBasis}) _displayValue(String demoKey) {
    final s = AppLocalizations.of(context);
    if (demoKey == 'netWorth') {
      return resolveNetWorthDisplay(
        demoData: widget.settings.demoData,
        finance: _finance,
        strings: s,
      );
    }
    if (widget.settings.demoData) {
      final demo = _finance?.demoValues(s.locale, s.currency) ?? {};
      return (text: demo[demoKey] ?? '0', isDemo: true, hasBasis: true);
    }
    if (_summary != null) {
      final map = {
        'netWorth': _summary!.netWorth,
        'income': _summary!.monthlyIncome,
        'expenses': _summary!.monthlyExpenses,
        'assets': _summary!.totalAssets,
        'liabilities': _summary!.totalLiabilities,
        'commitments': _summary!.totalCommitments,
        'liquid': _summary!.availableLiquidFunds,
        'netCashFlow': _summary!.netCashFlow,
      };
      final money = map[demoKey];
      if (money != null) {
        return (
          text: AppFinanceFormat.money(
            money,
            locale: s.locale,
            symbol: s.currency,
          ),
          isDemo: false,
          hasBasis: true,
        );
      }
    }
    return (text: '0', isDemo: false, hasBasis: false);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final showDemo = widget.settings.demoData;
    final loading = _finance?.isLoading ?? false;
    final hasData =
        (_finance?.accounts.isNotEmpty ?? false) ||
        (_finance?.transactions.isNotEmpty ?? false) ||
        showDemo;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.greeting),
        actions: [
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
                      _NetWorthHeader(
                        strings: s,
                        showDemo: showDemo,
                        visible: _valuesVisible,
                        onToggle: () =>
                            setState(() => _valuesVisible = !_valuesVisible),
                        value:
                            _displayValue('netWorth').hasBasis ||
                                _displayValue('netWorth').isDemo
                            ? _displayValue('netWorth').text
                            : s.nothingRecordedYet,
                        isDemo: _displayValue('netWorth').isDemo,
                        onDemoTap: widget.onOpenSettings,
                        loading: loading,
                      ),
                      const SizedBox(height: AppDimensions.spaceLg),
                      if (_displayValue('netWorth').hasBasis ||
                          _displayValue('netWorth').isDemo)
                        Row(
                          children: [
                            Expanded(
                              child: FinancialIndicator(
                                label: s.assets,
                                value: _displayValue('assets').text,
                                hidden: !_valuesVisible,
                                tone: FinancialTone.positive,
                                compact: true,
                              ),
                            ),
                            const SizedBox(width: AppDimensions.spaceMd),
                            Expanded(
                              child: FinancialIndicator(
                                label: s.liabilities,
                                value: _displayValue('liabilities').text,
                                hidden: !_valuesVisible,
                                tone: FinancialTone.negative,
                                compact: true,
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: AppDimensions.spaceLg),
                      const SizedBox(height: AppDimensions.spaceLg),
                      SectionHeader(title: s.upcomingObligations),
                      if (hasData)
                        _ObligationsPreview(
                          strings: s,
                          visible: _valuesVisible,
                          summary: _summary,
                          showDemo: showDemo,
                          total: _displayValue('commitments').text,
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
                      SectionHeader(title: s.journeyProgress),
                      QrshCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.stage1, style: theme.textTheme.titleMedium),
                            const SizedBox(height: AppDimensions.spaceSm),
                            LinearProgressIndicator(
                              value: 0.2,
                              minHeight: 6,
                              borderRadius: BorderRadius.circular(99),
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(height: AppDimensions.spaceSm),
                            Text(
                              showDemo ? s.demoHint : s.journeyProgressHint,
                              style: theme.textTheme.labelMedium,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppDimensions.spaceLg),
                      SectionHeader(title: s.recentActivity),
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
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return QrshCard(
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
          Text(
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
