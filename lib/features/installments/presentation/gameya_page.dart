import 'package:material_ui/material_ui.dart';

import '../../../core/design_tokens/design_tokens.dart';
import '../../../core/localization/app_finance_format.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/app_strings.dart';
import '../../finance/domain/entities/money.dart';
import '../../../shared/widgets/qrsh_widgets.dart';
import '../../finance/domain/ledger/gameya.dart';

/// What each seat in a rotating savings cycle costs.
///
/// The seat is not neutral: an early seat borrows from the members after it and
/// a late seat lends to the members before it, and the fee's timing is what
/// decides which is dearer. Nothing here assumes which one wins.
class GameyaPage extends StatefulWidget {
  const GameyaPage({super.key});

  @override
  State<GameyaPage> createState() => _GameyaPageState();
}

class _GameyaPageState extends State<GameyaPage> {
  /// The seat the user is asking about. The whole table is still shown: the
  /// point of the screen is that the seat decides the cost, but a comparison
  /// needs an answer at the top, not only four rows to read.
  int _seat = 1;

  /// The three facts a member of a company-run gam'eya actually knows: the
  /// pot, what they pay every month, and the fee. The number of members is not
  /// one of them; it is derived.
  final TextEditingController _pot = TextEditingController(text: '6000');
  final TextEditingController _installment = TextEditingController(
    text: '1000',
  );
  final TextEditingController _fee = TextEditingController(text: '600');

  @override
  void dispose() {
    _pot.dispose();
    _installment.dispose();
    _fee.dispose();
    super.dispose();
  }

  Gameya? get _gameya {
    final pot = AppFinanceFormat.parseMinorUnits(_pot.text);
    final installment = AppFinanceFormat.parseMinorUnits(_installment.text);
    final fee = AppFinanceFormat.parseMinorUnits(_fee.text) ?? 0;
    if (pot == null || installment == null || installment <= 0) return null;
    final gameya = Gameya.fromPot(
      potMinorUnits: pot,
      installmentMinorUnits: installment,
      feeTotalMinorUnits: fee,
    );
    // A group of one is not a gam'eya: the pot has to cover at least two
    // instalments for anyone to be paying into anyone else's turn.
    if (gameya.memberCount < 2) return null;
    return gameya;
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final gameya = _gameya;
    final positions = gameya?.positions ?? const [];
    final missing = gameya == null ? 0 : gameya.memberCount - positions.length;

    return Scaffold(
      appBar: AppBar(title: Text(s.gameyaTitle)),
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
                  Text(s.gameyaSubtitle, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: AppDimensions.spaceLg),
                  QrshCard(
                    child: Column(
                      children: [
                        TextField(
                          key: const ValueKey('gameya-pot'),
                          controller: _pot,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: s.gameyaPot,
                            suffixText: s.currency,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spaceSm),
                        TextField(
                          key: const ValueKey('gameya-installment'),
                          controller: _installment,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: s.gameyaInstallment,
                            suffixText: s.currency,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spaceSm),
                        TextField(
                          key: const ValueKey('gameya-fee'),
                          controller: _fee,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: s.gameyaFee,
                            suffixText: s.currency,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (gameya != null) ...[
                    const SizedBox(height: AppDimensions.spaceSm),
                    Text(
                      s.gameyaDerivedMembers(gameya.memberCount),
                      key: const ValueKey('gameya-derived-members'),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (!gameya.isExact) ...[
                      const SizedBox(height: AppDimensions.spaceXs),
                      Text(
                        s.gameyaUnevenPot(
                          AppFinanceFormat.money(
                            Money(gameya.remainderMinorUnits, Currency.egp),
                            locale: s.locale,
                            symbol: s.currency,
                          ),
                        ),
                        key: const ValueKey('gameya-uneven'),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                  if (positions.isNotEmpty) ...[
                    const SizedBox(height: AppDimensions.spaceLg),
                    Text(s.gameyaYourSeat, style: theme.textTheme.titleSmall),
                    const SizedBox(height: AppDimensions.spaceSm),
                    Wrap(
                      spacing: AppDimensions.spaceSm,
                      runSpacing: AppDimensions.spaceSm,
                      children: [
                        for (final entry in positions)
                          QrshChip(
                            key: ValueKey('gameya-seat-${entry.position}'),
                            label: '${s.gameyaSeatLabel} ${entry.position}',
                            selected: _seat == entry.position,
                            onTap: () => setState(() => _seat = entry.position),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.spaceMd),
                    _SeatHero(
                      rate: positions
                          .firstWhere(
                            (p) => p.position == _seat,
                            orElse: () => positions.first,
                          )
                          .annualRate,
                      strings: s,
                    ),
                  ],
                  const SizedBox(height: AppDimensions.spaceLg),
                  Text(
                    s.gameyaBorrowerLender,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceMd),
                  if (positions.isNotEmpty)
                    QrshCard(
                      key: const ValueKey('gameya-positions'),
                      child: Column(
                        children: [
                          for (final entry in positions)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppDimensions.spaceXs,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${s.gameyaPosition} ${entry.position}',
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ),
                                  Text(
                                    '${(entry.annualRate * 100).toStringAsFixed(1)}%',
                                    key: ValueKey(
                                      'gameya-rate-${entry.position}',
                                    ),
                                    style: AppTypography.number(
                                      size: 16,
                                      color: entry.annualRate >= 0
                                          ? theme.colorScheme.error
                                          : theme.colorScheme.tertiary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (missing > 0) ...[
                    const SizedBox(height: AppDimensions.spaceSm),
                    Text(
                      s.gameyaNoRate,
                      key: const ValueKey('gameya-missing-rates'),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppDimensions.spaceLg),
                  Text(
                    s.gameyaDisclaimer,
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

/// The chosen seat's annual rate, stated once and large, with the sentence
/// that says what the number means directly beneath it.
class _SeatHero extends StatelessWidget {
  const _SeatHero({required this.rate, required this.strings});

  final double rate;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final costs = rate >= 0;
    return QrshCard(
      key: const ValueKey('gameya-hero'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            costs ? strings.gameyaSeatCost : strings.gameyaSeatGain,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceXs),
          Text(
            '${(rate.abs() * 100).toStringAsFixed(1)}%',
            key: const ValueKey('gameya-hero-rate'),
            style: AppTypography.number(
              size: 32,
              color: costs
                  ? theme.colorScheme.error
                  : theme.colorScheme.tertiary,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceXs),
          Text(
            strings.effectiveAnnualRate,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
