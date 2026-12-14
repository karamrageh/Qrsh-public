import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_tokens/design_tokens.dart';
import '../../../core/localization/app_finance_format.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/app_strings.dart';
import '../../../shared/widgets/qrsh_widgets.dart';
import '../../finance/domain/entities/account.dart';
import '../../finance/domain/entities/category.dart';
import '../../finance/domain/entities/money.dart';
import '../../finance/domain/entities/transaction.dart';
import '../../finance/finance_service.dart';
import '../../../app/providers.dart';

/// Full transaction history with search, type/account/category/date filters,
/// and per-transaction edit / delete actions.
class TransactionsPage extends ConsumerStatefulWidget {
  const TransactionsPage({super.key, this.initialDate});

  /// A single day to open on. The Journey screen's week cells open the day
  /// they name, not the whole ledger.
  final DateTime? initialDate;

  @override
  ConsumerState<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends ConsumerState<TransactionsPage> {
  final _searchController = TextEditingController();

  FinanceService get _finance => ref.watch(financeProvider);

  TransactionType? _typeFilter;
  String? _accountFilter;
  String? _categoryFilter;
  DateTimeRange? _dateFilter;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialDate;
    if (initial != null) {
      _dateFilter = DateTimeRange(
        start: DateTime(initial.year, initial.month, initial.day),
        end: DateTime(initial.year, initial.month, initial.day, 23, 59, 59),
      );
    }
    _searchController.addListener(_onSearchChange);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChange);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChange() {
    if (mounted) setState(() {});
  }

  AppStrings get _s => AppLocalizations.of(context);

  /// Localized label for a transaction type in the current locale.
  String _typeLabel(TransactionType type) {
    return switch (type) {
      TransactionType.income => _s.addIncome,
      TransactionType.expense => _s.addExpense,
      TransactionType.transfer => _s.transfer,
      TransactionType.borrowing => _s.borrowing,
      TransactionType.repayment => _s.repayment,
      TransactionType.fee => _s.fee,
    };
  }

  String _accountName(String? id) {
    if (id == null) return '';
    final a = _finance.accounts.firstWhere(
      (e) => e.id == id,
      orElse: () => Account(
        id: '',
        name: '',
        type: AccountType.cash,
        kind: AccountKind.asset,
        currency: Currency.egp,
        openingBalance: const Money(0, Currency.egp),
        archived: false,
        createdAt: DateTime(2000),
      ),
    );
    return a.name;
  }

  String _categoryName(String? id) {
    if (id == null) return '';
    final c = _finance.categories.firstWhere(
      (e) => e.id == id,
      orElse: () => Category(
        id: '',
        name: '',
        type: CategoryType.expense,
        createdAt: DateTime(2000),
      ),
    );
    return _s.localizedCategoryName(c.id, c.name);
  }

  bool get _anyFilter =>
      _typeFilter != null ||
      _accountFilter != null ||
      _categoryFilter != null ||
      _dateFilter != null;

  List<Transaction> get _filtered {
    final query = _searchController.text.trim().toLowerCase();
    return _finance.transactions.where((t) {
      if (_typeFilter != null && t.type != _typeFilter) return false;
      if (_accountFilter != null &&
          t.accountId != _accountFilter &&
          t.counterpartAccountId != _accountFilter) {
        return false;
      }
      if (_categoryFilter != null && t.categoryId != _categoryFilter) {
        return false;
      }
      if (_dateFilter != null) {
        if (t.date.isBefore(_dateFilter!.start)) return false;
        if (t.date.isAfter(_dateFilter!.end)) return false;
      }
      if (query.isEmpty) return true;
      final haystack = <String>[
        _typeLabel(t.type),
        t.notes ?? '',
        _accountName(t.accountId),
        _categoryName(t.categoryId),
      ].join(' ').toLowerCase();
      return haystack.contains(query);
    }).toList();
  }

