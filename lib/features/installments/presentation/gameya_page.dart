import 'package:material_ui/material_ui.dart';

import '../../../core/design_tokens/design_tokens.dart';
import '../../../core/localization/app_finance_format.dart';
import '../../../core/localization/app_localizations.dart';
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
  final TextEditingController _contribution = TextEditingController(
    text: '1000',
  );
  final TextEditingController _members = TextEditingController(text: '6');
  final TextEditingController _fee = TextEditingController(text: '600');

  @override
  void dispose() {
    _contribution.dispose();
    _members.dispose();
    _fee.dispose();
    super.dispose();
  }

  Gameya? get _gameya {
    final contribution = AppFinanceFormat.parseMinorUnits(_contribution.text);
    final members = int.tryParse(_members.text.trim());
    final fee = AppFinanceFormat.parseMinorUnits(_fee.text) ?? 0;
    if (contribution == null || members == null || members < 2) return null;
    return Gameya(
      contributionMinorUnits: contribution,
      memberCount: members,
      feeTotalMinorUnits: fee,
    );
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
                          key: const ValueKey('gameya-contribution'),
                          controller: _contribution,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: s.gameyaContribution,
                            suffixText: s.currency,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spaceSm),
                        TextField(
                          key: const ValueKey('gameya-members'),
                          controller: _members,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: s.gameyaMembers,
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
