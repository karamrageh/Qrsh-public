import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/core/persistence/app_database.dart';
import 'package:qrsh/features/finance/finance_service.dart';
import 'package:qrsh/features/wealth/presentation/wealth_page.dart';

import '../../support/providers.dart';

void main() {
  testWidgets('Wealth states net worth once, and explains zero liabilities', (
    tester,
  ) async {
    final settings = AppSettingsController(
      storage: InMemorySettingsStorage({
        AppSettingsController.onboardingKey: 'true',
        AppSettingsController.demoKey: 'true',
      }),
    );
    await settings.load();
    final finance = FinanceService(
      database: AppDatabase(NativeDatabase.memory()),
      settings: settings,
    );
    addTearDown(finance.close);
    await finance.initialize();

    await tester.pumpWidget(
      withProviders(
        const MaterialApp(home: WealthPage()),
        settings: settings,
        finance: finance,
      ),
    );
    await tester.pumpAndSettle();

    // One number, stated once. The card that restated it further down the
    // screen is gone.
    expect(find.text('Net worth'), findsOneWidget);

    // Nothing is owed, so the branch explains rather than printing 0.00.
    expect(find.text('Nothing owed'), findsOneWidget);

    // Commitments are their own line in the debt block and are never folded
    // into net worth. With nothing recorded there is no line to show, and no
    // invented zero either.
    expect(find.text('Commitments coming'), findsNothing);
    // The section title stands; the rows inside it are absent rather than
    // three figures of zero.
    expect(find.text('Owed now'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