  Future<void> _startEdit(Transaction t) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _NotesEditorSheet(initialNotes: t.notes ?? ''),
    );
    if (result == null || !mounted) return;
    await _finance.updateTransaction(t.copyWith(notes: result));
  }

  Future<void> _confirmDelete(Transaction t) async {
    final isPaired = t.group != null && t.group!.isNotEmpty;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_s.delete),
        content: Text(
          isPaired ? _s.deletePairedConfirmation : _s.deleteConfirmation,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(_s.close),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(_s.delete),
          ),
        ],
      ),
    );
    if (result != true) return;
    await _finance.deleteTransaction(t.id);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final transactions = _filtered;

    return Scaffold(
      appBar: AppBar(title: Text(s.latestTransactions)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppDimensions.spaceLg,
                AppDimensions.spaceSm,
                AppDimensions.spaceLg,
                AppDimensions.spaceSm,
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  isDense: true,
                  hintText: s.search,
                  prefixIcon: const Icon(
                    Icons.search,
                    size: AppDimensions.iconSm,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spaceSm),
            _FilterBar(
              typeFilter: _typeFilter,
              accountFilter: _accountFilter,
              categoryFilter: _categoryFilter,
              dateFilter: _dateFilter,
              accounts: _finance.accounts,
              categories: _finance.categories,
              onTypeChanged: (v) => setState(() => _typeFilter = v),
              onAccountChanged: (v) => setState(() => _accountFilter = v),
              onCategoryChanged: (v) => setState(() => _categoryFilter = v),
              onDateChanged: (v) => setState(() => _dateFilter = v),
            ),
            if (_anyFilter)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.spaceLg,
                  0,
                  AppDimensions.spaceLg,
                  AppDimensions.spaceSm,
                ),
                child: Wrap(
                  spacing: AppDimensions.spaceSm,
                  runSpacing: AppDimensions.spaceSm,
                  children: [
                    if (_typeFilter != null)
                      _ActiveFilterChip(
                        label: _typeLabel(_typeFilter!),
                        onRemove: () => setState(() => _typeFilter = null),
                      ),
                    if (_accountFilter != null)
                      _ActiveFilterChip(
                        label: _accountName(_accountFilter),
                        onRemove: () => setState(() => _accountFilter = null),
                      ),
                    if (_categoryFilter != null)
                      _ActiveFilterChip(
                        label: _categoryName(_categoryFilter),
                        onRemove: () => setState(() => _categoryFilter = null),
                      ),
                    if (_dateFilter != null)
                      _ActiveFilterChip(
                        label:
                            '${_formatDate(_dateFilter!.start)} – '
                            '${_formatDate(_dateFilter!.end)}',
                        onRemove: () => setState(() => _dateFilter = null),
                      ),
                  ],
                ),
              ),
            if (transactions.isEmpty)
              Expanded(
                child: Center(
                  child: QrshEmptyState(
                    icon: Icons.history_toggle_off,
                    title: s.noActivity,
                    message: s.emptyBody,
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spaceLg,
                    vertical: AppDimensions.spaceSm,
                  ),
                  itemCount: transactions.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: AppDimensions.spaceSm),
                  itemBuilder: (_, i) {
                    final t = transactions[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      onTap: () => _startEdit(t),
                      leading: _TypeIcon(type: t.type),
                      title: Text(t.notes ?? _typeLabel(t.type)),
                      subtitle: Text(
                        '${_accountName(t.accountId)}\n'
                        '${_formatDate(t.date)}',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            AppFinanceFormat.money(
                              t.money(t.currency),
                              locale: s.locale,
                              symbol: s.currency,
                            ),
                            style: AppTypography.number(
                              size: 14,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(width: AppDimensions.spaceSm),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: AppDimensions.iconSm,
                            ),
                            onPressed: () => _startEdit(t),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(
                              Icons.delete_outline,
                              size: AppDimensions.iconSm,
                            ),
                            onPressed: () => _confirmDelete(t),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    return AppFinanceFormat.date(d, locale: _s.locale);
  }
}

class _ActiveFilterChip extends StatelessWidget {
  const _ActiveFilterChip({required this.label, required this.onRemove});
  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return InputChip(
      label: Text(label),
      onSelected: (_) => onRemove(),
      selected: true,
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.typeFilter,
    required this.accountFilter,
    required this.categoryFilter,
    required this.dateFilter,
    required this.accounts,
    required this.categories,
    required this.onTypeChanged,
    required this.onAccountChanged,
    required this.onCategoryChanged,
    required this.onDateChanged,
  });

  final TransactionType? typeFilter;
  final String? accountFilter;
  final String? categoryFilter;
  final DateTimeRange? dateFilter;
  final List<Account> accounts;
  final List<Category> categories;
  final ValueChanged<TransactionType?> onTypeChanged;
  final ValueChanged<String?> onAccountChanged;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<DateTimeRange?> onDateChanged;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceLg,
        vertical: AppDimensions.spaceSm,
      ),
      child: Wrap(
        spacing: AppDimensions.spaceSm,
        runSpacing: AppDimensions.spaceSm,
        children: [
          FilterChip(
            key: const ValueKey('filter-all'),
            label: Text(s.all),
            selected: typeFilter == null,
            onSelected: (v) => onTypeChanged(v ? null : TransactionType.income),
          ),
          for (final type in TransactionType.values)
            Padding(
              key: ValueKey('filter-type-${type.name}'),
              padding: const EdgeInsets.only(left: AppDimensions.spaceSm),
              child: FilterChip(
                label: Text(_labelForType(context, type)),
                selected: typeFilter == type,
                onSelected: (v) => onTypeChanged(v ? type : null),
              ),
            ),
          FilterChip(
            key: const ValueKey('filter-account-label'),
            label: Text(s.account),
            selected: accountFilter != null,
            onSelected: (_) => onAccountChanged(accountFilter),
          ),
          for (final a in accounts)
            Padding(
              key: ValueKey('filter-account-${a.id}'),
              padding: const EdgeInsets.only(left: AppDimensions.spaceSm),
              child: FilterChip(
                label: Text(a.name),
                selected: accountFilter == a.id,
                onSelected: (v) => onAccountChanged(v ? a.id : null),
              ),
            ),
          FilterChip(
            key: const ValueKey('filter-category-label'),
            label: Text(s.category),
            selected: categoryFilter != null,
            onSelected: (_) => onCategoryChanged(categoryFilter),
          ),
          for (final c in categories)
            Padding(
              key: ValueKey('filter-category-${c.id}'),
              padding: const EdgeInsets.only(left: AppDimensions.spaceSm),
              child: FilterChip(
                label: Text(s.localizedCategoryName(c.id, c.name)),
                selected: categoryFilter == c.id,
                onSelected: (v) => onCategoryChanged(v ? c.id : null),
              ),
            ),
          FilterChip(
            key: const ValueKey('filter-date'),
            label: Text(s.date),
            selected: dateFilter != null,
            onSelected: (_) => _pickDateRange(context, onDateChanged),
          ),
        ],
      ),
    );
  }

  String _labelForType(BuildContext context, TransactionType type) {
    final s = AppLocalizations.of(context);
    return switch (type) {
      TransactionType.income => s.addIncome,
      TransactionType.expense => s.addExpense,
      TransactionType.transfer => s.transfer,
      TransactionType.borrowing => s.borrowing,
      TransactionType.repayment => s.repayment,
      TransactionType.fee => s.fee,
    };
  }

  Future<void> _pickDateRange(
    BuildContext context,
    ValueChanged<DateTimeRange?> onChanged,
  ) async {
    final now = DateTime.now();
    final result = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(
        start: dateFilter?.start ?? now,
        end: dateFilter?.end ?? now,
      ),
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
    );
    onChanged(result);
  }
}

