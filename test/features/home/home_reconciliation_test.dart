import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/core/persistence/app_database.dart';
import 'package:qrsh/features/finance/finance_service.dart';
import 'package:qrsh/features/home/presentation/home_page.dart';

import '../../support/providers.dart';

AppSettingsController _settings() => AppSettingsController(
  storage: InMemorySettingsStorage({
    AppSettingsController.onboardingKey: 'true',
    AppSettingsController.demoKey: 'true',
  }),
);

FinanceService _finance(AppSettingsController settings) {
  final finance = FinanceService(
    database: AppDatabase(NativeDatabase.memory()),
    settings: settings,
  );
  addTearDown(finance.close);
  return finance;
}

void main() {
  testWidgets('Home states one net worth with assets and liabilities as its '
      'two halves', (tester) async {
    final settings = _settings();
    await settings.load();
    final finance = _finance(settings);
    await finance.initialize();
    await tester.pumpWidget(
      withProviders(
        MaterialApp(
          home: HomePage(onOpenProfile: () {}, onOpenSettings: () {}),
        ),
        settings: settings,
        finance: finance,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Net worth'), findsOneWidget);
    expect(find.text('Assets'), findsOneWidget);
    expect(find.text('Liabilities'), findsOneWidget);

    // Demo figures: assets 128,430.00, liabilities 0.00, net worth 128,430.00.
    // The hero and the assets tile carry the same number because nothing is
    // subtracted, which is the ruling: rent is a commitment, not a debt.
    expect(find.textContaining('128,430.00'), findsNWidgets(2));
    expect(find.textContaining('0.00'), findsWidgets);

    // The block that restated assets and liabilities further down is gone.
    expect(find.text('Wealth overview'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home states what is available after commitments', (
    tester,
  ) async {
    final settings = _settings();
    await settings.load();
    final finance = _finance(settings);
    await finance.initialize();
    await tester.pumpWidget(
      withProviders(
        MaterialApp(
          home: HomePage(onOpenProfile: () {}, onOpenSettings: () {}),
        ),
        settings: settings,
        finance: finance,
      ),
    );
    await tester.pumpAndSettle();

    final line = tester.widget<Text>(
      find.byKey(const ValueKey('home-available-after')),
    );
    // The demo summary's liquid funds less its commitments, stated as one line
    // rather than left for the user to work out.
    expect(line.data, contains('Available after commitments'));
    // Liquid funds less the demo commitments: 128,430 - 31,950.
    expect(line.data, contains('96,480.00'));
  });

  testWidgets('the obligations card reports commitments, not liabilities', (
    tester,
  ) async {
    final settings = _settings();
    await settings.load();
    final finance = _finance(settings);
    await finance.initialize();
    await tester.pumpWidget(
      withProviders(
        MaterialApp(
          home: HomePage(onOpenProfile: () {}, onOpenSettings: () {}),
        ),
        settings: settings,
        finance: finance,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Upcoming obligations'), findsOneWidget);
    // Rent 6,500.00 plus internet 450.00, stated as commitments.
    expect(find.textContaining('6,950.00'), findsWidgets);
  });
}
