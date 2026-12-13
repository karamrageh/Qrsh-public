import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/features/onboarding/presentation/onboarding_page.dart';

AppSettingsController _settings() =>
    AppSettingsController(storage: InMemorySettingsStorage());

void main() {
  testWidgets('three steps, skip on every one, nothing personal asked', (
    tester,
  ) async {
    var finished = false;
    final settings = _settings();
    await settings.load();

    await tester.pumpWidget(
      MaterialApp(
        home: OnboardingPage(
          settings: settings,
          onFinish: () => finished = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('One number you can trust'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Everything in one place'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Start with what you have'), findsOneWidget);
    expect(find.text('Add my first account'), findsOneWidget);

    await tester.tap(find.text('Add my first account'));
    await tester.pumpAndSettle();

    expect(finished, isTrue);
    expect(settings.onboardingComplete, isTrue);

    // Nothing personal was asked for at any point.
    expect(find.byType(TextField), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('skip leaves onboarding from the first step', (tester) async {
    var finished = false;
    final settings = _settings();
    await settings.load();

    await tester.pumpWidget(
      MaterialApp(
        home: OnboardingPage(
          settings: settings,
          onFinish: () => finished = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(finished, isTrue);
    expect(settings.onboardingComplete, isTrue);
  });
}