class _TypeIcon extends StatelessWidget {
  const _TypeIcon({required this.type});
  final TransactionType type;

  @override
  Widget build(BuildContext context) {
    final icon = switch (type) {
      TransactionType.income => Icons.north_east,
      TransactionType.expense => Icons.south_east,
      TransactionType.transfer => Icons.swap_horiz,
      TransactionType.borrowing => Icons.handshake_outlined,
      TransactionType.repayment => Icons.payments_outlined,
      TransactionType.fee => Icons.receipt_long_outlined,
    };
    return CircleAvatar(
      radius: 18,
      child: Icon(icon, size: AppDimensions.iconSm),
    );
  }
}

/// Owns the notes controller for the edit sheet so disposal happens with the
/// route's State, after any close animation has finished.
class _NotesEditorSheet extends StatefulWidget {
  const _NotesEditorSheet({required this.initialNotes});

  final String initialNotes;

  @override
  State<_NotesEditorSheet> createState() => _NotesEditorSheetState();
}

class _NotesEditorSheetState extends State<_NotesEditorSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialNotes,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppDimensions.spaceLg,
          right: AppDimensions.spaceLg,
          bottom:
              MediaQuery.of(context).viewInsets.bottom + AppDimensions.spaceLg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.notes, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppDimensions.spaceSm),
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: s.notes,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spaceLg),
            Row(
              children: [
                QrshSecondaryButton(
                  label: s.close,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: AppDimensions.spaceSm),
                QrshPrimaryButton(
                  label: s.save,
                  onPressed: () =>
                      Navigator.of(context).pop(_controller.text.trim()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
