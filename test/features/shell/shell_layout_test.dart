import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_strings.dart';
import 'package:qrsh/core/persistence/app_database.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/features/finance/finance_service.dart';
import 'package:qrsh/features/shell/presentation/app_shell.dart';

import '../../support/providers.dart';

/// The shell is a Scaffold with the page stack as its body and the bar as its
/// bottom navigation. That only holds if the bar takes the height of its own
/// contents: given loose height, a cell that asks for the maximum expands the
/// bar to the whole screen, the body is squeezed to nothing, and the app shows
/// a blank page with a bar across the middle. The tab labels still render, so a
/// test that only looks for the tabs passes on a broken screen. This one
/// measures the layout instead.
void main() {
  testWidgets('the shell gives the page its height and keeps the bar at the '
      'bottom', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final settings = AppSettingsController(
      storage: InMemorySettingsStorage({
        AppSettingsController.onboardingKey: 'true',
        AppSettingsController.demoKey: 'false',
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
        const MaterialApp(home: AppShell()),
        settings: settings,
        finance: finance,
      ),
    );
    await tester.pumpAndSettle();

    final screenHeight = tester.view.physicalSize.height / 3;
    final s = const AppStrings(Locale('en'));

    // The page gets the screen above the bar, not a sliver of it.
    final body = tester.getSize(find.byType(IndexedStack));
    expect(
      body.height,
      greaterThan(screenHeight * 0.7),
      reason: 'the bar must not take the page height',
    );

    // The bar is at the bottom of the screen, not across its middle.
    final barLabel = tester.getTopLeft(find.text(s.home));
    expect(barLabel.dy, greaterThan(screenHeight * 0.8));

    // And the page really rendered: the header mark and the figure are there.
    expect(find.byKey(const ValueKey('app-header-mark')), findsOneWidget);
    expect(find.text(s.netWorth), findsOneWidget);
  });
}
