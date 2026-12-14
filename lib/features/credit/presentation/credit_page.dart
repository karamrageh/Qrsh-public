import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/design_tokens/design_tokens.dart';
import '../../../core/localization/app_finance_format.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/app_strings.dart';
import '../../../shared/widgets/qrsh_widgets.dart';
import '../../finance/domain/entities/account.dart';
import '../../finance/domain/entities/money.dart';
import '../../finance/finance_service.dart';

/// What each card's borrowing ceiling holds.
///
/// A limit is not money: it never enters a balance, net worth, or what is
/// available to spend. This screen states it as capacity, and states what is
/// used of it as what the user owes.
class CreditPage extends ConsumerWidget {
  const CreditPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final finance = ref.watch(financeProvider);
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final accounts = finance.accounts
        .where((a) => !a.archived && a.type == AccountType.liability)
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(title: Text(s.creditTitle)),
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
                  Text(s.creditIntro, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: AppDimensions.spaceLg),
                  if (accounts.isEmpty)
                    QrshCard(
                      child: QrshEmptyState(
                        key: const ValueKey('credit-empty'),
                        icon: Icons.credit_card_outlined,
                        title: s.creditEmptyTitle,
                        message: s.creditEmptyBody,
                        dense: true,
                      ),
                    )
                  else
                    for (final account in accounts) ...[
                      _CreditAccountCard(
                        account: account,
                        owed: _owed(finance, account),
                        strings: s,
                      ),
                      const SizedBox(height: AppDimensions.spaceMs),
                    ],
                  const SizedBox(height: AppDimensions.spaceLg),
                  QrshPrimaryButton(
                    key: const ValueKey('credit-add-card'),
                    label: s.creditAddCard,
                    onPressed: () => _addCard(context, ref),
                  ),
                  const SizedBox(height: AppDimensions.spaceSm),
                  Text(
                    s.creditNotDebt,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  // The settings provider is watched so a language change
                  // rebuilds this screen with the same figures.
                  if (!settings.onboardingComplete) const SizedBox.shrink(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Adds a card with its limit in one flow: the two facts the screen is
  /// about are asked for together, not spread over two places.
  static Future<void> _addCard(BuildContext context, WidgetRef ref) async {
    final finance = ref.read(financeProvider);
    final s = AppLocalizations.of(context);
    final name = TextEditingController();
    final limit = TextEditingController();
    var error = false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(s.creditAddCard),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              QrshTextField(controller: name, label: s.creditCardName),
              const SizedBox(height: AppDimensions.spaceSm),
              QrshTextField(controller: limit, label: s.creditLimitField),
              if (error) ...[
                const SizedBox(height: AppDimensions.spaceSm),
                Text(
                  s.creditNameRequired,
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(s.close),
            ),
            FilledButton(
              onPressed: () {
                if (name.text.trim().isEmpty) {
                  setDialogState(() => error = true);
                  return;
                }
                Navigator.pop(context, true);
              },
              child: Text(s.save),
            ),
          ],
        ),
      ),
    );
    if (saved != true) return;

