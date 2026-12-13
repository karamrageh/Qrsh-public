import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_localizations.dart';
import 'package:qrsh/features/shell/presentation/quick_add_sheet.dart';
import 'package:drift/native.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/features/finance/data/persistence/app_database.drift.dart';
import 'package:qrsh/features/finance/finance_service.dart';

import '../../support/providers.dart';

/// A real service on an in-memory database: the sheet reads it through the
/// provider, exactly as the app supplies it.
FinanceService _financeService() {
  final settings = AppSettingsController(
    storage: InMemorySettingsStorage({AppSettingsController.demoKey: 'false'}),
  );
  final finance = FinanceService(
    database: AppDatabase(NativeDatabase.memory()),
    settings: settings,
  );
  addTearDown(() async {
    await finance.close();
    settings.dispose();
  });
  return finance;
}

Widget _sheetHost(FinanceService finance) {
  return MaterialApp(
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      flutter_localizations.GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      AppLocalizations(),
    ],
    home: Scaffold(
      // The real sheet lives in a modal route, not a Scaffold body. Keeping
      // resize disabled preserves the ambient viewInsets for this test.
      resizeToAvoidBottomInset: false,
      body: withProviders(const QuickAddSheet(), finance: finance),
    ),
  );
}

void main() {
  group('QuickAddSheet keyboard handling', () {
    testWidgets('applies the keyboard inset to the sheet content', (
      WidgetTester tester,
    ) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.viewInsets = const FakeViewPadding(bottom: 320);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);

      await tester.pumpWidget(_sheetHost(_financeService()));
      await tester.pumpAndSettle();

      final sheetContext = tester.element(find.byType(QuickAddSheet));
      expect(MediaQuery.of(sheetContext).viewInsets.bottom, 320);

      final insetPadding = tester.widget<AnimatedPadding>(
        find.byKey(const ValueKey('quick-add-keyboard-inset')),
      );
      expect(
        insetPadding.padding.resolve(TextDirection.ltr),
        const EdgeInsets.only(bottom: 320),
      );

      // The actions remain part of the sheet while the keyboard is open.
      expect(find.text('Add'), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);
    });

    testWidgets('does not add padding when the keyboard is closed', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_sheetHost(_financeService()));
      await tester.pumpAndSettle();

      final insetPadding = tester.widget<AnimatedPadding>(
        find.byKey(const ValueKey('quick-add-keyboard-inset')),
      );
      expect(insetPadding.padding.resolve(TextDirection.ltr), EdgeInsets.zero);
    });
  });
}
