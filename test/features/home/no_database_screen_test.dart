import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_localizations.dart';
import 'package:qrsh/core/motion/animated_figure.dart';
import 'package:qrsh/features/finance/presentation/finance_figures.dart';
import 'package:qrsh/features/home/presentation/home_page.dart';
import 'package:qrsh/features/money/presentation/money_page.dart';

import '../../support/fakes.dart';
import '../../support/providers.dart';

Widget _wrap(
  Widget page, {
  required dynamic settings,
  required dynamic finance,
}) {
  return withProviders(
    MaterialApp(
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        flutter_localizations.GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        AppLocalizations(),
      ],
      home: page,
    ),
    settings: settings,
    finance: finance,
  );
}

void main() {
  group('A screen runs with no database', () {
    testWidgets('Home renders the real figures from in-memory repositories', (
      WidgetTester tester,
    ) async {
      final fake = await fakeFinanceService();
      addTearDown(() async {
        await fake.service.close();
        fake.settings.dispose();
      });
      await fake.service.repository.saveAccount(
        fakeAccount(openingMinorUnits: 432100),
      );
      await fake.service.initialize();

      await tester.pumpWidget(
        _wrap(
          HomePage(onOpenProfile: () {}, onOpenSettings: () {}),
          settings: fake.settings,
          finance: fake.service,
        ),
      );
      await tester.pumpAndSettle();

      final figure = tester.widget<AnimatedFigure>(
        find.byKey(netWorthValueKey),
      );
      expect(figure.text, contains("4,321"));
      expect(fake.service.database, isNull);
    });

    testWidgets('Money and Home agree, still without a database', (
      WidgetTester tester,
    ) async {
      final fake = await fakeFinanceService();
      addTearDown(() async {
        await fake.service.close();
        fake.settings.dispose();
      });
      await fake.service.repository.saveAccount(
        fakeAccount(openingMinorUnits: 990000),
      );
      await fake.service.initialize();

      await tester.pumpWidget(
        _wrap(
          HomePage(onOpenProfile: () {}, onOpenSettings: () {}),
          settings: fake.settings,
          finance: fake.service,
        ),
      );
      await tester.pumpAndSettle();
      final onHome = tester
          .widget<AnimatedFigure>(find.byKey(netWorthValueKey))
          .text;

      await tester.pumpWidget(
        _wrap(
          const MoneyPage(),
          settings: fake.settings,
          finance: fake.service,
        ),
      );
      await tester.pumpAndSettle();
      final onMoney = tester
          .widget<AnimatedFigure>(find.byKey(netWorthValueKey))
          .text;

      expect(onHome, onMoney);
      expect(onHome, contains('9,900'));
    });

    testWidgets('an empty fake shows the empty state, not a zero', (
      WidgetTester tester,
    ) async {
      final fake = await fakeFinanceService();
      addTearDown(() async {
        await fake.service.close();
        fake.settings.dispose();
      });
      await fake.service.initialize();

      await tester.pumpWidget(
        _wrap(
          HomePage(onOpenProfile: () {}, onOpenSettings: () {}),
          settings: fake.settings,
          finance: fake.service,
        ),
      );
      await tester.pumpAndSettle();

      final figure = tester.widget<AnimatedFigure>(
        find.byKey(netWorthValueKey),
      );
      expect(figure.text, "Nothing recorded yet");
    });
  });
}
