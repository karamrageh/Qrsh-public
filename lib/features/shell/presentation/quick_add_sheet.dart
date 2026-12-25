import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/sound/app_sound.dart';
import '../../../core/sound/sound_service.dart';

import 'package:material_ui/material_ui.dart';

import '../../../core/design_tokens/design_tokens.dart';
import '../../../core/localization/app_finance_format.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/app_strings.dart';
import '../../../shared/widgets/qrsh_widgets.dart';
import '../../finance/domain/entities/account.dart';
import '../../finance/domain/entities/category.dart';
import '../../finance/domain/entities/money.dart';
import '../../finance/domain/finance_errors.dart';
import '../../finance/finance_service.dart';
import '../../../app/providers.dart';
import '../domain/amount_entry.dart';
import 'amount_keypad.dart';

/// Functional Quick Add action sheet.
///
/// Supports income, expense, internal transfer, new borrowing, debt principal
/// repayment and fees. All values are captured as integer minor currency units
/// and persisted through [FinanceService]. No financial action is a preview.
class QuickAddSheet extends ConsumerStatefulWidget {
  const QuickAddSheet({
    super.key,
    this.startWithTransfer = false,
    this.initialDate,
  });

  /// Opens on the transfer operation. The money screen's Transfer action is
  /// the same sheet, one tap further in, rather than a second form.
  final bool startWithTransfer;

  /// The date the entry is dated when the sheet opens. The Journey screen uses
  /// it to fill a missed day, because an entry dated today does not close a
  /// gap that was yesterday.
  final DateTime? initialDate;

