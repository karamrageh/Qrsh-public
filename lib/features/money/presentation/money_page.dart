import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_tokens/design_tokens.dart';
import '../../../core/motion/animated_figure.dart';
import '../../../core/localization/app_finance_format.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/settings/app_settings_controller.dart';
import '../../../shared/widgets/qrsh_widgets.dart';
import '../../credit/presentation/credit_page.dart';
import '../../demo/presentation/demo_finance_data.dart';
import '../../finance/domain/entities/account.dart';
import '../../finance/domain/entities/commitment.dart';
import '../../finance/domain/entities/money.dart';
import '../../finance/domain/entities/transaction.dart';
import '../../finance/domain/ledger/finance_ledger.dart';
import '../../finance/finance_service.dart';
import '../../finance/presentation/finance_figures.dart';
import '../../installments/presentation/gameya_page.dart';
import '../../installments/presentation/installment_page.dart';
import '../../shell/presentation/quick_add_sheet.dart';
import '../../../core/routing/qrsh_page_route.dart';
import '../../../app/providers.dart';

class MoneyPage extends ConsumerStatefulWidget {
  const MoneyPage({super.key, this.onOpenTransactions, this.onOpenWealth});

  final VoidCallback? onOpenTransactions;
  final VoidCallback? onOpenWealth;

  @override
  ConsumerState<MoneyPage> createState() => _MoneyPageState();
}

/// The span the money figures are counted over. The balance is always now; the
/// flows below it are for whichever span is selected.
enum MoneyPeriod { thisMonth, lastMonth, threeMonths, thisYear }

class _MoneyPageState extends ConsumerState<MoneyPage> {
  MoneyPeriod _period = MoneyPeriod.thisMonth;

  /// The span a period covers: [from] inclusive, [to] exclusive.
  (DateTime, DateTime) _spanOf(MoneyPeriod period, DateTime now) {
    final monthStart = DateTime(now.year, now.month);
    return switch (period) {
      MoneyPeriod.thisMonth => (monthStart, DateTime(now.year, now.month + 1)),
      MoneyPeriod.lastMonth => (DateTime(now.year, now.month - 1), monthStart),
      MoneyPeriod.threeMonths => (
        DateTime(now.year, now.month - 2),
        DateTime(now.year, now.month + 1),
      ),
      MoneyPeriod.thisYear => (DateTime(now.year), DateTime(now.year + 1)),
    };
  }

  String _periodLabel(AppStrings s, MoneyPeriod period) => switch (period) {
    MoneyPeriod.thisMonth => s.periodThisMonth,
    MoneyPeriod.lastMonth => s.periodLastMonth,
    MoneyPeriod.threeMonths => s.periodThreeMonths,
    MoneyPeriod.thisYear => s.periodThisYear,
  };

  /// The commitment dialog's fields. Owned here rather than created inside the
  /// dialog because the dialog's exit animation still reads them after
  /// `showDialog` returns, and disposing them there pulled the text out from
  /// under the closing route.
  final TextEditingController _commitmentLabel = TextEditingController();
  final TextEditingController _commitmentAmount = TextEditingController();

  @override
  void dispose() {
    _commitmentLabel.dispose();
    _commitmentAmount.dispose();
    super.dispose();
  }

  FinanceService? get _finance => ref.watch(financeProvider);
  AppSettingsController get _settings => ref.watch(settingsProvider);

