import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/app/qrsh_app.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/core/persistence/app_database.dart';
import 'package:qrsh/features/finance/finance_service.dart';

import '../support/identity_fixtures.dart';

/// Verifies the approved root integration (ADR-001): `QrshApp` must boot
/// unchanged underneath a single `ProviderScope`.
///
/// The existing legacy services are still owned by `QrshApp`; they are injected
/// here with in-memory settings and storage so the test remains hermetic.
void main() {
  testWidgets('QrshApp boots under a ProviderScope', (tester) async {
    final settings = AppSettingsController(
      storage: InMemorySettingsStorage({
        AppSettingsController.onboardingKey: 'true',
      }),
    );
    final database = AppDatabase(NativeDatabase.memory());
    final finance = FinanceService(database: database, settings: settings);

    await tester.pumpWidget(
      ProviderScope(
        child: QrshApp(
          settingsController: settings,
          financeService: finance,
          identityService: testIdentity(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Money'), findsWidgets);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    expect(container, isA<ProviderContainer>());

    await tester.pumpWidget(const SizedBox());
    await finance.close();
    settings.dispose();
  });
}
