import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_tokens/design_tokens.dart';
import '../../../core/localization/app_finance_format.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/settings/app_settings_controller.dart';
import '../../../shared/widgets/qrsh_widgets.dart';
import '../../demo/presentation/demo_finance_data.dart';
import '../../finance/domain/entities/account.dart';
import '../../finance/domain/entities/money.dart';
import '../../finance/domain/entities/transaction.dart';
import '../../finance/finance_service.dart';
import '../../finance/presentation/finance_figures.dart';
import '../../shell/presentation/quick_add_sheet.dart';
import '../../../app/providers.dart';

class MoneyPage extends ConsumerStatefulWidget {
  const MoneyPage({super.key, this.onOpenTransactions, this.onOpenWealth});

  final VoidCallback? onOpenTransactions;
  final VoidCallback? onOpenWealth;

  @override
  ConsumerState<MoneyPage> createState() => _MoneyPageState();
}

class _MoneyPageState extends ConsumerState<MoneyPage> {
  FinanceService? get _finance => ref.watch(financeProvider);
  AppSettingsController get _settings => ref.watch(settingsProvider);

  /// The figures this screen shows, from the one place that decides between
  /// live and demonstration values. An empty database has no figures at all:
  /// a zero the user never entered is a number that lies about their money.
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

    return Scaffold(
      appBar: AppBar(title: Text(s.moneyTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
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
                        _NetWorthStrip(
                          label: s.netWorth,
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
                        const SizedBox(height: AppDimensions.spaceLg),
                        Text(
                          s.moneySubtitle,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppDimensions.spaceLg),
                        FinancialIndicator(
                          label: s.availableBalance,
                          value: loading
                              ? s.hidden
                              : _figures(s).hasBasis || _figures(s).isDemo
                              ? _figures(s).value(FigureKeys.availableBalance)
                              : '',
                          hidden: false,
                        ),
                        const SizedBox(height: AppDimensions.spaceLg),
                        SectionHeader(title: s.accounts),
                        if (showDemo)
                          QrshCard(
                            child: Column(
                              children: DemoFinanceData.accounts(s)
                                  .map(
                                    (a) => ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      leading: const Icon(
                                        Icons.account_balance_outlined,
                                      ),
                                      title: Text(a.name),
                                      trailing: Text(
                                        AppFinanceFormat.currency(
                                          a.balance,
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
                              children: transactions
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
            // the only way money is added and it is always in reach.
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.spaceLg,
                0,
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
                        icon: Icons.swap_horiz,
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
        account.archived
            ? '${s.archivedAccounts} · ${s.accountTypeLabel(account.type)}'
            : s.accountTypeLabel(account.type),
        key: ValueKey('account-kind-${account.id}'),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          QrshMoneyText(
            AppFinanceFormat.money(
              balance,
              locale: s.locale,
              symbol: s.currency,
            ),
            key: ValueKey('account-balance-${account.id}'),
            color: theme.colorScheme.onSurface,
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
  const _NetWorthStrip({required this.label, required this.value, this.onTap});

  final String label;
  final String value;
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
                      child: Text(
                        hasValue ? value : '—',
                        key: netWorthValueKey,
                        maxLines: 1,
                        style: AppTypography.number(
                          size: 26,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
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
