import 'package:material_ui/material_ui.dart';

import '../../../core/design_tokens/design_tokens.dart';
import '../../../core/localization/app_finance_format.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/app_strings.dart';
import '../../../shared/widgets/qrsh_widgets.dart';
import '../../finance/domain/entities/money.dart';
import '../../finance/domain/ledger/installment_plan.dart';

/// Two offers, compared on what they actually cost.
///
/// The comparison is on the effective annual rate and the total cost, never on
/// the advertised rate, because the advertised rate is charged on a principal
/// that is not outstanding for the whole term.
class InstallmentPage extends StatefulWidget {
  const InstallmentPage({super.key});

  @override
  State<InstallmentPage> createState() => _InstallmentPageState();
}

class _InstallmentPageState extends State<InstallmentPage> {
  InstallmentCost? _costA;
  InstallmentCost? _costB;

  /// The verdict, computed from both offers rather than asserted: the cheaper
  /// one is whichever has the lower effective annual rate, and the difference
  /// is stated in points and in money over the term.
  Widget? _verdict(AppStrings s, ThemeData theme) {
    final a = _costA;
    final b = _costB;
    if (a == null || b == null) return null;
    final difference = (a.effectiveAnnualPercent - b.effectiveAnnualPercent)
        .abs();
    if (difference < 0.5) {
      return Text(s.sameCost, style: theme.textTheme.bodyMedium);
    }
    final cheaperA = a.effectiveAnnualPercent < b.effectiveAnnualPercent;
    final cheaper = cheaperA ? a : b;
    final dearer = cheaperA ? b : a;
    final saving = dearer.totalPaidMinorUnits - cheaper.totalPaidMinorUnits;
    return Text(
      s.verdictCheaper(
        cheaperA ? s.installmentOfferA : s.installmentOfferB,
        difference.toStringAsFixed(1),
        AppFinanceFormat.money(
          Money(saving, Currency.egp),
          locale: s.locale,
          symbol: s.currency,
        ),
      ),
      key: const ValueKey('installment-verdict'),
      style: theme.textTheme.bodyMedium,
    );
  }

