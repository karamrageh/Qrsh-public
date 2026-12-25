import 'package:material_ui/material_ui.dart';

import '../../../core/design_tokens/design_tokens.dart';
import '../../../core/localization/app_finance_format.dart';

/// The one-thumb keypad the amount is typed on.
///
/// It exists so recording money costs one hand and no keyboard: the sheet
/// opens with the amount already in reach, and the digits are the app's own
/// rather than the system's. Keys are laid out left to right even in Arabic,
/// because that is where a phone's number pad puts them and a person reaching
/// for 1 does not look for it on the right.
///
/// It holds no state: every tap is reported, and [AmountEntry] decides what it
/// means.
class AmountKeypad extends StatelessWidget {
  const AmountKeypad({
    super.key,
    required this.onDigit,
    required this.onSeparator,
    required this.onBackspace,
    required this.locale,
    required this.backspaceLabel,
    this.preferredKeyHeight = 52,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onSeparator;
  final VoidCallback onBackspace;
  final Locale locale;

  /// What the backspace key is called for a screen reader.
  final String backspaceLabel;

  /// How tall a key wants to be. It gives way when the sheet has less room, so
  /// the keypad is what shrinks rather than the fields below it going off the
  /// screen.
  final double preferredKeyHeight;

  /// The height the keypad wants: four keys and the gaps between them.
  static double preferredHeight(double keyHeight) => keyHeight * 4 + 12;

  @override
  Widget build(BuildContext context) {
    final separator = AppFinanceFormat.decimalSeparator(locale);
    final rows = <List<Widget>>[
      [_digit('1'), _digit('2'), _digit('3')],
      [_digit('4'), _digit('5'), _digit('6')],
      [_digit('7'), _digit('8'), _digit('9')],
      [
        _key(
          key: const ValueKey('keypad-separator'),
          label: separator,
          onTap: onSeparator,
        ),
        _digit('0'),
        _key(
          key: const ValueKey('keypad-backspace'),
          icon: Icons.backspace_outlined,
          semanticLabel: backspaceLabel,
          onTap: onBackspace,
        ),
      ],
    ];

    // The rows share whatever height the sheet gives the keypad, so it can
    // never overflow: a short screen gets shorter keys, not a striped band.
    return Column(
      mainAxisSize: MainAxisSize.max,
      textDirection: TextDirection.ltr,
      children: [
        for (var i = 0; i < rows.length; i++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : AppDimensions.spaceXs),
              child: Row(
                children: [
                  for (var j = 0; j < rows[i].length; j++) ...[
                    if (j > 0) const SizedBox(width: AppDimensions.spaceXs),
                    Expanded(child: rows[i][j]),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _digit(String digit) => _key(
    key: ValueKey('keypad-$digit'),
    label: AppFinanceFormat.localizeDigits(digit, locale: locale),
    onTap: () => onDigit(digit),
  );

  Widget _key({
    required Key key,
    required VoidCallback onTap,
    String? label,
    IconData? icon,
    String? semanticLabel,
  }) {
    return Semantics(
      button: true,
      label: semanticLabel ?? label,
      child: InkWell(
        key: key,
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            color: Colors.transparent,
          ),
          child: icon != null
              ? Icon(icon, size: AppDimensions.iconMd)
              : Text(label!, style: AppTypography.number(size: 24)),
        ),
      ),
    );
  }
}
