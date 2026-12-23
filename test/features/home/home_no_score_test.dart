import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as fl;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_localizations.dart';
import 'package:qrsh/core/persistence/app_database.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/finance_service.dart';
import 'package:qrsh/features/finance/presentation/finance_figures.dart';
import 'package:qrsh/features/home/presentation/home_page.dart';

import '../../support/providers.dart';

/// Home carries no score.
///
/// A level and its ring were on this screen until the same thing was removed
/// from Journey on 14 Dec: the eight one-time awards total 240 XP and the
/// third level needs 250, so the ring could never pass level two. A figure
/// that cannot move is worse than no figure, so the guard lives here too and
/// fails if the word or the ring comes back in either language.
/// Matched as whole words, so "Expenses" is not a score but "XP" is. Arabic
/// has no word boundary Dart recognises, so it is matched as a substring.
final List<RegExp> _scoreWords = <RegExp>[
  RegExp(r'\bxp\b', caseSensitive: false),
  RegExp(r'\blevel\b', caseSensitive: false),
  RegExp('مستوى'),
];

Future<void> _pump(
  WidgetTester tester, {
  required String locale,
  bool demo = false,
}) async {
  final settings = AppSettingsController(
    storage: InMemorySettingsStorage({
      AppSettingsController.localeKey: locale,
      AppSettingsController.onboardingKey: 'true',
      AppSettingsController.demoKey: demo ? 'true' : 'false',
    }),
  );
  await settings.load();
  final finance = FinanceService(
    database: AppDatabase(NativeDatabase.memory()),
    settings: settings,
  );
  addTearDown(finance.close);
  await finance.initialize();
  await finance.createAccount(name: 'Cash', type: AccountType.cash);

  await tester.pumpWidget(
    withProviders(
      MaterialApp(
        locale: Locale(locale),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          fl.GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          AppLocalizations(),
        ],
        home: HomePage(onOpenProfile: () {}, onOpenSettings: () {}),
      ),
      settings: settings,
      finance: finance,
    ),
  );
  await tester.pumpAndSettle();
}

void _expectNoScore(WidgetTester tester) {
  final texts = tester
      .widgetList<Text>(find.byType(Text))
      .map((t) => t.data ?? '')
      .where((t) => t.isNotEmpty);
  for (final text in texts) {
    for (final word in _scoreWords) {
      expect(
        word.hasMatch(text),
        isFalse,
        reason: 'Home still states a score: "$text"',
      );
    }
  }
  expect(find.byKey(const ValueKey('home-journey-card')), findsNothing);
  expect(find.byType(CircularProgressIndicator), findsNothing);
}

void main() {
  testWidgets('Home states no level, no XP and draws no ring', (tester) async {
    await _pump(tester, locale: 'en');

    // The screen is real and populated: the net worth header is there, so an
    // empty screen is not what passes this test.
    expect(find.byKey(const ValueKey('home-greeting')), findsOneWidget);
    expect(find.byKey(netWorthValueKey), findsOneWidget);
    _expectNoScore(tester);
  });

  testWidgets('and none in Arabic either', (tester) async {
    await _pump(tester, locale: 'ar');

    expect(find.byKey(const ValueKey('home-greeting')), findsOneWidget);
    _expectNoScore(tester);
  });

  testWidgets('the demonstration screen states no score too', (tester) async {
    await _pump(tester, locale: 'en', demo: true);

    expect(find.byKey(const ValueKey('home-greeting')), findsOneWidget);
    _expectNoScore(tester);
  });
}
