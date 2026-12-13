import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/shared/widgets/qrsh_widgets.dart';

void main() {
  testWidgets('a money figure keeps its own direction inside Arabic', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: QrshMoneyText('EGP128,430.00')),
        ),
      ),
    );

    // The paragraph is RTL and the figure is LTR: the money keeps its order
    // instead of being reordered by the sentence around it.
    final figure = tester.widget<Directionality>(
      find
          .ancestor(
            of: find.text('EGP128,430.00'),
            matching: find.byType(Directionality),
          )
          .first,
    );
    expect(figure.textDirection, TextDirection.ltr);
  });

  testWidgets('the figure uses the financial numeral treatment', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: QrshMoneyText('1,234.00'))),
    );

    final text = tester.widget<Text>(find.text('1,234.00'));
    expect(
      text.style?.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );
  });
}
