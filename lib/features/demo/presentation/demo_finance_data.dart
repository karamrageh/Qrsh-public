import '../../../core/localization/app_strings.dart';

/// Static, clearly-labelled preview values. Nothing here is computed and no
/// value is used for financial decisions or transactions.
///
/// Labels are resolved through [AppStrings] so Arabic screen do not retain
/// English demo details. Numeric strings remain raw values; presentation is
/// handled by `AppFinanceFormat`.
abstract final class DemoFinanceData {
  // Scalar figures are deliberately not defined here.
  //
  // They used to be, and they disagreed with FinanceService.demoSummary: this
  // file said net worth was 128,430.00 while the service said 121,480.00, and
  // both were labelled the same thing. Scalars now come from
  // FinanceService.demoSummary, through demoValues(). One definition only.

  static List<({String label, String value})> wealth(AppStrings s) => [
    (label: s.cash, value: '42100.00'),
    (label: s.savings, value: '61330.00'),
    (label: s.investments, value: '25000.00'),
  ];

  static List<({String title, String due, String amount})> obligations(
    AppStrings s,
  ) => [
    (title: s.rent, due: s.date01Dec, amount: '6500.00'),
    (title: s.internet, due: s.date05Dec, amount: '450.00'),
  ];

  static List<({String title, String meta, String amount})> activity(
    AppStrings s,
  ) => [
    (title: s.salary, meta: '${s.income} · ${s.date24Nov}', amount: '+8240.00'),
    (
      title: s.groceries,
      meta: '${s.expenses} · ${s.date23Nov}',
      amount: '-820.00',
    ),
    (
      title: s.transferToSavings,
      meta: '${s.transfer} · ${s.date22Nov}',
      amount: '-2000.00',
    ),
  ];

  static List<({String name, String balance})> accounts(AppStrings s) => [
    (name: s.everydayAccount, balance: '42100.00'),
    (name: s.savingsVault, balance: '61330.00'),
  ];

  static List<({String name, String value})> assetSummary(AppStrings s) => [
    (name: s.liquidAssets, value: '103430.00'),
    (name: s.longTermAssets, value: '25000.00'),
  ];

  static List<({String name, String value})> liabilitySummary(AppStrings s) => [
    (name: s.shortTermCommitments, value: '6950.00'),
  ];

  static List<({String name, String detail})> goals(AppStrings s) => [
    (name: s.emergencyFund, detail: s.previewGoal),
    (name: s.newLaptop, detail: s.previewGoal),
  ];
}