  @override
  ConsumerState<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends ConsumerState<QuickAddSheet> {
  FinanceService? get _finance => ref.watch(financeProvider);

  late _OperationType _operation = widget.startWithTransfer
      ? _OperationType.transfer
      : _OperationType.expense;
  String _accountId = '';
  String _counterpartAccountId = '';
  String _categoryId = '';

  /// The amount is typed on the sheet's own keypad, so there is no text field
  /// for it and no system keyboard to open over the form.
  AmountEntry _amount = AmountEntry.empty;
  final TextEditingController _notesController = TextEditingController();
  bool _submitting = false;

  /// Expenses default to today and cannot be dated in the future: a record of
  /// money already spent is not a plan, and a future-dated expense would land
  /// in a month the user has not lived yet.
  late DateTime _date = widget.initialDate ?? DateTime.now();

  String? _accountError;
  String? _counterpartError;
  String? _categoryError;
  String? _amountError;
  String? _submitError;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  /// The accounts the entry is recorded against.
  ///
  /// An expense, income or fee can come out of a card as easily as a wallet, so
  /// those keep every account. A transfer and both debt operations move money
  /// in or out of an asset account, and offering a debt as the place the money
  /// came from would record something that did not happen.
  List<({String id, String label})> get _accounts {
    final kind = switch (_operation) {
      _OperationType.expense ||
      _OperationType.income ||
      _OperationType.fee => null,
      _OperationType.transfer ||
      _OperationType.borrowing ||
      _OperationType.repayment => AccountKind.asset,
    };
    return _finance?.activeAccounts
            .where((a) => kind == null || a.kind == kind)
            .map((a) => (id: a.id, label: a.name))
            .toList() ??
        const [];
  }

  /// Categories the current operation can be filed under.
  ///
  /// A category belongs to one kind of movement, so offering every category
  /// for every operation let an expense be filed as income. Transfers,
  /// borrowing and repayment do not carry a category at all, so they get none.
  List<({String id, String label})> get _categories =>
      _finance?.categories
          .where((c) => c.type == _categoryTypeForOperation)
          .map((c) => (id: c.id, label: c.name))
          .toList() ??
      const [];

  CategoryType? get _categoryTypeForOperation => switch (_operation) {
    _OperationType.expense => CategoryType.expense,
    _OperationType.income => CategoryType.income,
    _OperationType.fee => CategoryType.fee,
    _OperationType.transfer ||
    _OperationType.borrowing ||
    _OperationType.repayment => null,
  };

  /// Whether this operation is filed under a category at all.
  bool get _needsCategory => _categoryTypeForOperation != null;

  /// The accounts the counterpart side can be.
  ///
  /// A transfer moves money between two asset accounts; borrowing and
  /// repayment always involve the liability, so offering a wallet as the other
  /// side of a debt was a way to record something that did not happen.
  List<({String id, String label})> get _counterpartAccounts {
    final kind = _operation == _OperationType.transfer
        ? AccountKind.asset
        : AccountKind.liability;
    return _finance?.activeAccounts
            .where((a) => a.kind == kind)
            .map((a) => (id: a.id, label: a.name))
            .toList() ??
        const [];
  }

  bool get _needsCounterpart =>
      _operation == _OperationType.transfer ||
      _operation == _OperationType.borrowing ||
      _operation == _OperationType.repayment;

  Future<void> _submit() async {
    if (_submitting) return;
    final finance = _finance;
    if (finance == null) {
      Navigator.of(context).pop();
      return;
    }
    final s = AppLocalizations.of(context);

    // Validation reports into the fields themselves rather than into a
    // snackbar that disappears before the user has read it.
    setState(() {
      _accountError = _accountId.isEmpty ? s.selectAccountRequired : null;
      // When the account has no categories at all, the empty state below the
      // field already explains it; a "select a category" error on top of that
      // would be asking for something that does not exist.
      _categoryError = _needsCategory && _categoryId.isEmpty
          ? s.selectCategoryRequired
          : null;
      _counterpartError = null;
      _amountError = null;
      _submitError = null;
    });
    // With no categories at all there is nothing to record against. Say so next
    // to the button the user just pressed rather than ignoring the tap.
    if (_needsCategory && _categories.isEmpty) {
      setState(() => _submitError = s.noCategoriesToRecord);
      return;
    }
    if (_accountId.isEmpty) return;
    if (_needsCategory && _categoryId.isEmpty) return;

    // The counterpart must be chosen and must differ from the primary account.
    if (_needsCounterpart) {
      final counterpartError = _counterpartAccountId.isEmpty
          ? s.selectCounterpartRequired
          : _counterpartAccountId == _accountId
          ? s.differentCounterpartRequired
          : null;
      if (counterpartError != null) {
        setState(() => _counterpartError = counterpartError);
        return;
      }
    }

    final amount = _parseAmount();
    if (amount == null || amount <= 0) {
      setState(() => _amountError = s.invalidAmount);
      return;
    }

    setState(() => _submitting = true);
    try {
      switch (_operation) {
        case _OperationType.income:
          await finance.addIncome(
            accountId: _accountId,
            categoryId: _categoryId,
            amountMinorUnits: amount,
            date: _date,
            notes: _notesController.text,
          );
        case _OperationType.expense:
          await finance.addExpense(
            accountId: _accountId,
            categoryId: _categoryId,
            amountMinorUnits: amount,
            date: _date,
            notes: _notesController.text,
          );
        case _OperationType.fee:
          await finance.addFee(
            accountId: _accountId,
            categoryId: _categoryId,
            amountMinorUnits: amount,
            notes: _notesController.text,
          );
        case _OperationType.transfer:
          await finance.addTransfer(
            fromAccountId: _accountId,
            toAccountId: _counterpartAccountId,
            amountMinorUnits: amount,
            notes: _notesController.text,
          );
        case _OperationType.borrowing:
          await finance.addBorrowing(
            assetAccountId: _accountId,
            liabilityAccountId: _counterpartAccountId,
            amountMinorUnits: amount,
            notes: _notesController.text,
          );
        case _OperationType.repayment:
          await finance.addRepayment(
            assetAccountId: _accountId,
            liabilityAccountId: _counterpartAccountId,
            amountMinorUnits: amount,
            notes: _notesController.text,
          );
      }
      if (mounted) {
        Navigator.of(context).pop();
      }
      // Something happened: a sound marks it, and the screen shows it too. It
      // is not awaited - a sound must never hold up the screen it belongs to -
      // and a transfer gets its own so the two are distinguishable with the
      // phone in a pocket.
      unawaited(
        ref
            .read(soundServiceProvider)
            .play(
              _operation == _OperationType.transfer
                  ? AppSound.transfer
                  : AppSound.recorded,
            ),
      );
    } on AccountNotFoundException {
      if (mounted) {
        setState(() => _submitError = s.accountNoLongerExists);
      }
    } on ArgumentError catch (e) {
      if (mounted) {
        setState(() => _submitError = e.message ?? s.operationFailed);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _submitError = s.operationFailed);
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  /// Parses the amount text into integer minor currency units (2 decimals).
  /// Supports both Western and Arabic-Indic digits.
  int? _parseAmount() => AppFinanceFormat.parseMinorUnits(_amount.text);

  void _typeDigit(String digit) {
    setState(() {
      _amount = _amount.appendDigit(digit);
      _amountError = null;
    });
  }

  void _typeSeparator() {
    setState(() {
      _amount = _amount.appendSeparator();
      _amountError = null;
    });
  }

  void _backspace() {
    setState(() {
      _amount = _amount.backspace();
      _amountError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    // While a note is being typed the system keyboard is up and the keypad is
    // not needed. Giving it up is what keeps the form on one screen instead of
    // scrolling under the keyboard.
    final typingNote = keyboardInset > 0;

    // Modal bottom sheets are not resized by Scaffold when the keyboard opens,
    // so the inset is applied explicitly.
    return AnimatedPadding(
      key: const ValueKey('quick-add-keyboard-inset'),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimensions.spaceLg,
            AppDimensions.spaceSm,
            AppDimensions.spaceLg,
            AppDimensions.spaceMd,
          ),
          // Everything is on this one screen: no scrolling, so nothing the
          // entry needs is below the fold. The keypad is the one part that
          // gives way when the screen is short.
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.addTitle,
                key: const ValueKey('quick-add-title'),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppDimensions.spaceXs),
              _AmountDisplay(strings: s, entry: _amount, error: _amountError),
              const SizedBox(height: AppDimensions.spaceSm),
              _operationSelector(),
              const SizedBox(height: AppDimensions.spaceSm),
              if (!typingNote) ...[
                Flexible(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: AmountKeypad.preferredHeight(48),
                    ),
                    child: AmountKeypad(
                      locale: s.locale,
                      backspaceLabel: s.deleteDigit,
                      onDigit: _typeDigit,
                      onSeparator: _typeSeparator,
                      onBackspace: _backspace,
                    ),
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceSm),
              ],
              _accountField(s),
              if (_needsCounterpart) ...[
                const SizedBox(height: AppDimensions.spaceXs),
                _counterpartField(s),
              ],
              if (_needsCategory) ...[
                const SizedBox(height: AppDimensions.spaceXs),
                _categoryField(s),
              ],
              const SizedBox(height: AppDimensions.spaceSm),
              _dateAndNotesRow(s, theme),
              if (_submitError != null) ...[
                const SizedBox(height: AppDimensions.spaceXs),
                Text(
                  _submitError!,
                  key: const ValueKey('quick-add-error'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: AppDimensions.spaceSm),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: QrshPrimaryButton(
                      label: _submitting ? s.saving : s.add,
                      onPressed: _submitting ? null : _submit,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spaceSm),
                  Expanded(
                    child: QrshSecondaryButton(
                      label: s.close,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showCreateAccountDialog() async {
    final finance = _finance;
    if (finance == null) return;
    final s = AppLocalizations.of(context);

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => _CreateAccountDialog(
        finance: finance,
        onCreated: (account) {
          if (mounted) setState(() => _accountId = account.id);
        },
      ),
    );
    if (created == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(s.accountCreated)));
    }
  }

  Widget _operationSelector() {
    final s = AppLocalizations.of(context);
    final options = [
      (
        type: _OperationType.expense,
        label: s.addExpense,
        icon: Icons.south_east,
      ),
      (type: _OperationType.income, label: s.addIncome, icon: Icons.north_east),
      (
        type: _OperationType.transfer,
        label: s.transfer,
        icon: Icons.swap_horiz,
      ),
      (
        type: _OperationType.borrowing,
        label: s.borrowing,
        icon: Icons.handshake_outlined,
      ),
      (
        type: _OperationType.repayment,
        label: s.repayment,
        icon: Icons.payments_outlined,
      ),
      (
        type: _OperationType.fee,
        label: s.fee,
        icon: Icons.receipt_long_outlined,
      ),
    ];
    // One row, scrolled sideways rather than wrapped: six wrapped chips cost
    // four rows of a short screen, which is the room the keypad needs.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: options.map((o) {
          final selected = _operation == o.type;
          return ChoiceChip(
            label: Text(o.label),
            selected: selected,
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            onSelected: (_) => setState(() {
              _operation = o.type;
              // A category from the previous operation does not belong to this
              // one, and silently keeping it would file the entry wrongly.
              if (!_categories.any((c) => c.id == _categoryId)) {
                _categoryId = '';
              }
              if (!_accounts.any((a) => a.id == _accountId)) {
                _accountId = '';
              }
              if (!_counterpartAccounts.any(
                (a) => a.id == _counterpartAccountId,
              )) {
                _counterpartAccountId = '';
              }
              _categoryError = null;
              _submitError = null;
            }),
          );
        }).toList(),
      ),
    );
  }

  /// The account label names the direction of the movement: money leaves for
  /// an expense and arrives for income, and the same word for both made the
  /// user guess which way the entry would go.
  String _accountLabel(AppStrings s) => switch (_operation) {
    _OperationType.expense => s.paidFrom,
    _OperationType.income => s.receivedInto,
    _ => s.account,
  };

  Widget _accountField(AppStrings s) {
    return _field(
      label: _accountLabel(s),
      error: _accountError,
      children: [
        ..._accounts.map(
          (a) => _OptionChip(
            label: a.label,
            selected: _accountId == a.id,
            onTap: () => setState(() => _accountId = a.id),
          ),
        ),
        ActionChip(
          avatar: const Icon(Icons.add, size: AppDimensions.iconSm),
          label: Text(s.createAccount),
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          onPressed: _showCreateAccountDialog,
        ),
      ],
    );
  }

  Widget _counterpartField(AppStrings s) {
    return _field(
      label: s.counterpart,
      error: _counterpartError,
      children: _counterpartAccounts.isEmpty
          ? [
              Text(
                _operation == _OperationType.transfer
                    ? s.noAccounts
                    : s.noLiabilityAccounts,
                key: const ValueKey('quick-add-no-counterpart'),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ]
          : _counterpartAccounts
                .map(
                  (a) => _OptionChip(
                    label: a.label,
                    selected: _counterpartAccountId == a.id,
                    onTap: () => setState(() {
                      _counterpartAccountId = a.id;
                      _counterpartError = null;
                    }),
                  ),
                )
                .toList(),
    );
  }

  Widget _categoryField(AppStrings s) {
    return _field(
      label: s.category,
      error: _categoryError,
      children: _categories.isEmpty
          ? [
              Text(
                s.noCategories,
                key: const ValueKey('quick-add-no-categories'),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ]
          : _categories
                .map(
                  (c) => _OptionChip(
                    label: s.localizedCategoryName(c.id, c.label),
                    selected: _categoryId == c.id,
                    onTap: () => setState(() => _categoryId = c.id),
                  ),
                )
                .toList(),
    );
  }

  /// The date and the note share one row.
  ///
  /// Both are optional detail: the date is already today and the note is
  /// already empty, so neither is worth a full row of the one screen the entry
  /// has to fit on.
  Widget _dateAndNotesRow(AppStrings s, ThemeData theme) {
    final formatted = AppFinanceFormat.date(_date, locale: s.locale);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        InkWell(
          key: const ValueKey('quick-add-date'),
          onTap: _submitting ? null : _pickDate,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceSm,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.calendar_today_outlined, size: 18),
                const SizedBox(width: AppDimensions.spaceXs),
                Text(formatted, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppDimensions.spaceSm),
        Expanded(
          child: TextField(
            key: const ValueKey('quick-add-notes'),
            controller: _notesController,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: s.notes,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spaceSm,
                vertical: AppDimensions.spaceSm,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year, now.month, now.day),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  /// One labelled row of choices.
  ///
  /// The choices scroll sideways rather than wrapping onto a second line: a
  /// wrapped list of accounts would push the keypad and the date off the
  /// screen, and the row a person needs is the first one anyway.
  Widget _field({
    required String label,
    required List<Widget> children,
    String? error,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: AppDimensions.spaceXs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(width: AppDimensions.spaceSm),
                children[i],
              ],
            ],
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: AppDimensions.spaceXs),
          Text(
            error,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: Theme.of(context).colorScheme.error),
          ),
        ],
      ],
    );
  }
}

