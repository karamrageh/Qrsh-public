import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/features/splash/presentation/splash_page.dart';
import 'package:qrsh/shared/widgets/qrsh_widgets.dart';

void main() {
  Future<void> pump(WidgetTester tester, {required bool reduced}) {
    return tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: const SplashPage(),
        ),
      ),
    );
  }

  testWidgets('the mark is on screen from the first frame', (tester) async {
    await pump(tester, reduced: false);

    // The entry animates a thing that is already there. Nothing the person is
    // waiting for is withheld while a transition plays.
    expect(find.byType(QrshWordmark), findsOneWidget);
  });

  testWidgets('it settles in rather than appearing', (tester) async {
    await pump(tester, reduced: false);

    expect(find.byType(FadeTransition), findsWidgets);
    expect(find.byType(ScaleTransition), findsWidgets);

    await tester.pumpAndSettle();
    expect(find.byType(QrshWordmark), findsOneWidget);
  });

  testWidgets('with motion reduced it is simply there', (tester) async {
    await pump(tester, reduced: true);

    expect(find.byType(QrshWordmark), findsOneWidget);
    // The splash adds no travel of its own: no scale-in. The wordmark carries
    // its own transitions, which are not this screen's to remove.
    expect(find.byKey(const ValueKey('splash-scale')), findsNothing);
  });
}