  /// The figures this screen shows, from the one place that decides between
  /// live and demonstration values. An empty database has no figures at all:
  /// a zero the user never entered is a number that lies about their money.
  /// The next instalment the user has recorded, as one line for the tools
  /// row: what it costs and when it falls due. Nothing is invented when the
  /// user has recorded none.
  String? _nextInstalment(AppStrings s) {
    final instalments =
        (_finance?.commitments ?? const <Commitment>[])
            .where((c) => c.kind == CommitmentKind.instalment)
            .toList()
          ..sort((a, b) {
            final ad = a.dueDate;
            final bd = b.dueDate;
            if (ad == null && bd == null) return 0;
            if (ad == null) return 1;
            if (bd == null) return -1;
            return ad.compareTo(bd);
          });
    if (instalments.isEmpty) return null;
    final next = instalments.first;
    final amount = AppFinanceFormat.money(
      next.amount,
      locale: s.locale,
      symbol: s.currency,
    );
    final due = next.dueDate;
    return s.nextInstallment(
      amount,
      due == null ? '—' : AppFinanceFormat.date(due, locale: s.locale),
    );
  }

  /// What is used of the borrowing ceiling, stated as capacity rather than as
  /// a balance. Null when no account carries a limit, so the row can explain
  /// what the screen is for instead of showing a zero that means nothing.
  String? _creditUsedOfLimit(AppStrings s) {
    final summary = _finance?.summary;
    if (summary == null || !summary.hasCreditLimit) return null;
    return s.creditUsedOf(
      AppFinanceFormat.money(
        summary.creditUsed,
        locale: s.locale,
        symbol: s.currency,
      ),
      AppFinanceFormat.money(
        summary.creditLimit,
        locale: s.locale,
        symbol: s.currency,
      ),
    );
  }