    final minor = AppFinanceFormat.parseMinorUnits(limit.text.trim());
    await finance.createAccount(
      name: name.text.trim(),
      type: AccountType.liability,
      creditLimit: minor == null || minor <= 0
          ? null
          : Money(minor, Currency.egp),
    );
  }

  /// Removes a card. History is never destroyed: a card with transactions is
  /// archived out of the live accounts, and the app says why before it does it.
  /// An empty card is deleted outright, after asking.
  static Future<void> _deleteCard(
    BuildContext context,
    WidgetRef ref,
    Account account,
  ) async {
    final finance = ref.read(financeProvider);
    final s = AppLocalizations.of(context);
    final history = finance.transactionCountForAccount(account.id);

    if (history > 0) {
      final archive = await _confirmArchive(context, s, history);
      if (archive) await finance.archiveAccount(account.id, archived: true);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.deleteAccount),
        content: Text(s.deleteAccountConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.close),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final result = await finance.deleteAccount(account.id);
    if (result == AccountDeletionResult.blockedByHistory) {
      if (!context.mounted) return;
      final archive = await _confirmArchive(
        context,
        s,
        finance.transactionCountForAccount(account.id),
      );
      if (archive) await finance.archiveAccount(account.id, archived: true);
    }
  }

  static Future<bool> _confirmArchive(
    BuildContext context,
    AppStrings s,
    int count,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.accountDeleteBlockedTitle),
        content: Text(s.accountDeleteBlockedBody(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.close),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.archiveInstead),
          ),
        ],
      ),
    );
    return result == true;
  }

  /// What is owed on an account, in the account's own direction: a card
  /// purchase increases what is owed, so a negative balance is the debt.
  static Money _owed(FinanceService finance, Account account) {
    final balance =
        finance.accountBalances[account.id] ?? const Money(0, Currency.egp);
    if (balance.amount >= 0) return const Money(0, Currency.egp);
    return Money(-balance.amount, balance.currency);
  }
}

class _CreditAccountCard extends ConsumerWidget {
  const _CreditAccountCard({
    required this.account,
    required this.owed,
    required this.strings,
  });

  final Account account;
  final Money owed;
  final AppStrings strings;

  String _money(Money value) => AppFinanceFormat.money(
    value,
    locale: strings.locale,
    symbol: strings.currency,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final limit = account.creditLimit;
    final available = limit == null
        ? null
        : Money(
            (limit.amount - owed.amount).clamp(0, limit.amount),
            limit.currency,
          );

    return QrshCard(
      key: ValueKey('credit-account-${account.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(account.name, style: theme.textTheme.titleMedium),
              ),
              TextButton(
                key: ValueKey('credit-set-limit-${account.id}'),
                onPressed: () => _editLimit(context, ref),
                child: Text(
                  limit == null
                      ? strings.creditSetLimit
                      : strings.creditEditLimit,
                ),
              ),
              PopupMenuButton<String>(
                key: ValueKey('credit-menu-${account.id}'),
                onSelected: (value) async {
                  if (value == 'archive') {
                    await ref
                        .read(financeProvider)
                        .archiveAccount(account.id, archived: true);
                  } else if (value == 'delete') {
                    await CreditPage._deleteCard(context, ref, account);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'archive',
                    child: Text(strings.archiveAccount),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(strings.deleteAccount),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceXs),
          if (limit == null)
            Text(
              strings.creditNoLimitSet,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else ...[
            _Figure(
              label: strings.creditUsed,
              value: _money(owed),
              tone: theme.colorScheme.error,
            ),
            _Figure(
              label: strings.creditAvailable,
              value: _money(available!),
              tone: theme.colorScheme.tertiary,
            ),
            _Figure(
              label: strings.creditLimit,
              value: _money(limit),
              tone: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: AppDimensions.spaceXs),
            Text(
              strings.creditUsedHint,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _editLimit(BuildContext context, WidgetRef ref) async {
    final finance = ref.read(financeProvider);
    final s = strings;
    final controller = TextEditingController(
      text: account.creditLimit == null
          ? ''
          : (account.creditLimit!.amount / 100).toStringAsFixed(2),
    );
    final value = await showDialog<String?>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.creditSetLimit),
        content: QrshTextField(
          controller: controller,
          label: s.creditLimitField,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, ''),
            child: Text(s.clearLimitAction),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text(s.save),
          ),
        ],
      ),
    );
    if (value == null) return;
    final minor = value.trim().isEmpty
        ? 0
        : AppFinanceFormat.parseMinorUnits(value);
    await finance.updateAccount(
      id: account.id,
      name: account.name,
      type: account.type,
      creditLimit: minor == null || minor <= 0
          ? null
          : Money(minor, account.currency),
      clearCreditLimit: minor == null || minor <= 0,
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, required this.tone});

  final String label;
  final String value;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.spaceXs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: theme.textTheme.labelMedium)),
          Text(value, style: AppTypography.number(size: 17, color: tone)),
        ],
      ),
    );
  }
}
