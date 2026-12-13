import 'package:material_ui/material_ui.dart';

import '../../../core/localization/app_finance_format.dart';
import '../../../core/localization/app_strings.dart';
import '../domain/entities/money.dart';
import '../finance_service.dart';

/// The one definition of the net worth figure the app shows.
///
/// Two screens showing two different net worths is a lie the user cannot
/// reconcile: Home used the demonstration figure while Wealth used the live
/// summary, so with demonstration data on the two screens disagreed about the
/// same number. The value and its provenance are resolved here and nowhere
/// else, and every screen that shows net worth calls this.
({String text, bool isDemo, bool hasBasis}) resolveNetWorthDisplay({
  required bool demoData,
  required FinanceService? finance,
  required AppStrings strings,
}) {
  // Whether the user has recorded anything at all. A summary of an empty
  // database is a row of zeros, and a zero the user never entered is a figure
  // that lies about their money.
  final hasBasis =
      finance != null &&
      (finance.accounts.isNotEmpty ||
          finance.transactions.isNotEmpty ||
          finance.assets.isNotEmpty);

  if (demoData) {
    final demo =
        finance?.demoValues(strings.locale, strings.currency) ??
        const <String, String>{};
    final text = demo['netWorth'];
    if (text != null && text.isNotEmpty) {
      return (text: text, isDemo: true, hasBasis: hasBasis);
    }
  }
  final money = finance?.summary.netWorth ?? const Money(0, Currency.egp);
  return (
    text: AppFinanceFormat.money(
      money,
      locale: strings.locale,
      symbol: strings.currency,
    ),
    isDemo: false,
    hasBasis: hasBasis,
  );
}

/// The key the net worth figure carries on every screen, so a test can read
/// the rendered number rather than the model behind it.
const netWorthValueKey = ValueKey('net-worth-value');