  FinanceFigures _figures(AppStrings s) => resolveFinanceFigures(
    demoData: _settings.demoData,
    finance: _finance,
    strings: s,
  );

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final showDemo = _settings.demoData;
    final loading = _finance?.isLoading ?? false;
    final activeAccounts = _finance?.activeAccounts ?? const [];
    final archivedAccounts =
        _finance?.accounts
            .where((account) => account.archived)
            .toList(growable: false) ??
        const [];
    final transactions = _finance?.transactions ?? const [];
    final walletBalances = _finance?.accountBalances ?? const {};
    final commitments = _finance?.commitments ?? const <Commitment>[];
    final (spanFrom, spanTo) = _spanOf(_period, DateTime.now());
    final flow = FinanceLedger.flowBetween(transactions, spanFrom, spanTo);
    final netFlow = flow.income - flow.expenses;
    final periodTransactions = transactions
        .where((t) => !t.date.isBefore(spanFrom) && t.date.isBefore(spanTo))
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(title: Text(s.moneyTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                // The sheet scrolls under a pinned action row; the viewport
                // owns what is visible, so nothing below it may paint.
                clipBehavior: Clip.hardEdge,
                padding: const EdgeInsets.all(AppDimensions.spaceLg),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppDimensions.maxContentWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _NetWorthStrip(
                          label: s.netWorth,
                          actionLabel: s.viewWealth,
                          value: loading
                              ? s.hidden
                              : _figures(s).hasBasis || _figures(s).isDemo
                              ? _figures(s).value(FigureKeys.netWorth)
                              : '',
                          onTap: widget.onOpenWealth,
                        ),
                        if (!loading &&
                            (_figures(s).hasBasis || _figures(s).isDemo)) ...[
                          const SizedBox(height: AppDimensions.spaceSm),
                          Row(
                            children: [
                              Expanded(
                                child: FinancialIndicator(
                                  label: s.assets,
                                  value: _figures(s).value(FigureKeys.assets),
                                  hidden: false,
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
                                  hidden: false,
                                  tone: FinancialTone.negative,
                                  compact: true,
                                ),
                              ),
                            ],
                          ),
                        ],
                        // What can be spent now, stated quietly: net worth
                        // answers what the user owns, this answers what is
                        // free to use. It is one line, not a second card,
                        // because two full-width figures above the period
                        // selector pushed the rest of the sheet out of view.
                        if (!loading &&
                            (_figures(s).hasBasis || _figures(s).isDemo)) ...[
                          const SizedBox(height: AppDimensions.spaceMd),
                          Row(
                            children: [
                              Expanded(
                                child: AnimatedFigure(
                                  s.availableBalance,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium,
                                ),
                              ),
                              Text(
                                _figures(s).value(FigureKeys.availableBalance),
                                style: AppTypography.number(
                                  size: 17,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: AppDimensions.spaceMd),
                        Wrap(
                          spacing: AppDimensions.spaceSm,
                          runSpacing: AppDimensions.spaceSm,
                          children: [
                            for (final period in MoneyPeriod.values)
                              QrshChip(
                                key: ValueKey('money-period-${period.name}'),
                                label: _periodLabel(s, period),
                                selected: _period == period,
                                onTap: () => setState(() => _period = period),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppDimensions.spaceMd),
                        // The period's own figures, or one line saying there
                        // are none. An empty card in this slot was the region
                        // he screenshotted: it said nothing and pushed the
                        // rest of the sheet off the screen.
                        if (periodTransactions.isEmpty)
                          Text(
                            s.periodNoMovements,
                            key: const ValueKey('money-period-empty'),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          )
                        else
                          QrshCard(
                            key: const ValueKey('money-period-flow'),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _FlowRow(
                                  label: s.income,
                                  value: AppFinanceFormat.money(
                                    flow.income,
                                    locale: s.locale,
                                    symbol: s.currency,
                                  ),
                                  tone: FinancialTone.positive,
                                ),
                                const Divider(),
                                _FlowRow(
                                  label: s.expenses,
                                  value: AppFinanceFormat.money(
                                    flow.expenses,
                                    locale: s.locale,
                                    symbol: s.currency,
                                  ),
                                  tone: FinancialTone.negative,
                                ),
                                const Divider(),
                                _FlowRow(
                                  label: s.netFlow,
                                  value: AppFinanceFormat.money(
                                    netFlow,
                                    locale: s.locale,
                                    symbol: s.currency,
                                  ),
                                  tone: FinancialTone.neutral,
                                ),
                                const SizedBox(height: AppDimensions.spaceXs),
                                Text(
                                  s.periodCaption,
                                  style: Theme.of(context).textTheme.labelMedium
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: AppDimensions.spaceLg),
                        SectionHeader(title: s.toolsSection),
                        _ToolsCard(
                          strings: s,
                          nextInstalment: _nextInstalment(s),
                          creditUsedOfLimit: _creditUsedOfLimit(s),
                          onOpenInstalments: () => QrshPageRoute.push<void>(
                            context,
                            const InstallmentPage(),
                          ),
                          onOpenGameya: () => QrshPageRoute.push<void>(
                            context,
                            const GameyaPage(),
                          ),
                          onOpenCredit: () => QrshPageRoute.push<void>(
                            context,
                            const CreditPage(),
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spaceLg),
                        SectionHeader(title: s.accounts),
                        if (showDemo)
                          QrshCard(
                            child: Column(
                              // A row rather than a ListTile with a trailing
                              // figure: at 200% text the name and the amount
                              // together were wider than the card, and a
                              // ListTile cannot shrink its trailing widget.
                              children: DemoFinanceData.accounts(s)
                                  .map(
                                    (a) => Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: AppDimensions.spaceSm,
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.account_balance_outlined,
                                          ),
                                          const SizedBox(
                                            width: AppDimensions.spaceMs,
                                          ),
                                          Expanded(
                                            child: Text(
                                              a.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(
                                            width: AppDimensions.spaceSm,
                                          ),
                                          Flexible(
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              alignment: AlignmentDirectional
                                                  .centerEnd,
                                              child: Text(
                                                AppFinanceFormat.currency(
                                                  a.balance,
                                                  locale: s.locale,
                                                  symbol: s.currency,
                                                ),
                                                maxLines: 1,
                                                style: AppTypography.number(
                                                  size: 14,
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurface,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          )
                        else if (activeAccounts.isEmpty)
                          QrshCard(
                            child: QrshEmptyState(
                              icon: Icons.account_balance_outlined,
                              title: s.noAccounts,
                              message: s.emptyBody,
                            ),
                          )
                        else
                          QrshCard(
                            child: Column(
                              children: activeAccounts
                                  .map(
                                    (a) => _accountTile(
                                      account: a,
                                      balance:
                                          walletBalances[a.id] ??
                                          const Money(0, Currency.egp),
                                      s: s,
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                        const SizedBox(height: AppDimensions.spaceLg),
                        SectionHeader(
                          title: s.commitments,
                          actionLabel: _finance == null ? null : s.add,
                          onAction: _finance == null
                              ? null
                              : () => _showCommitmentDialog(s),
                        ),
                        if (_finance != null && commitments.isEmpty)
                          QrshCard(
                            child: QrshEmptyState(
                              icon: Icons.event_repeat_outlined,
                              title: s.commitments,
                              message: s.commitmentsHint,
                            ),
                          )
                        else if (_finance != null)
                          QrshCard(
                            child: Column(
                              children: [
                                for (final commitment in commitments)
                                  ListTile(
                                    key: ValueKey(
                                      'commitment-${commitment.id}',
                                    ),
                                    contentPadding: EdgeInsets.zero,
                                    leading: const Icon(
                                      Icons.event_repeat_outlined,
                                    ),
                                    title: Text(commitment.label),
                                    subtitle: Text(
                                      commitment.dueDate == null
                                          ? s.commitmentNoDate
                                          : AppFinanceFormat.date(
                                              commitment.dueDate!,
                                              locale: s.locale,
                                            ),
                                    ),
                                    // The amount is the only thing on the
                                    // row's end; the way to remove it is a
                                    // menu behind the row, the same anatomy
                                    // the account rows use, so the figure is
                                    // never squeezed by a control.
                                    trailing: Text(
                                      AppFinanceFormat.money(
                                        commitment.amount,
                                        locale: s.locale,
                                        symbol: s.currency,
                                      ),
                                      style: AppTypography.number(
                                        size: 14,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface,
                                      ),
                                    ),
                                    onLongPress: () =>
                                        _confirmDeleteCommitment(s, commitment),
                                  ),
                              ],
                            ),
                          ),
                        if (!showDemo && archivedAccounts.isNotEmpty) ...[
                          const SizedBox(height: AppDimensions.spaceLg),
                          SectionHeader(title: s.archivedAccounts),
                          QrshCard(
                            child: Column(
                              children: archivedAccounts
                                  .map(
                                    (a) => _accountTile(
                                      account: a,
                                      balance:
                                          walletBalances[a.id] ??
                                          const Money(0, Currency.egp),
                                      s: s,
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                        ],
                        const SizedBox(height: AppDimensions.spaceLg),
                        SectionHeader(
                          title: s.latestTransactions,
                          actionLabel:
                              (!showDemo && widget.onOpenTransactions != null)
                              ? s.viewAll
                              : null,
                          onAction: widget.onOpenTransactions,
                        ),
                        if (showDemo)
                          QrshCard(
                            child: Column(
                              children: DemoFinanceData.activity(s)
                                  .map(
                                    (a) => ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      title: Text(a.title),
                                      subtitle: Text(a.meta),
                                      trailing: Text(
                                        AppFinanceFormat.currency(
                                          a.amount,
                                          locale: s.locale,
                                          symbol: s.currency,
                                        ),
                                        style: AppTypography.number(
                                          size: 14,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          )
                        else if (transactions.isEmpty)
                          QrshCard(
                            child: QrshEmptyState(
                              icon: Icons.receipt_long_outlined,
                              title: s.noActivity,
                              message: s.emptyBody,
                            ),
                          )
                        else
                          QrshCard(
                            child: Column(
                              children: periodTransactions
                                  .take(10)
                                  .map(
                                    (t) => ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      title: Text(_transactionTitle(t, s)),
                                      subtitle: Text(
                                        AppFinanceFormat.date(
                                          t.date,
                                          locale: s.locale,
                                        ),
                                      ),
                                      trailing: Text(
                                        AppFinanceFormat.money(
                                          t.money(t.currency),
                                          locale: s.locale,
                                          symbol: s.currency,
                                        ),
                                        style: AppTypography.number(
                                          size: 14,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // One primary action, pinned above the tab bar, so the sheet is
            // the only way money is added and it is always in reach. It is
            // opaque and separated by a hairline: the sheet scrolls beneath
            // it, and a card passing behind a transparent bar reads as a
            // layout that has broken.
            DecoratedBox(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                border: Border(
                  top: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.spaceLg,
                  AppDimensions.spaceMd,
                  AppDimensions.spaceLg,
                  AppDimensions.spaceMd,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: QrshSecondaryButton(
                          key: const ValueKey('money-transfer-action'),
                          label: s.transfer,
                          onPressed: _finance == null
                              ? null
                              : () => _openAddSheet(transfer: true),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppDimensions.spaceMd),
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: QrshPrimaryButton(
                          key: const ValueKey('money-add-action'),
                          label: s.addMoney,
                          onPressed: _finance == null ? null : _openAddSheet,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Removes a commitment, after asking. Deleting a recorded fact is not an
  /// action to take on a stray tap.
  Future<void> _confirmDeleteCommitment(
    AppStrings s,
    Commitment commitment,
  ) async {
    final finance = _finance;
    if (finance == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(commitment.label),
        content: Text(s.commitmentDelete),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.authCancel),
          ),
          FilledButton(
            key: const ValueKey('commitment-delete-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(s.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await finance.deleteCommitment(commitment.id);
  }

  /// Records a known future outflow.
  ///
  /// Two things only: what it is and how much, plus an optional date. The kind
  /// is not asked for, because a person knows their rent and does not need to
  /// choose between "housing" and "instalment" to record it.
  Future<void> _showCommitmentDialog(AppStrings s) async {
    final finance = _finance;
    if (finance == null) return;
    _commitmentLabel.clear();
    _commitmentAmount.clear();
    DateTime? dueDate;
    String? error;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(s.addCommitment),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: const ValueKey('commitment-label-field'),
                controller: _commitmentLabel,
                autofocus: true,
                decoration: InputDecoration(labelText: s.commitmentLabel),
              ),
              const SizedBox(height: AppDimensions.spaceMd),
              TextField(
                key: const ValueKey('commitment-amount-field'),
                controller: _commitmentAmount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: s.commitmentAmount,
                  suffixText: s.currency,
                ),
              ),
              const SizedBox(height: AppDimensions.spaceMd),
              OutlinedButton.icon(
                key: const ValueKey('commitment-date-button'),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: dialogContext,
                    initialDate: dueDate ?? DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setDialogState(() => dueDate = picked);
                  }
                },
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Text(
                  dueDate == null
                      ? s.commitmentDue
                      : AppFinanceFormat.date(dueDate!, locale: s.locale),
                ),
              ),
              if (error != null) ...[
                const SizedBox(height: AppDimensions.spaceSm),
                Text(
                  error!,
                  style: TextStyle(
                    color: Theme.of(dialogContext).colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(s.authCancel),
            ),
            FilledButton(
              key: const ValueKey('commitment-save-button'),
              onPressed: () async {
                final label = _commitmentLabel.text.trim();
                final minorUnits = AppFinanceFormat.parseMinorUnits(
                  _commitmentAmount.text,
                );
                if (label.isEmpty || minorUnits == null || minorUnits <= 0) {
                  setDialogState(() => error = s.commitmentAmount);
                  return;
                }
                await finance.addCommitment(
                  label: label,
                  amount: Money(minorUnits, Currency.egp),
                  kind: CommitmentKind.other,
                  dueDate: dueDate,
                );
                if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              },
              child: Text(s.save),
            ),
          ],
        ),
      ),
    );
  }

  void _openAddSheet({bool transfer = false}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => QuickAddSheet(startWithTransfer: transfer),
    );
  }

  /// The line under the account name.
  ///
  /// For a credit account that line carries the limit and what is left of it,
  /// and it says what the left-over is: borrowing capacity, not money. A limit
  /// beside a balance with no words around it invites spending.
  String _accountSubtitle(Account account, AppStrings s) {
    final parts = <String>[
      if (account.archived) s.archivedAccounts,
      s.accountTypeLabel(account.type),
    ];
    final limit = account.creditLimit;
    if (limit != null) {
      final balance =
          _finance?.accountBalances[account.id] ?? const Money(0, Currency.egp);
      final owed = balance.amount < 0 ? const Money(0, Currency.egp) : balance;
      final available = limit.amount - owed.amount;
      parts.add(
        '${s.creditLimit} '
        '${AppFinanceFormat.money(limit, locale: s.locale, symbol: s.currency)}',
      );
      parts.add(
        '${s.creditAvailable} '
        '${AppFinanceFormat.money(Money(available < 0 ? 0 : available, Currency.egp), locale: s.locale, symbol: s.currency)}',
      );
    }
    return parts.join(' · ');
  }

  Widget _accountTile({
    required Account account,
    required Money balance,
    required AppStrings s,
  }) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        account.archived
            ? Icons.archive_outlined
            : Icons.account_balance_outlined,
      ),
      title: Text(account.name),
      // Which part of the tree this balance belongs to, on the row. A balance
      // with no classification is the orphan total the foundation rule
      // forbids, and the user should not have to open the account to learn it.
      subtitle: Text(
        _accountSubtitle(account, s),
        key: ValueKey('account-kind-${account.id}'),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (account.kind == AccountKind.liability)
                Text(
                  s.creditUsed,
                  key: ValueKey('account-used-label-${account.id}'),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              QrshMoneyText(
                AppFinanceFormat.money(
                  balance,
                  locale: s.locale,
                  symbol: s.currency,
                ),
                key: ValueKey('account-balance-${account.id}'),
                color: account.kind == AccountKind.liability
                    ? theme.colorScheme.error
                    : theme.colorScheme.onSurface,
              ),
            ],
          ),
          PopupMenuButton<_AccountAction>(
            key: ValueKey('account-menu-${account.id}'),
            padding: EdgeInsets.zero,
            iconSize: AppDimensions.iconSm,
            tooltip: s.account,
            onSelected: (action) => _onAccountAction(account, action),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: _AccountAction.edit,
                child: Text(s.editAccount),
              ),
              PopupMenuItem(
                value: _AccountAction.toggleArchive,
                child: Text(
                  account.archived ? s.unarchiveAccount : s.archiveAccount,
                ),
              ),
              PopupMenuItem(
                value: _AccountAction.delete,
                child: Text(s.deleteAccount),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _onAccountAction(Account account, _AccountAction action) async {
    switch (action) {
      case _AccountAction.edit:
        await _editAccount(account);
      case _AccountAction.toggleArchive:
        await _toggleArchive(account);
      case _AccountAction.delete:
        await _deleteAccount(account);
    }
  }

  Future<void> _editAccount(Account account) async {
    final finance = _finance;
    if (finance == null) return;
    final s = AppLocalizations.of(context);
    final updated = await showDialog<bool>(
      context: context,
      builder: (ctx) =>
          _EditAccountDialog(finance: finance, account: account, strings: s),
    );
    if (updated == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(s.accountUpdated)));
    }
  }

  Future<void> _toggleArchive(Account account) async {
    final finance = _finance;
    if (finance == null) return;
    final s = AppLocalizations.of(context);
    await finance.archiveAccount(account.id, archived: !account.archived);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          account.archived ? s.accountUnarchived : s.accountArchived,
        ),
      ),
    );
  }

  Future<void> _deleteAccount(Account account) async {
    final finance = _finance;
    if (finance == null) return;
    final s = AppLocalizations.of(context);
    final historyCount = finance.transactionCountForAccount(account.id);

    if (historyCount > 0) {
      final archive = await _confirmArchiveInstead(historyCount);
      if (archive) await _archiveAccount(account);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.deleteAccount),
        content: Text(s.deleteAccountConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.close),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final result = await finance.deleteAccount(account.id);
    if (!mounted) return;
    switch (result) {
      case AccountDeletionResult.deleted:
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(s.accountDeleted)));
      case AccountDeletionResult.blockedByHistory:
        final archive = await _confirmArchiveInstead(
          finance.transactionCountForAccount(account.id),
        );
        if (archive) await _archiveAccount(account);
      case AccountDeletionResult.notFound:
        break;
    }
  }

  Future<bool> _confirmArchiveInstead(int count) async {
    final s = AppLocalizations.of(context);
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.accountDeleteBlockedTitle),
        content: Text(s.accountDeleteBlockedBody(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.close),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.archiveInstead),
          ),
        ],
      ),
    );
    return result == true;
  }

  Future<void> _archiveAccount(Account account) async {
    final finance = _finance;
    if (finance == null) return;
    final s = AppLocalizations.of(context);
    await finance.archiveAccount(account.id, archived: true);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(s.accountArchived)));
  }

  String _transactionTitle(Transaction t, AppStrings s) {
    final typeLabel = s.transactionTypeLabel(t.type);
    final notes = t.notes;
    return (notes != null && notes.isNotEmpty) ? notes : typeLabel;
  }
}

enum _AccountAction { edit, toggleArchive, delete }

/// Owns the name controller for the account edit dialog. The controller is
/// disposed with the dialog's State, after the route has fully closed.
class _EditAccountDialog extends StatefulWidget {
  const _EditAccountDialog({
    required this.finance,
    required this.account,
    required this.strings,
  });

  final FinanceService finance;
  final Account account;
  final AppStrings strings;

  @override
  State<_EditAccountDialog> createState() => _EditAccountDialogState();
}

class _EditAccountDialogState extends State<_EditAccountDialog> {
  late final TextEditingController _nameCtrl = TextEditingController(
    text: widget.account.name,
  );
  late AccountType _selectedType = widget.account.type;
  String? _nameError;
  String? _saveError;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final s = widget.strings;
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = s.accountNameRequired);
      return;
    }
    setState(() {
      _nameError = null;
      _saveError = null;
    });
    try {
      await widget.finance.updateAccount(
        id: widget.account.id,
        name: name,
        type: _selectedType,
      );
      if (mounted) Navigator.pop(context, true);
    } on ArgumentError catch (e) {
      if (mounted) {
        setState(() => _saveError = e.message ?? s.operationFailed);
      }
    } catch (_) {
      if (mounted) setState(() => _saveError = s.operationFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    return AlertDialog(
      title: Text(s.editAccount),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameCtrl,
              autofocus: true,
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
              decoration: InputDecoration(
                labelText: s.accountName,
                errorText: _nameError,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spaceMd),
            Text(s.accountType, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: AppDimensions.spaceXs),
            Wrap(
              spacing: AppDimensions.spaceSm,
              runSpacing: AppDimensions.spaceSm,
              children: AccountType.values.map((type) {
                return ChoiceChip(
                  label: Text(s.accountTypeLabel(type)),
                  selected: _selectedType == type,
                  onSelected: (_) => setState(() => _selectedType = type),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        if (_saveError != null) QrshInlineError(message: _saveError!),
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(s.close),
        ),
        FilledButton(onPressed: _save, child: Text(s.save)),
      ],
    );
  }
}

/// The one honest number, above everything else on the Money screen.
///
/// Money used to be the only screen named after money that never showed what
/// the user is worth. It is a strip rather than a hero because Home owns the
/// hero, but it is first, and it leads to Wealth.
class _NetWorthStrip extends StatelessWidget {
  const _NetWorthStrip({
    required this.label,
    required this.value,
    required this.actionLabel,
    this.onTap,
  });

  final String label;
  final String value;
  final String actionLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasValue = value.isNotEmpty;
    return Semantics(
      button: onTap != null,
      label: '$label $value',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        child: QrshCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: theme.textTheme.labelMedium),
                    const SizedBox(height: AppDimensions.spaceXs),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: AnimatedFigure(
                        hasValue ? value : '—',
                        key: netWorthValueKey,
                        style: AppTypography.number(
                          size: 32,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // A chevron alone says "something is here" without saying what.
              // The action is named, and the whole card is its target.
              if (onTap != null) ...[
                const SizedBox(width: AppDimensions.spaceSm),
                Text(
                  actionLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  size: AppDimensions.iconSm,
                  color: theme.colorScheme.primary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FlowRow extends StatelessWidget {
  const _FlowRow({
    required this.label,
    required this.value,
    required this.tone,
  });

  final String label;
  final String value;
  final FinancialTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (tone) {
      FinancialTone.positive => theme.colorScheme.tertiary,
      FinancialTone.negative => theme.colorScheme.error,
      FinancialTone.neutral => theme.colorScheme.onSurface,
    };
    return Row(
      children: [
        Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
        Text(value, style: AppTypography.number(size: 16, color: color)),
      ],
    );
  }
}

/// One card, three rows: the money tools the model already computes and that
/// had no way in from any screen.
///
/// A row carries a real figure when there is one, and otherwise says what the
/// user would do there. It is never greyed out: an unreachable tool and an
/// empty tool are both dead ends.
class _ToolsCard extends StatelessWidget {
  const _ToolsCard({
    required this.strings,
    required this.nextInstalment,
    required this.creditUsedOfLimit,
    required this.onOpenInstalments,
    required this.onOpenGameya,
    required this.onOpenCredit,
  });

  final AppStrings strings;
  final String? nextInstalment;
  final String? creditUsedOfLimit;
  final VoidCallback onOpenInstalments;
  final VoidCallback onOpenGameya;
  final VoidCallback onOpenCredit;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[
      _ToolRow(
        key: const ValueKey('tool-instalments'),
        icon: Icons.calendar_month_outlined,
        title: strings.toolInstallments,
        meta: nextInstalment ?? strings.toolInstallmentsHint,
        hasData: nextInstalment != null,
        onTap: onOpenInstalments,
      ),
      _ToolRow(
        key: const ValueKey('tool-gameya'),
        icon: Icons.groups_outlined,
        title: strings.toolGameya,
        meta: strings.toolGameyaHint,
        hasData: false,
        onTap: onOpenGameya,
      ),
      _ToolRow(
        key: const ValueKey('tool-credit'),
        icon: Icons.credit_card_outlined,
        title: strings.toolCredit,
        meta: creditUsedOfLimit ?? strings.toolCreditHint,
        hasData: creditUsedOfLimit != null,
        onTap: onOpenCredit,
      ),
    ];
    return QrshCard(
      key: const ValueKey('money-tools'),
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 56),
            rows[i],
          ],
        ],
      ),
    );
  }
}

/// A row in the tools card: icon tile, title, one line of meta, chevron.
class _ToolRow extends StatelessWidget {
  const _ToolRow({
    super.key,
    required this.icon,
    required this.title,
    required this.meta,
    required this.hasData,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String meta;
  final bool hasData;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: '$title. $meta',
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spaceMd,
            vertical: AppDimensions.spaceMs,
          ),
          child: Row(
            children: [
              Container(
                width: AppDimensions.iconTile,
                height: AppDimensions.iconTile,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: AppDimensions.iconSm),
              ),
              const SizedBox(width: AppDimensions.spaceMs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      meta,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: hasData
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurfaceVariant,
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
    );
  }
}