  /// The number that decides it, first and largest: the effective annual rate
  /// of the cheaper offer, with the sentence that explains it underneath.
  ///
  /// The two offer cards are the working; this is the answer. A screen that
  /// makes the reader add up two sets of small rows to find the verdict has
  /// put the explanation above the number.
  Widget? _hero(AppStrings s, ThemeData theme) {
    final a = _costA;
    final b = _costB;
    if (a == null || b == null) return null;
    final difference = (a.effectiveAnnualPercent - b.effectiveAnnualPercent)
        .abs();
    final cheaperA = a.effectiveAnnualPercent <= b.effectiveAnnualPercent;
    final cheaper = cheaperA ? a : b;
    return QrshCard(
      key: const ValueKey('installment-hero'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            difference < 0.5 ? s.sameCost : s.cheaperOffer,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceXs),
          Text(
            '${cheaper.effectiveAnnualPercent.toStringAsFixed(1)}%',
            key: const ValueKey('installment-hero-rate'),
            style: AppTypography.number(
              size: 32,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceXs),
          Text(
            s.effectiveAnnualRate,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (difference >= 0.5) ...[
            const SizedBox(height: AppDimensions.spaceSm),
            _verdict(s, theme) ?? const SizedBox.shrink(),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.installmentTitle)),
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
                  Text(
                    s.installmentSubtitle,
                    style: theme.textTheme.bodyMedium,
                  ),
                  if (_hero(s, theme) case final hero?) ...[
                    const SizedBox(height: AppDimensions.spaceLg),
                    hero,
                  ],
                  const SizedBox(height: AppDimensions.spaceLg),
                  _OfferCard(
                    key: const ValueKey('offer-a'),
                    title: s.installmentOfferA,
                    strings: s,
                    onCost: (cost) => setState(() => _costA = cost),
                  ),
                  const SizedBox(height: AppDimensions.spaceMd),
                  _OfferCard(
                    key: const ValueKey('offer-b'),
                    title: s.installmentOfferB,
                    strings: s,
                    onCost: (cost) => setState(() => _costB = cost),
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),
                  Text(
                    s.installmentDisclaimer,
                    key: const ValueKey('installment-disclaimer'),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OfferCard extends StatefulWidget {
  const _OfferCard({
    super.key,
    required this.title,
    required this.strings,
    required this.onCost,
  });

  final String title;
  final AppStrings strings;
  final ValueChanged<InstallmentCost?> onCost;

  @override
  State<_OfferCard> createState() => _OfferCardState();
}

class _OfferCardState extends State<_OfferCard> {
  final TextEditingController _principal = TextEditingController(text: '12000');
  final TextEditingController _term = TextEditingController(text: '12');
  final TextEditingController _rate = TextEditingController(text: '10');
  final TextEditingController _fee = TextEditingController(text: '0');
  RateType _type = RateType.flat;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.onCost(_cost));
  }

  void _recalculate() {
    setState(() {});
    widget.onCost(_cost);
  }

  @override
  void dispose() {
    _principal.dispose();
    _term.dispose();
    _rate.dispose();
    _fee.dispose();
    super.dispose();
  }

  InstallmentCost? get _cost {
    final principal = AppFinanceFormat.parseMinorUnits(_principal.text);
    final term = int.tryParse(_term.text.trim());
    final rate = double.tryParse(_rate.text.trim().replaceAll(',', '.'));
    final fee = AppFinanceFormat.parseMinorUnits(_fee.text) ?? 0;
    if (principal == null || term == null || rate == null) return null;
    return InstallmentCost.of(
      InstallmentPlan(
        principalMinorUnits: principal,
        termPeriods: term,
        frequency: PaymentFrequency.monthly,
        rateType: _type,
        annualRate: rate / 100,
        feeMinorUnits: fee,
      ),
    );
  }

  String _money(int minorUnits, AppStrings s) => AppFinanceFormat.money(
    Money(minorUnits, Currency.egp),
    locale: s.locale,
    symbol: s.currency,
  );

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final theme = Theme.of(context);
    final cost = _cost;
    return QrshCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.title, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppDimensions.spaceMd),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: ValueKey('${widget.title}-principal'),
                  controller: _principal,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => _recalculate(),
                  decoration: InputDecoration(labelText: s.principal),
                ),
              ),
              const SizedBox(width: AppDimensions.spaceSm),
              Expanded(
                child: TextField(
                  key: ValueKey('${widget.title}-term'),
                  controller: _term,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => _recalculate(),
                  decoration: InputDecoration(labelText: s.termMonths),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceSm),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: ValueKey('${widget.title}-rate'),
                  controller: _rate,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => _recalculate(),
                  decoration: InputDecoration(labelText: s.annualRate),
                ),
              ),
              const SizedBox(width: AppDimensions.spaceSm),
              Expanded(
                child: TextField(
                  key: ValueKey('${widget.title}-fee'),
                  controller: _fee,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => _recalculate(),
                  decoration: InputDecoration(labelText: s.installmentFee),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceSm),
          Wrap(
            spacing: AppDimensions.spaceSm,
            children: [
              for (final type in [RateType.flat, RateType.declining])
                ChoiceChip(
                  key: ValueKey('${widget.title}-type-${type.name}'),
                  label: Text(
                    type == RateType.flat ? s.flatRate : s.decliningRate,
                  ),
                  selected: _type == type,
                  onSelected: (_) {
                    setState(() => _type = type);
                    widget.onCost(_cost);
                  },
                ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceMd),
          if (cost == null)
            Text(
              s.installmentDisclaimer,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else ...[
            _ResultRow(
              label: s.installmentAmount,
              value: _money(cost.installmentMinorUnits, s),
            ),
            _ResultRow(
              label: s.totalPaid,
              value: _money(cost.totalPaidMinorUnits, s),
            ),
            _ResultRow(
              label: s.costAbovePrincipal,
              value: _money(cost.costAbovePrincipalMinorUnits, s),
            ),
            _ResultRow(
              label: s.effectiveAnnualRate,
              value: '${cost.effectiveAnnualPercent.toStringAsFixed(1)}%',
              key: ValueKey('${widget.title}-effective-rate'),
              emphasis: true,
            ),
          ],
        ],
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    super.key,
    required this.label,
    required this.value,
    this.emphasis = false,
  });

  final String label;
  final String value;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.spaceXs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: emphasis
                  ? theme.textTheme.titleMedium
                  : theme.textTheme.bodyMedium,
            ),
          ),
          Text(
            value,
            style: AppTypography.number(
              size: emphasis ? 20 : 14,
              color: emphasis
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
