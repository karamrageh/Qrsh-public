import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/shared/widgets/qrsh_widgets.dart';

void main() {
  Future<void> pump(WidgetTester tester, String text, {bool reduced = false}) {
    return tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Scaffold(body: QrshMoneyText(text)),
        ),
      ),
    );
  }

  testWidgets('it shows the figure it was given', (tester) async {
    await pump(tester, '12,480.00');

    expect(find.text('12,480.00'), findsOneWidget);
  });

  testWidgets('a changed figure arrives over the old one, not from zero', (
    tester,
  ) async {
    await pump(tester, '1,000.00');
    await pump(tester, '2,500.00');

    // The new value is there on the first frame after the change. A figure that
    // counts up would show 1,000 then 1,001 then ...; this never does.
    expect(find.text('2,500.00'), findsOneWidget);
    expect(find.text('0'), findsNothing);
    expect(find.text('0.00'), findsNothing);

    await tester.pumpAndSettle();
    expect(find.text('2,500.00'), findsOneWidget);
    expect(find.text('1,000.00'), findsNothing);
  });

  testWidgets('with motion reduced the figure simply changes', (tester) async {
    await pump(tester, '1,000.00', reduced: true);
    await pump(tester, '2,500.00', reduced: true);
    await tester.pump();

    expect(find.text('2,500.00'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(QrshMoneyText),
        matching: find.byType(AnimatedSwitcher),
      ),
      findsNothing,
    );
  });

  testWidgets('it stays left to right inside Arabic', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: QrshMoneyText('1,234.00')),
        ),
      ),
    );

    final direction = tester.widget<Directionality>(
      find
          .ancestor(
            of: find.text('1,234.00'),
            matching: find.byType(Directionality),
          )
          .first,
    );
    expect(direction.textDirection, TextDirection.ltr);
  });
}
