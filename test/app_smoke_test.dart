import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/app/qrsh_app.dart';
import 'package:qrsh/core/design_tokens/app_colors.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/core/persistence/app_database.dart';
import 'package:qrsh/features/finance/finance_service.dart';
import 'package:qrsh/features/shell/presentation/amount_keypad.dart';

import 'support/identity_fixtures.dart';

/// Builds a hermetic finance service backed by a private in-memory database.
/// Tests never touch the real application database.
FinanceService _testFinance(AppSettingsController settings) {
  final finance = FinanceService(
    database: AppDatabase(NativeDatabase.memory()),
    settings: settings,
  );
  addTearDown(finance.close);
  return finance;
}

void main() {
  testWidgets(
    'QRSH app starts into the persistent shell with all destinations',
    (WidgetTester tester) async {
      final settings = AppSettingsController(
        storage: InMemorySettingsStorage({
          AppSettingsController.onboardingKey: 'true',
        }),
      );

      await tester.pumpWidget(
        QrshApp(
          settingsController: settings,
          financeService: _testFinance(settings),
          identityService: testIdentity(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MaterialApp), findsOneWidget);
      expect(find.text('Home'), findsWidgets);
      expect(find.text('Money'), findsWidgets);
      expect(find.text('Add'), findsWidgets);
      expect(find.text('Wealth'), findsWidgets);
      expect(find.text('Journey'), findsWidgets);

      final MaterialApp app = tester.widget(find.byType(MaterialApp));
      expect(app.theme?.colorScheme.primary, AppColors.lightPrimary);
      expect(app.theme?.scaffoldBackgroundColor, AppColors.lightBackground);
    },
  );

  testWidgets('Quick Add opens and closes a modal sheet', (
    WidgetTester tester,
  ) async {
    final settings = AppSettingsController(
      storage: InMemorySettingsStorage({
        AppSettingsController.onboardingKey: 'true',
      }),
    );

    await tester.pumpWidget(
      QrshApp(
        settingsController: settings,
        financeService: _testFinance(settings),
        identityService: testIdentity(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    // The sheet opens on its amount and keypad; there is no preview line.
    expect(find.byType(AmountKeypad), findsOneWidget);
    expect(find.text('Add expense'), findsOneWidget);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(AmountKeypad), findsNothing);
  });
}
