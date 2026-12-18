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
import '../../finance/domain/entities/asset.dart';
import '../../finance/domain/entities/asset_contribution.dart';
import '../../finance/domain/entities/money.dart';
import '../../finance/domain/entities/net_worth_snapshot.dart';
import '../../finance/domain/ledger/asset_growth.dart';
import '../../finance/domain/ledger/net_worth_change.dart';
import '../../finance/domain/ledger/net_worth_trend.dart';
import '../../finance/finance_service.dart';
import '../../../app/providers.dart';
import '../../../core/routing/qrsh_page_route.dart';
import '../../finance/presentation/finance_figures.dart';
import '../../installments/presentation/gameya_page.dart';
import '../../installments/presentation/installment_page.dart';

class WealthPage extends ConsumerStatefulWidget {
  const WealthPage({super.key});

  @override
  ConsumerState<WealthPage> createState() => _WealthPageState();
}

class _WealthPageState extends ConsumerState<WealthPage> {
  FinanceService? get _finance => ref.watch(financeProvider);
  AppSettingsController get _settings => ref.watch(settingsProvider);

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final showDemo = _settings.demoData;
    final finance = _finance;
    final loading = finance?.isLoading ?? false;
    final summary = finance?.summary;
    final activeAssets = finance?.activeAssets ?? const <Asset>[];
    final archivedAssets =
        finance?.assets
            .where((asset) => asset.archived)
            .toList(growable: false) ??
        const <Asset>[];
    final valuations = finance?.valuations ?? const <AssetValuation>[];
    final snapshots = finance?.netWorthSnapshots ?? const <NetWorthSnapshot>[];
    // The same figures, from the same place, as every other screen shows.
    final growth = AssetGrowth.of(
      assets: activeAssets,
      valuations: valuations,
      contributions: finance?.contributions ?? const <AssetContribution>[],
    );
    final monthChange = NetWorthChange.of(snapshots);
    final figures = resolveFinanceFigures(
      demoData: _settings.demoData,
      finance: finance,
      strings: s,
    );

