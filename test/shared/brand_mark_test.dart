import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/shared/widgets/qrsh_widgets.dart';

void main() {
  testWidgets('the wordmark draws the selected mark, not a placeholder', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: QrshWordmark())),
      ),
    );

    final mark = tester.widget<Image>(find.byKey(const ValueKey('qrsh-mark')));
    expect((mark.image as AssetImage).assetName, 'assets/images/qrsh_mark.png');
    expect(mark.semanticLabel, 'QRSH');
    // The mark replaced the placeholder square: no QR icon is drawn any more.
    expect(find.byIcon(Icons.qr_code_rounded), findsNothing);
  });
}