/// The amount, large enough to read with the phone held away from the face.
///
/// It states the currency beside the figure rather than inside it, so the
/// digits keep one shape as they are typed, and it shows a zero before
/// anything is typed: an empty box above a keypad reads as a broken field.
class _AmountDisplay extends StatelessWidget {
  const _AmountDisplay({
    required this.strings,
    required this.entry,
    required this.error,
  });

  final AppStrings strings;
  final AmountEntry entry;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final typed = AppFinanceFormat.partialAmount(
      entry.text,
      locale: strings.locale,
    );
    final shown = typed.isEmpty
        ? AppFinanceFormat.localizeDigits('0', locale: strings.locale)
        : typed;

    return Semantics(
      label: strings.amount,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  shown,
                  key: const ValueKey('quick-add-amount'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.number(
                    size: 40,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.spaceXs),
              Text(
                strings.currency,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          if (error != null) ...[
            const SizedBox(height: AppDimensions.spaceXs),
            Text(
              error!,
              key: const ValueKey('quick-add-amount-error'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

enum _OperationType { income, expense, transfer, borrowing, repayment, fee }

class _OptionChip extends StatelessWidget {
  const _OptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      onSelected: (_) => onTap(),
    );
  }
}

/// Owns the text controllers for the create-account dialog so they are
/// disposed only after the dialog route is completely gone.
class _CreateAccountDialog extends StatefulWidget {
  const _CreateAccountDialog({required this.finance, required this.onCreated});

  final FinanceService finance;
  final ValueChanged<Account> onCreated;

  @override
  State<_CreateAccountDialog> createState() => _CreateAccountDialogState();
}

class _CreateAccountDialogState extends State<_CreateAccountDialog> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _balanceCtrl = TextEditingController();
  AccountType _selectedType = AccountType.cash;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _balanceCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final s = AppLocalizations.of(context);
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(s.accountNameRequired)));
      return;
    }
    final balanceUnits = _balanceCtrl.text.trim().isEmpty
        ? 0
        : AppFinanceFormat.parseMinorUnits(_balanceCtrl.text);
    if (balanceUnits == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(s.invalidOpeningBalance)));
      return;
    }
    final kind = _selectedType == AccountType.liability
        ? AccountKind.liability
        : AccountKind.asset;
    final account = await widget.finance.createAccount(
      name: name,
      type: _selectedType,
      kind: kind,
      openingBalance: Money(balanceUnits, Currency.egp),
    );
    widget.onCreated(account);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(s.createAccount),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: s.accountName,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                ),
              ),
              autofocus: true,
            ),
            const SizedBox(height: AppDimensions.spaceMd),
            Text(s.accountType, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: AppDimensions.spaceXs),
            Wrap(
              spacing: AppDimensions.spaceSm,
              runSpacing: AppDimensions.spaceSm,
              children: AccountType.values.map((t) {
                return ChoiceChip(
                  label: Text(s.accountTypeLabel(t)),
                  selected: _selectedType == t,
                  onSelected: (_) => setState(() => _selectedType = t),
                );
              }).toList(),
            ),
            const SizedBox(height: AppDimensions.spaceMd),
            TextField(
              controller: _balanceCtrl,
              decoration: InputDecoration(
                labelText: s.openingBalance,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                ),
                prefixText: '${s.currency} ',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: false,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(s.close),
        ),
        FilledButton(onPressed: _save, child: Text(s.add)),
      ],
    );
  }
}