    return Scaffold(
      appBar: AppBar(title: Text(s.wealthTitle)),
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
                  AnimatedFigure(
                    s.wealthSubtitle,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),
                  QrshCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.netWorth,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        const SizedBox(height: AppDimensions.spaceXs),
                        AnimatedFigure(
                          loading
                              ? s.hidden
                              : figures.hasBasis || figures.isDemo
                              ? figures.value(FigureKeys.netWorth)
                              : s.nothingRecordedYet,
                          key: netWorthValueKey,
                          style: AppTypography.number(
                            size: 40,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spaceSm),
                        if (monthChange.hasMonth)
                          Row(
                            key: const ValueKey('net-worth-month-change'),
                            children: [
                              Icon(
                                monthChange.change.amount >= 0
                                    ? Icons.arrow_upward
                                    : Icons.arrow_downward,
                                size: AppDimensions.iconSm,
                                color: monthChange.change.amount >= 0
                                    ? Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant
                                    : Theme.of(context).colorScheme.error,
                              ),
                              const SizedBox(width: AppDimensions.spaceXs),
                              Flexible(
                                child: Text(
                                  '${s.changeThisMonth}: '
                                  '${monthChange.change.amount >= 0 ? s.growthGrowing : s.growthDown} '
                                  '${AppFinanceFormat.money(monthChange.change.abs(), locale: s.locale, symbol: s.currency)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium,
                                ),
                              ),
                            ],
                          )
                        else
                          Text(
                            s.noMonthHistory,
                            key: const ValueKey('net-worth-no-month-change'),
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        if (figures.hasBasis || figures.isDemo) ...[
                          const SizedBox(height: AppDimensions.spaceSm),
                          Row(
                            children: [
                              Expanded(
                                child: FinancialIndicator(
                                  label: s.totalAssets,
                                  value: loading
                                      ? s.hidden
                                      : AppFinanceFormat.money(
                                          summary?.totalAssets ??
                                              const Money(0, Currency.egp),
                                          locale: s.locale,
                                          symbol: s.currency,
                                        ),
                                  hidden: false,
                                  tone: FinancialTone.positive,
                                  compact: true,
                                ),
                              ),
                              const SizedBox(width: AppDimensions.spaceMd),
                              Expanded(
                                child: FinancialIndicator(
                                  label: s.liabilities,
                                  value: loading
                                      ? s.hidden
                                      : AppFinanceFormat.money(
                                          summary?.totalLiabilities ??
                                              const Money(0, Currency.egp),
                                          locale: s.locale,
                                          symbol: s.currency,
                                        ),
                                  hidden: false,
                                  tone: FinancialTone.negative,
                                  compact: true,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),
                  SectionHeader(title: s.growthTitle),
                  QrshCard(
                    key: const ValueKey('growth-card'),
                    child: growth.hasBasis
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: FinancialIndicator(
                                      label: s.growthPutIn,
                                      value: AppFinanceFormat.money(
                                        growth.contributed,
                                        locale: s.locale,
                                        symbol: s.currency,
                                      ),
                                      hidden: false,
                                      tone: FinancialTone.neutral,
                                      compact: true,
                                    ),
                                  ),
                                  const SizedBox(width: AppDimensions.spaceMd),
                                  Expanded(
                                    child: FinancialIndicator(
                                      label: s.growthWorthNow,
                                      value: AppFinanceFormat.money(
                                        growth.currentValue,
                                        locale: s.locale,
                                        symbol: s.currency,
                                      ),
                                      hidden: false,
                                      tone: FinancialTone.neutral,
                                      compact: true,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppDimensions.spaceSm),
                              Text(
                                growth.direction == AssetGrowthDirection.flat
                                    ? s.growthFlat
                                    : '${growth.direction == AssetGrowthDirection.up ? s.growthGrowing : s.growthDown} '
                                          '${AppFinanceFormat.money(growth.difference.abs(), locale: s.locale, symbol: s.currency)}',
                                key: const ValueKey('growth-direction'),
                                style: AppTypography.number(
                                  size: 20,
                                  color:
                                      growth.direction ==
                                          AssetGrowthDirection.down
                                      ? Theme.of(context).colorScheme.error
                                      : Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                            ],
                          )
                        : Text(
                            s.growthNoBasis,
                            key: const ValueKey('growth-no-basis'),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),
                  SectionHeader(
                    title: s.assetHoldings,
                    actionLabel: finance == null ? null : s.addAsset,
                    onAction: finance == null ? null : () => _showAssetDialog(),
                  ),
                  if (finance != null && activeAssets.isEmpty)
                    QrshCard(
                      child: QrshEmptyState(
                        icon: Icons.diamond_outlined,
                        title: s.noAssets,
                        message: s.wealthSubtitle,
                      ),
                    )
                  else if (finance != null)
                    QrshCard(
                      child: Column(
                        children: activeAssets
                            .map(
                              (asset) => _assetTile(
                                asset: asset,
                                currentValue: AssetLedger.currentValue(
                                  asset,
                                  valuations,
                                ),
                                lastUpdated: _lastValuationOf(
                                  asset.id,
                                  valuations,
                                ),
                                s: s,
                              ),
                            )
                            .toList(),
                      ),
                    )
                  else
                    QrshCard(
                      child: Column(
                        children: [
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.account_balance_wallet_outlined,
                            ),
                            title: Text(s.totalAssets),
                            subtitle: Text(
                              AppFinanceFormat.money(
                                summary?.totalAssets ??
                                    const Money(0, Currency.egp),
                                locale: s.locale,
                                symbol: s.currency,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (finance != null && archivedAssets.isNotEmpty) ...[
                    const SizedBox(height: AppDimensions.spaceLg),
                    SectionHeader(title: s.archivedAssets),
                    QrshCard(
                      child: Column(
                        children: archivedAssets
                            .map(
                              (asset) => _assetTile(
                                asset: asset,
                                currentValue: AssetLedger.currentValue(
                                  asset,
                                  valuations,
                                ),
                                s: s,
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppDimensions.spaceLg),
                  SectionHeader(title: s.trend),
                  _TrendCard(snapshots: snapshots, strings: s),
                  const SizedBox(height: AppDimensions.spaceLg),
                  SectionHeader(title: s.owedNow),
                  Builder(
                    builder: (context) {
                      final owed = summary?.totalLiabilities.amount ?? 0;
                      final coming = summary?.totalCommitments.amount ?? 0;
                      final hasCredit = summary?.hasCreditLimit ?? false;
                      if (owed == 0 && coming == 0 && !hasCredit) {
                        // Nothing owed, nothing coming, no credit: the empty
                        // state rather than three rows of 0.00.
                        return QrshCard(
                          child: QrshEmptyState(
                            icon: Icons.verified_outlined,
                            title: s.noLiabilities,
                            message: s.noLiabilitiesBody,
                          ),
                        );
                      }
                      return QrshCard(
                        key: const ValueKey('wealth-liability-split'),
                        child: Column(
                          children: [
                            if (owed > 0)
                              _AmountRow(
                                icon: Icons.handshake_outlined,
                                label: s.owedNow,
                                value: summary?.totalLiabilities,
                                currency: s.currency,
                                locale: s.locale,
                                tone: Theme.of(context).colorScheme.error,
                              ),
                            if (owed > 0 && (coming > 0 || hasCredit))
                              const Divider(),
                            if (coming > 0)
                              _AmountRow(
                                icon: Icons.event_outlined,
                                label: s.commitmentsComing,
                                hint: s.commitmentsHint,
                                value: summary?.totalCommitments,
                                currency: s.currency,
                                locale: s.locale,
                                tone: Theme.of(context).colorScheme.onSurface,
                              ),
                            if (coming > 0 && hasCredit) const Divider(),
                            if (hasCredit)
                              _AmountRow(
                                key: const ValueKey('wealth-available-credit'),
                                icon: Icons.credit_card_outlined,
                                label: s.creditAvailable,
                                hint: s.creditNotDebt,
                                value: summary?.creditAvailable,
                                currency: s.currency,
                                locale: s.locale,
                                tone: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppDimensions.spaceMd),
                  QrshCard(
                    child: ListTile(
                      key: const ValueKey('compare-installments'),
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.compare_arrows_outlined),
                      title: Text(s.installmentTitle),
                      subtitle: Text(s.installmentSubtitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => QrshPageRoute.push<void>(
                        context,
                        const InstallmentPage(),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceSm),
                  QrshCard(
                    child: ListTile(
                      key: const ValueKey('open-gameya'),
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.groups_outlined),
                      title: Text(s.gameyaTitle),
                      subtitle: Text(s.gameyaSubtitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () =>
                          QrshPageRoute.push<void>(context, const GameyaPage()),
                    ),
                  ),
                  if (showDemo) ...[
                    const SizedBox(height: AppDimensions.spaceLg),
                    SectionHeader(title: s.goals),
                    QrshCard(
                      child: Column(
                        children: DemoFinanceData.goals(s)
                            .map(
                              (g) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.flag_outlined),
                                title: Text(g.name),
                                subtitle: Text(g.detail),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// When this asset was last valued, from the valuation history, falling back
  /// to the asset's own update time. Null means nothing has ever been recorded
  /// since it was added, and the row then says nothing rather than a date it
  /// does not have.
  DateTime? _lastValuationOf(String assetId, List<AssetValuation> valuations) {
    DateTime? latest;
    for (final valuation in valuations) {
      if (valuation.assetId != assetId) continue;
      if (latest == null || valuation.valuedAt.isAfter(latest)) {
        latest = valuation.valuedAt;
      }
    }
    return latest;
  }

  Widget _assetTile({
    required Asset asset,
    required Money currentValue,
    required AppStrings s,
    DateTime? lastUpdated,
  }) {
    final theme = Theme.of(context);
    final quantity = AppFinanceFormat.scaled(
      asset.quantityScaled,
      decimalDigits: Asset.quantityDecimalDigits,
      locale: s.locale,
    );
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        asset.archived ? Icons.archive_outlined : Icons.diamond_outlined,
      ),
      title: Text(asset.name),
      subtitle: Text(
        '${s.assetTypeLabel(asset.type)} · $quantity ${asset.unit}'
        '\n${s.purchaseCost}: '
        '${AppFinanceFormat.money(asset.purchaseCost, locale: s.locale, symbol: s.currency)}'
        '${lastUpdated == null ? '' : '\n${s.lastUpdated}: ${AppFinanceFormat.date(lastUpdated, locale: s.locale)}'}',
      ),
      isThreeLine: true,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(s.currentValue, style: theme.textTheme.labelSmall),
              Text(
                AppFinanceFormat.money(
                  currentValue,
                  locale: s.locale,
                  symbol: s.currency,
                ),
                style: AppTypography.number(
                  size: 14,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
          PopupMenuButton<_AssetAction>(
            key: ValueKey('asset-menu-${asset.id}'),
            padding: EdgeInsets.zero,
            iconSize: AppDimensions.iconSm,
            tooltip: asset.name,
            onSelected: (action) => _onAssetAction(asset, action),
            itemBuilder: (context) => [
              PopupMenuItem(value: _AssetAction.edit, child: Text(s.editAsset)),
              PopupMenuItem(
                value: _AssetAction.valuation,
                child: Text(s.recordValuation),
              ),
              PopupMenuItem(
                value: _AssetAction.contribution,
                child: Text(s.recordContribution),
              ),
              PopupMenuItem(
                value: _AssetAction.history,
                child: Text(s.assetValuations),
              ),
              PopupMenuItem(
                value: _AssetAction.toggleArchive,
                child: Text(asset.archived ? s.unarchiveAsset : s.archiveAsset),
              ),
              PopupMenuItem(
                value: _AssetAction.delete,
                child: Text(s.deleteAsset),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _onAssetAction(Asset asset, _AssetAction action) async {
    switch (action) {
      case _AssetAction.edit:
        await _showAssetDialog(asset: asset);
      case _AssetAction.valuation:
        await _showValuationDialog(asset);
      case _AssetAction.contribution:
        await _showContributionDialog(asset);
      case _AssetAction.history:
        await _showHistoryDialog(asset);
      case _AssetAction.toggleArchive:
        await _toggleArchive(asset);
      case _AssetAction.delete:
        await _deleteAsset(asset);
    }
  }

  Future<void> _showAssetDialog({Asset? asset}) async {
    final finance = _finance;
    if (finance == null) return;
    final s = AppLocalizations.of(context);
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => _AssetFormDialog(finance: finance, asset: asset),
    );
    if (saved == true && mounted) {
      _snack(context, asset == null ? s.assetCreated : s.assetUpdated);
    }
  }

  Future<void> _showValuationDialog(Asset asset) async {
    final finance = _finance;
    if (finance == null) return;
    final s = AppLocalizations.of(context);
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => _ValuationDialog(finance: finance, asset: asset),
    );
    if (saved == true && mounted) _snack(context, s.valuationSaved);
  }

  Future<void> _showContributionDialog(Asset asset) async {
    final finance = _finance;
    if (finance == null) return;
    final s = AppLocalizations.of(context);
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => _ContributionDialog(finance: finance, asset: asset),
    );
    if (saved == true && mounted) _snack(context, s.contributionSaved);
  }

  Future<void> _showHistoryDialog(Asset asset) async {
    final finance = _finance;
    if (finance == null) return;
    final s = AppLocalizations.of(context);
    final valuations = finance.valuationsForAsset(asset.id);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${s.assetValuations} · ${asset.name}'),
        content: SizedBox(
          width: 320,
          child: valuations.isEmpty
              ? Text(s.noValuations)
              : SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: valuations
                        .map(
                          (valuation) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              AppFinanceFormat.money(
                                valuation.value,
                                locale: s.locale,
                                symbol: s.currency,
                              ),
                            ),
                            subtitle: Text(
                              AppFinanceFormat.date(
                                valuation.valuedAt,
                                locale: s.locale,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.close)),
        ],
      ),
    );
  }

  Future<void> _toggleArchive(Asset asset) async {
    final finance = _finance;
    if (finance == null) return;
    final s = AppLocalizations.of(context);
    await finance.archiveAsset(asset.id, archived: !asset.archived);
    if (!mounted) return;
    _snack(context, asset.archived ? s.assetUnarchived : s.assetArchived);
  }

  Future<void> _deleteAsset(Asset asset) async {
    final finance = _finance;
    if (finance == null) return;
    final s = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.deleteAssetConfirmation),
        content: Text(s.assetDeleteWarning),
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
    await finance.deleteAsset(asset.id);
    if (!mounted) return;
    _snack(context, s.assetDeleted);
  }

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _AssetFormDialog extends StatefulWidget {
  const _AssetFormDialog({required this.finance, this.asset});

  final FinanceService finance;
  final Asset? asset;

  @override
  State<_AssetFormDialog> createState() => _AssetFormDialogState();
}

class _AssetFormDialogState extends State<_AssetFormDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _quantityCtrl;
  late final TextEditingController _unitCtrl;
  late final TextEditingController _costCtrl;
  late final TextEditingController _notesCtrl;
  late AssetType _type;
  late DateTime _purchaseDate;
  String? _error;

  @override
  void initState() {
    super.initState();
    final asset = widget.asset;
    _nameCtrl = TextEditingController(text: asset?.name ?? '');
    _quantityCtrl = TextEditingController(
      text: asset == null
          ? ''
          : _plainScaled(asset.quantityScaled, Asset.quantityDecimalDigits),
    );
    _unitCtrl = TextEditingController(text: asset?.unit ?? '');
    _costCtrl = TextEditingController(
      text: asset == null ? '' : _plainScaled(asset.purchaseCost.amount, 2),
    );
    _notesCtrl = TextEditingController(text: asset?.notes ?? '');
    _type = asset?.type ?? AssetType.gold;
    _purchaseDate = asset?.purchaseDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _quantityCtrl.dispose();
    _unitCtrl.dispose();
    _costCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  /// A failure the user has to fix, shown in the dialog above its buttons.
  void _fail(String message) => setState(() => _error = message);

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _purchaseDate = picked);
    }
  }

  Future<void> _save() async {
    final s = AppLocalizations.of(context);
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      _fail(s.assetNameRequired);
      return;
    }
    final unit = _unitCtrl.text.trim();
    if (unit.isEmpty) {
      _fail(s.assetUnitRequired);
      return;
    }
    final quantity = AppFinanceFormat.parseScaled(
      _quantityCtrl.text,
      decimalDigits: Asset.quantityDecimalDigits,
    );
    if (quantity == null || quantity <= 0) {
      _fail(s.invalidAssetQuantity);
      return;
    }
    try {
      final asset = widget.asset;
      if (asset == null) {
        final cost = AppFinanceFormat.parseMinorUnits(_costCtrl.text);
        if (cost == null) {
          _fail(s.invalidPurchaseCost);
          return;
        }
        await widget.finance.createAsset(
          name: name,
          type: _type,
          quantityScaled: quantity,
          unit: unit,
          purchaseCost: Money(cost, Currency.egp),
          purchaseDate: _purchaseDate,
          notes: _notesCtrl.text,
        );
      } else {
        await widget.finance.updateAsset(
          id: asset.id,
          name: name,
          type: _type,
          quantityScaled: quantity,
          unit: unit,
          notes: _notesCtrl.text,
        );
      }
      if (mounted) Navigator.pop(context, true);
    } on ArgumentError catch (e) {
      if (mounted) _fail(e.message ?? s.operationFailed);
    } catch (_) {
      if (mounted) _fail(s.operationFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.asset == null ? s.addAsset : s.editAsset),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const ValueKey('asset-name-field'),
              controller: _nameCtrl,
              autofocus: true,
              textInputAction: TextInputAction.next,
              decoration: _decoration(s.assetName),
            ),
            const SizedBox(height: AppDimensions.spaceMd),
            Text(s.assetType, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: AppDimensions.spaceXs),
            Wrap(
              spacing: AppDimensions.spaceSm,
              runSpacing: AppDimensions.spaceSm,
              children: AssetType.values.map((value) {
                return ChoiceChip(
                  label: Text(s.assetTypeLabel(value)),
                  selected: _type == value,
                  onSelected: (_) => setState(() => _type = value),
                );
              }).toList(),
            ),
            const SizedBox(height: AppDimensions.spaceMd),
            TextField(
              key: const ValueKey('asset-quantity-field'),
              controller: _quantityCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.next,
              decoration: _decoration('${s.assetQuantity} (${s.assetUnit})'),
            ),
            const SizedBox(height: AppDimensions.spaceMd),
            TextField(
              key: const ValueKey('asset-unit-field'),
              controller: _unitCtrl,
              textInputAction: TextInputAction.next,
              decoration: _decoration(s.assetUnit),
            ),
            const SizedBox(height: AppDimensions.spaceMd),
            TextField(
              key: const ValueKey('asset-cost-field'),
              controller: _costCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.next,
              readOnly: widget.asset != null,
              decoration: _decoration(s.purchaseCost),
            ),
            const SizedBox(height: AppDimensions.spaceMd),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: _decoration(s.purchaseDate),
                child: Text(
                  AppFinanceFormat.date(_purchaseDate, locale: s.locale),
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spaceMd),
            TextField(
              controller: _notesCtrl,
              maxLines: 2,
              decoration: _decoration(s.notes),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppDimensions.spaceSm),
              QrshInlineError(
                key: const ValueKey('asset-form-error'),
                message: _error!,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(s.close),
        ),
        FilledButton(
          key: const ValueKey('asset-save-button'),
          onPressed: _save,
          child: Text(s.save),
        ),
      ],
    );
  }
}

class _ContributionDialog extends StatefulWidget {
  const _ContributionDialog({required this.finance, required this.asset});

  final FinanceService finance;
  final Asset asset;

  @override
  State<_ContributionDialog> createState() => _ContributionDialogState();
}

class _ContributionDialogState extends State<_ContributionDialog> {
  AppStrings get _s => AppLocalizations.of(context);
  final TextEditingController _amountCtrl = TextEditingController();
  final TextEditingController _notesCtrl = TextEditingController();
  DateTime _contributedAt = DateTime.now();
  String? _error;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _fail(String message) => setState(() => _error = message);

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _contributedAt,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) setState(() => _contributedAt = picked);
  }

  Future<void> _save() async {
    final s = _s;
    final minorUnits = AppFinanceFormat.parseMinorUnits(_amountCtrl.text);
    if (minorUnits == null || minorUnits <= 0) {
      _fail(s.invalidAmount);
      return;
    }
    setState(() => _error = null);
    try {
      await widget.finance.recordContribution(
        assetId: widget.asset.id,
        amount: Money(minorUnits, widget.asset.purchaseCost.currency),
        contributedAt: _contributedAt,
        note: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      );
      if (mounted) Navigator.pop(context, true);
    } on ArgumentError catch (e) {
      if (mounted) _fail(e.message ?? s.operationFailed);
    } catch (_) {
      if (mounted) _fail(s.operationFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _s;
    return AlertDialog(
      title: Text(s.recordContribution),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const ValueKey('contribution-amount-field'),
              controller: _amountCtrl,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.next,
              decoration: _decoration(s.amount),
            ),
            const SizedBox(height: AppDimensions.spaceMd),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: _decoration(s.date),
                child: Text(
                  AppFinanceFormat.date(_contributedAt, locale: s.locale),
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spaceMd),
            TextField(
              controller: _notesCtrl,
              maxLines: 2,
              decoration: _decoration(s.notes),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppDimensions.spaceSm),
              QrshInlineError(
                key: const ValueKey('contribution-form-error'),
                message: _error!,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(s.close),
        ),
        FilledButton(
          key: const ValueKey('contribution-save-button'),
          onPressed: _save,
          child: Text(s.save),
        ),
      ],
    );
  }
}

class _ValuationDialog extends StatefulWidget {
  const _ValuationDialog({required this.finance, required this.asset});

  final FinanceService finance;
  final Asset asset;

  @override
  State<_ValuationDialog> createState() => _ValuationDialogState();
}

class _ValuationDialogState extends State<_ValuationDialog> {
  final TextEditingController _valueCtrl = TextEditingController();
  final TextEditingController _notesCtrl = TextEditingController();
  DateTime _valuedAt = DateTime.now();
  String? _error;

  @override
  void dispose() {
    _valueCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _fail(String message) => setState(() => _error = message);

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _valuedAt,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _valuedAt = picked);
    }
  }

  Future<void> _save() async {
    final s = AppLocalizations.of(context);
    final value = AppFinanceFormat.parseMinorUnits(_valueCtrl.text);
    if (value == null) {
      _fail(s.invalidValuationValue);
      return;
    }
    try {
      await widget.finance.recordValuation(
        assetId: widget.asset.id,
        value: Money(value, widget.asset.currency),
        valuedAt: _valuedAt,
        notes: _notesCtrl.text,
      );
      if (mounted) Navigator.pop(context, true);
    } on ArgumentError catch (e) {
      if (mounted) _fail(e.message ?? s.operationFailed);
    } catch (_) {
      if (mounted) _fail(s.operationFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final latest = AssetLedger.latestValuation(
      widget.asset,
      widget.finance.valuationsForAsset(widget.asset.id),
    );
    return AlertDialog(
      title: Text(s.recordValuation),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (latest != null)
              Text(
                '${s.latestValuation}: '
                '${AppFinanceFormat.money(latest.value, locale: s.locale, symbol: s.currency)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            const SizedBox(height: AppDimensions.spaceMd),
            TextField(
              key: const ValueKey('valuation-value-field'),
              controller: _valueCtrl,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: _decoration(s.valuationValue),
            ),
            const SizedBox(height: AppDimensions.spaceMd),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: _decoration(s.valuationDate),
                child: Text(AppFinanceFormat.date(_valuedAt, locale: s.locale)),
              ),
            ),
            const SizedBox(height: AppDimensions.spaceMd),
            TextField(
              controller: _notesCtrl,
              maxLines: 2,
              decoration: _decoration(s.notes),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppDimensions.spaceSm),
              QrshInlineError(
                key: const ValueKey('valuation-form-error'),
                message: _error!,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(s.close),
        ),
        FilledButton(
          key: const ValueKey('valuation-save-button'),
          onPressed: _save,
          child: Text(s.save),
        ),
      ],
    );
  }
}

InputDecoration _decoration(String label) {
  return InputDecoration(
    labelText: label,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
    ),
  );
}

/// Renders a scaled integer as a plain input-friendly decimal string.
String _plainScaled(int value, int digits) {
  final text = value.toString().padLeft(digits + 1, '0');
  final whole = text.substring(0, text.length - digits);
  final fraction = text
      .substring(text.length - digits)
      .replaceFirst(RegExp(r'0+$'), '');
  return fraction.isEmpty ? whole : '$whole.$fraction';
}

enum _AssetAction {
  edit,
  valuation,
  contribution,
  history,
  toggleArchive,
  delete,
}

/// The trend line, drawn from stored rows only.
///
/// No axes, no gridlines, no smoothing: a plain polyline between the readings
/// that exist. If there are fewer than two readings the screen says so instead
/// of drawing a line over an assumption.
/// The trend card: a range, a line drawn from recorded readings only, the
/// change and the day it is measured from, and a caption that says how much
/// record the line is built on.
class _TrendCard extends StatefulWidget {
  const _TrendCard({required this.snapshots, required this.strings});

  final List<NetWorthSnapshot> snapshots;
  final AppStrings strings;

  @override
  State<_TrendCard> createState() => _TrendCardState();
}

class _TrendCardState extends State<_TrendCard> {
  TrendRange _range = TrendRange.month30;

  String _rangeLabel(AppStrings s, TrendRange range) => switch (range) {
    TrendRange.month30 => s.trendRange30,
    TrendRange.month90 => s.trendRange90,
    TrendRange.year1 => s.trendRangeYear,
    TrendRange.all => s.trendRangeAll,
  };

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final theme = Theme.of(context);
    final trend = NetWorthTrend.of(widget.snapshots, range: _range);
    final emptyMessage = switch (trend.emptyReason) {
      TrendEmptyReason.noReadings => s.trendNoReadings,
      TrendEmptyReason.oneReading => s.trendOneReading,
      null => null,
    };

    return QrshCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppDimensions.spaceSm,
            children: [
              for (final range in TrendRange.values)
                Builder(
                  builder: (context) {
                    // A range with nothing behind it is not selectable. Offering
                    // it and then drawing an empty box is how a chart lies about
                    // how much history exists.
                    final available = NetWorthTrend.of(
                      widget.snapshots,
                      range: range,
                    ).hasLine;
                    return ChoiceChip(
                      key: ValueKey('trend-range-${range.name}'),
                      label: Text(_rangeLabel(s, range)),
                      selected: _range == range,
                      onSelected: available
                          ? (_) => setState(() => _range = range)
                          : null,
                    );
                  },
                ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceMd),
          if (emptyMessage != null)
            Text(
              emptyMessage,
              key: const ValueKey('trend-empty'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else ...[
            SizedBox(
              height: 96,
              child: CustomPaint(
                key: const ValueKey('trend-line'),
                painter: _NetWorthTrendPainter(
                  points: trend.points,
                  segmentStarts: trend.segmentStarts,
                  line: theme.colorScheme.secondary,
                  fill: theme.colorScheme.secondary.withValues(alpha: 0.14),
                ),
                size: Size.infinite,
              ),
            ),
            const SizedBox(height: AppDimensions.spaceSm),
            Row(
              children: [
                Icon(
                  trend.change == 0
                      ? Icons.remove
                      : trend.change > 0
                      ? Icons.trending_up
                      : Icons.trending_down,
                  size: AppDimensions.iconSm,
                  color: trend.change == 0
                      ? theme.colorScheme.onSurfaceVariant
                      : trend.change > 0
                      ? theme.colorScheme.tertiary
                      : theme.colorScheme.error,
                ),
                const SizedBox(width: AppDimensions.spaceXs),
                Expanded(
                  child: Text(
                    s.trendSince(
                      AppFinanceFormat.money(
                        Money(trend.change.abs(), Currency.egp),
                        locale: s.locale,
                        symbol: s.currency,
                      ),
                      AppFinanceFormat.date(
                        trend.firstDay ?? DateTime.now(),
                        locale: s.locale,
                      ),
                    ),
                    key: const ValueKey('trend-change'),
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spaceXs),
            Text(
              s.trendCaption(trend.points.length, trend.daysCovered),
              key: const ValueKey('trend-caption'),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Draws the recorded readings, and stops at a gap rather than bridging it.
///
/// The x axis is time, not index: two readings a month apart are a month apart
/// on the line. A segment with one reading is a dot, because one reading is a
/// point and not a trend.
class _NetWorthTrendPainter extends CustomPainter {
  const _NetWorthTrendPainter({
    required this.points,
    required this.segmentStarts,
    required this.line,
    required this.fill,
  });

  final List<TrendPoint> points;
  final List<int> segmentStarts;
  final Color line;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final amounts = points.map((p) => p.amount).toList(growable: false);
    final min = amounts.reduce((a, b) => a < b ? a : b);
    final max = amounts.reduce((a, b) => a > b ? a : b);
    final span = (max - min) == 0 ? 1 : (max - min);
    final firstDay = points.first.day;
    final totalDays = points.last.day.difference(firstDay).inDays;
    final daySpan = totalDays == 0 ? 1 : totalDays;

    Offset offsetFor(TrendPoint point) {
      final days = point.day.difference(firstDay).inDays;
      return Offset(
        size.width * (days / daySpan),
        size.height - ((point.amount - min) / span) * size.height,
      );
    }

    final linePaint = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (var segment = 0; segment < segmentStarts.length; segment++) {
      final start = segmentStarts[segment];
      final end = segment + 1 < segmentStarts.length
          ? segmentStarts[segment + 1]
          : points.length;
      if (end - start < 2) {
        canvas.drawCircle(offsetFor(points[start]), 2.5, Paint()..color = line);
        continue;
      }
      final path = Path();
      for (var i = start; i < end; i++) {
        final offset = offsetFor(points[i]);
        if (i == start) {
          path.moveTo(offset.dx, offset.dy);
        } else {
          path.lineTo(offset.dx, offset.dy);
        }
      }
      // Only a segment that reaches the last reading is filled to the floor;
      // filling across a break would paint an area nobody measured.
      if (end == points.length) {
        final fillPath = Path.from(path)
          ..lineTo(offsetFor(points[end - 1]).dx, size.height)
          ..lineTo(offsetFor(points[start]).dx, size.height)
          ..close();
        canvas.drawPath(fillPath, Paint()..color = fill);
      }
      canvas.drawPath(path, linePaint);
    }
  }

  @override
  bool shouldRepaint(_NetWorthTrendPainter old) =>
      old.points != points ||
      old.segmentStarts != segmentStarts ||
      old.line != line ||
      old.fill != fill;
}

/// One labelled figure inside a card, with the words that say what it is.
class _AmountRow extends StatelessWidget {
  const _AmountRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.currency,
    required this.locale,
    required this.tone,
    this.hint,
  });

  final IconData icon;
  final String label;
  final String? hint;
  final Money? value;
  final String currency;
  final Locale locale;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, size: AppDimensions.iconSm),
      title: Text(label),
      subtitle: hint == null
          ? null
          : Text(
              hint!,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
      trailing: Text(
        AppFinanceFormat.money(
          value ?? const Money(0, Currency.egp),
          locale: locale,
          symbol: currency,
        ),
        style: AppTypography.number(size: 14, color: tone),
      ),
    );
  }
}
