import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_localizations.dart';
import 'package:qrsh/features/installments/presentation/installment_page.dart';

Widget _app() => MaterialApp(
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    GlobalMaterialLocalizations.delegate,
    flutter_localizations.GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    AppLocalizations(),
  ],
  home: const InstallmentPage(),
);

/// Every rendered percentage, in order. The two effective rates are the ones
/// that end in "%" after the field labels are filtered out.
List<double> _percentages(WidgetTester tester) => tester
    .widgetList<Text>(find.byType(Text))
    .map((t) => t.data)
    .whereType<String>()
    .where((d) => RegExp(r'^\d+(\.\d+)?%$').hasMatch(d))
    .map((d) => double.parse(d.replaceAll('%', '')))
    .toList();

void main() {
  testWidgets('both offers are shown on the effective rate, not the headline', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    // Both start at 10% flat over 12 months on 12,000: the headline is 10 and
    // the truth is about 19.5.
    // Two offer rows and the hero that states the cheaper rate above them.
    final rates = _percentages(tester);
    expect(rates.length, greaterThanOrEqualTo(2));
    for (final rate in rates) {
      expect(rate, greaterThan(18));
      expect(rate, lessThan(21));
    }

    expect(
      find.byKey(const ValueKey('installment-disclaimer')),
      findsOneWidget,
    );
  });

  testWidgets('a declining rate lands on the headline', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('Offer A-type-declining')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('Offer A-type-declining')));
    await tester.pumpAndSettle();

    final rates = _percentages(tester);
    expect(rates.first, lessThan(11.5));
    // The other offer is untouched and still shows the flat cost.
    expect(rates.last, greaterThan(18));
  });

  testWidgets('the verdict names the cheaper offer from the numbers', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    // Both offers are identical at first, so the verdict says so rather than
    // picking a winner.
    expect(find.text('Both cost about the same a year.'), findsOneWidget);

    // Make the second offer dearer by charging a fee, and the verdict names
    // the first as cheaper, in points and in money.
    await tester.ensureVisible(find.byKey(const ValueKey('Offer B-fee')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('Offer B-fee')), '600');
    await tester.pumpAndSettle();

    final verdict = find.byKey(const ValueKey('installment-verdict'));
    expect(verdict, findsOneWidget);
    final text = tester.widget<Text>(verdict).data!;
    expect(text, contains('Offer A'));
    expect(text, contains('cheaper'));
  });
}
