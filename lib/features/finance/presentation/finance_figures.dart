import 'package:material_ui/material_ui.dart';

import '../../../core/localization/app_finance_format.dart';
import '../../../core/localization/app_strings.dart';
import '../domain/entities/money.dart';
import '../finance_service.dart';

/// The headline figures a screen shows, resolved in one place.
///
/// Two screens showing two different net worths is a lie the user cannot
/// reconcile, and it happened because each screen decided for itself whether
/// to show the live summary or the demonstration figures. That decision is
/// made here, once, for every figure that appears on more than one screen.
class FinanceFigures {
  const FinanceFigures({
    required this.values,
    required this.isDemo,
    required this.hasBasis,
  });

  /// Formatted figures keyed by name. The vocabulary is the one the service
  /// already uses for demonstration values, so a key means the same thing in
  /// both modes.
  final Map<String, String> values;

  /// Whether these are demonstration figures.
  final bool isDemo;

  /// Whether the user has recorded anything at all. A summary of an empty
  /// database is a row of zeros, and a zero the user never entered is a figure
  /// that lies about their money.
  final bool hasBasis;

  String value(String key) => values[key] ?? '';
}

/// Keys every screen uses when it asks for a figure.
abstract final class FigureKeys {
  static const String netWorth = 'netWorth';
  static const String availableBalance = 'totalBalance';
  static const String income = 'income';
  static const String expenses = 'expenses';
  static const String assets = 'assets';
  static const String liabilities = 'liabilities';
  static const String commitments = 'commitments';
  static const String availableAfterCommitments = 'availableAfterCommitments';
  static const String netCashFlow = 'netCashFlow';
}

FinanceFigures resolveFinanceFigures({
  required bool demoData,
  required FinanceService? finance,
  required AppStrings strings,
}) {
  final hasBasis =
      finance != null &&
      (finance.accounts.isNotEmpty ||
          finance.transactions.isNotEmpty ||
          finance.assets.isNotEmpty);

  if (demoData) {
    final demo =
        finance?.demoValues(strings.locale, strings.currency) ??
        const <String, String>{};
    return FinanceFigures(values: demo, isDemo: true, hasBasis: hasBasis);
  }

  final summary = finance?.summary;
  if (summary == null) {
    return const FinanceFigures(values: {}, isDemo: false, hasBasis: false);
  }
  String money(Money value) => AppFinanceFormat.money(
    value,
    locale: strings.locale,
    symbol: strings.currency,
  );
  return FinanceFigures(
    values: {
      FigureKeys.netWorth: money(summary.netWorth),
      FigureKeys.availableBalance: money(summary.availableLiquidFunds),
      FigureKeys.income: money(summary.monthlyIncome),
      FigureKeys.expenses: money(summary.monthlyExpenses),
      FigureKeys.assets: money(summary.totalAssets),
      FigureKeys.liabilities: money(summary.totalLiabilities),
      FigureKeys.commitments: money(summary.totalCommitments),
      FigureKeys.availableAfterCommitments: money(
        summary.availableAfterCommitments,
      ),
      FigureKeys.netCashFlow: money(summary.netCashFlow),
    },
    isDemo: false,
    hasBasis: hasBasis,
  );
}

/// The key the net worth figure carries on every screen, so a test can read
/// the rendered number rather than the model behind it.
const netWorthValueKey = ValueKey('net-worth-value');
