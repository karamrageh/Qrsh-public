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
