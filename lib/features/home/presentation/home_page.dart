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
  ({String text, bool isDemo}) _displayValue(String demoKey) {
    final s = AppLocalizations.of(context);
    if (widget.settings.demoData) {
      final demo = _finance?.demoValues(s.locale, s.currency) ?? {};
      return (text: demo[demoKey] ?? '0', isDemo: true);
    }
    if (_summary != null) {
      final map = {
        'netWorth': _summary!.netWorth,
        'income': _summary!.monthlyIncome,
        'expenses': _summary!.monthlyExpenses,
        'assets': _summary!.totalAssets,
        'liabilities': _summary!.totalLiabilities,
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
        );
      }
    }
    return (text: '0', isDemo: false);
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
            final wide = constraints.maxWidth >= 720;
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
                        value: _displayValue('netWorth').text,
                        isDemo: _displayValue('netWorth').isDemo,
                        loading: loading,
                      ),
                      const SizedBox(height: AppDimensions.spaceLg),
                      Wrap(
                        spacing: AppDimensions.spaceMd,
                        runSpacing: AppDimensions.spaceMd,
                        children: [
                          SizedBox(
                            width: wide ? 210 : 160,
                            child: FinancialIndicator(
                              label: s.income,
                              value: _displayValue('income').text,
                              hidden: !_valuesVisible,
                              tone: FinancialTone.positive,
                              compact: true,
                            ),
                          ),
                          SizedBox(
                            width: wide ? 210 : 160,
                            child: FinancialIndicator(
                              label: s.expenses,
                              value: _displayValue('expenses').text,
                              hidden: !_valuesVisible,
                              tone: FinancialTone.negative,
                              compact: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.spaceLg),
                      SectionHeader(title: s.wealthOverview),
                      if (hasData)
                        _WealthPreview(
                          strings: s,
                          visible: _valuesVisible,
                          wide: wide,
                          summary: _summary,
                          showDemo: showDemo,
                        )
                      else
                        QrshCard(
                          child: QrshEmptyState(
                            icon: Icons.account_balance_wallet_outlined,
                            title: s.emptyTitle,
                            message: s.emptyBody,
                          ),
                        ),
                      const SizedBox(height: AppDimensions.spaceLg),
                      SectionHeader(title: s.upcomingObligations),
                      if (hasData)
                        _ObligationsPreview(
                          strings: s,
                          visible: _valuesVisible,
                          summary: _summary,
                          showDemo: showDemo,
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
    this.loading = false,
  });

  final AppStrings strings;
  final bool showDemo;
  final bool visible;
  final VoidCallback onToggle;
  final String value;
  final bool isDemo;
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
            style: AppTypography.number(
              size: 34,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceSm),
          Text(
            isDemo ? strings.demoHint : strings.netWorthHint,
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ],
      ),
    );
  }
}

class _WealthPreview extends StatelessWidget {
  const _WealthPreview({
    required this.strings,
    required this.visible,
    required this.wide,
    required this.summary,
    required this.showDemo,
  });

  final AppStrings strings;
  final bool visible;
  final bool wide;
  final FinanceSummary? summary;
  final bool showDemo;

  @override
  Widget build(BuildContext context) {
    if (showDemo) {
      return Wrap(
        spacing: AppDimensions.spaceMd,
        runSpacing: AppDimensions.spaceMd,
        children: DemoFinanceData.wealth(strings)
            .map(
              (item) => SizedBox(
                width: wide ? 200 : double.infinity,
                child: FinancialIndicator(
                  label: item.label,
                  value: AppFinanceFormat.currency(
                    item.value,
                    locale: strings.locale,
                    symbol: strings.currency,
                  ),
                  hidden: !visible,
                  compact: true,
                ),
              ),
            )
            .toList(),
      );
    }
    if (summary == null) {
      return const SizedBox.shrink();
    }
    final s = summary!;
    return Wrap(
      spacing: AppDimensions.spaceMd,
      runSpacing: AppDimensions.spaceMd,
      children: [
        SizedBox(
          width: wide ? 200 : double.infinity,
          child: FinancialIndicator(
            label: strings.cash,
            value: AppFinanceFormat.money(
              s.availableLiquidFunds,
              locale: strings.locale,
              symbol: strings.currency,
            ),
            hidden: !visible,
            compact: true,
          ),
        ),
        SizedBox(
          width: wide ? 200 : double.infinity,
          child: FinancialIndicator(
            label: strings.assets,
            value: AppFinanceFormat.money(
              s.totalAssets,
              locale: strings.locale,
              symbol: strings.currency,
            ),
            hidden: !visible,
            compact: true,
          ),
        ),
        SizedBox(
          width: wide ? 200 : double.infinity,
          child: FinancialIndicator(
            label: strings.liabilities,
            value: AppFinanceFormat.money(
              s.totalLiabilities,
              locale: strings.locale,
              symbol: strings.currency,
            ),
            hidden: !visible,
            tone: FinancialTone.negative,
            compact: true,
          ),
        ),
      ],
    );
  }
}

class _ObligationsPreview extends StatelessWidget {
  const _ObligationsPreview({
    required this.strings,
    required this.visible,
    required this.summary,
    required this.showDemo,
  });

  final AppStrings strings;
  final bool visible;
  final FinanceSummary? summary;
  final bool showDemo;

  @override
  Widget build(BuildContext context) {
    if (showDemo) {
      return QrshCard(
        child: Column(
          children: DemoFinanceData.obligations(strings)
              .map(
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
              )
              .toList(),
        ),
      );
    }
    final liabilities =
        summary?.totalLiabilities ?? const Money(0, Currency.egp);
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
                    strings.liabilities,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                Text(
                  visible
                      ? AppFinanceFormat.money(
                          liabilities,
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
