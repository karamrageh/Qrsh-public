import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_localizations.dart';
import 'package:qrsh/core/persistence/app_database.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/finance_service.dart';
import 'package:qrsh/features/installments/presentation/gameya_page.dart';
import 'package:qrsh/features/installments/presentation/installment_page.dart';
import 'package:qrsh/features/journey/presentation/journey_page.dart';
import 'package:qrsh/features/money/presentation/money_page.dart';
import 'package:qrsh/features/settings/presentation/settings_page.dart';
import 'package:qrsh/features/wealth/presentation/wealth_page.dart';

import '../support/providers.dart';

/// A visible string that can only be a key: one lower-case ASCII token, either
/// camelCase or with an underscore. No sentence in this app is one of those, so
/// a match means the user is reading an identifier instead of Arabic or English.
final RegExp _identifier = RegExp(
  r'^[a-z][a-z0-9]*[A-Z][A-Za-z0-9]*$|^[a-z][A-Za-z0-9]*(_[A-Za-z0-9]+)+$',
);

const _source = 'lib/core/localization/app_strings.dart';

/// The key/value pairs of one catalogue map, read from the source.
///
/// The maps are private, so they are read as text rather than imported: this
/// also lets the test see a key that exists in one map and not the other, which
/// is the failure that put raw identifiers on the screen.
Map<String, String> _catalogue(String source, String name) {
  final start = source.indexOf('const Map<String, String> $name = {');
  expect(start, isNonNegative, reason: '$name not found in $_source');
  final end = source.indexOf('\n};', start);
  final lines = source.substring(start, end).split('\n');
  final entries = <String, String>{};
  String? key;
  final buffer = StringBuffer();
  for (final line in lines) {
    final open = RegExp('^\\s*\'([A-Za-z0-9_]+)\':\\s*(.*)\$').firstMatch(line);
    if (open != null) {
      key = open.group(1);
      buffer.clear();
      buffer.write(open.group(2));
    } else if (key != null) {
      buffer.write(' ');
      buffer.write(line.trim());
    }
    if (key == null) continue;
    final text = buffer.toString().trim();
    // An entry is complete when the value's closing quote is the last thing on
    // the line, followed by a comma. Values wrapped by the formatter span lines.
    for (final quote in const ["'", '"']) {
      if (text.startsWith(quote) &&
          (text.endsWith('$quote,') || text.endsWith(quote))) {
        final end = text.endsWith(',') ? text.length - 2 : text.length - 1;
        entries[key!] = text.substring(1, end);
        key = null;
        break;
      }
    }
  }
  return entries;
}

AppSettingsController _settings({bool demo = true, String locale = 'ar'}) =>
    AppSettingsController(
      storage: InMemorySettingsStorage({
        AppSettingsController.localeKey: locale,
        AppSettingsController.onboardingKey: 'true',
        AppSettingsController.demoKey: demo ? 'true' : 'false',
      }),
    );

void main() {
  late Map<String, String> en;
  late Map<String, String> ar;

  setUpAll(() {
    final source = File(_source).readAsStringSync();
    en = _catalogue(source, '_en');
    ar = _catalogue(source, '_ar');
  });

  test('the two catalogues hold the same keys', () {
    expect(en, isNotEmpty);
    expect(ar.keys.toSet().difference(en.keys.toSet()), isEmpty);
    expect(en.keys.toSet().difference(ar.keys.toSet()), isEmpty);
  });

  test('no catalogue value is an identifier', () {
    for (final entry in [...en.entries, ...ar.entries]) {
      expect(
        _identifier.hasMatch(entry.value),
        isFalse,
        reason: '"${entry.key}" renders as "${entry.value}"',
      );
      expect(entry.value.trim(), isNotEmpty, reason: '"${entry.key}" is blank');
    }
  });

  testWidgets('no screen shows an identifier in Arabic', (tester) async {
    for (final page in <Widget>[
      const MoneyPage(),
      const WealthPage(),
      const JourneyPage(),
      const SettingsPage(),
      const InstallmentPage(),
      const GameyaPage(),
    ]) {
      final visible = await _pump(tester, page);
      expect(
        visible,
        isNotEmpty,
        reason: '${page.runtimeType} rendered no text',
      );
      for (final text in visible) {
        expect(
          _identifier.hasMatch(text),
          isFalse,
          reason: '${page.runtimeType} shows the identifier "$text" in Arabic',
        );
      }
    }
  });
}

/// Every string the user can read on the current screen.
List<String> _visibleText(WidgetTester tester) {
  final texts = <String>[];
  for (final element in find.byType(Text).evaluate()) {
    final text = (element.widget as Text).data;
    if (text != null && text.trim().isNotEmpty) texts.add(text.trim());
  }
  return texts;
}

Future<List<String>> _pump(WidgetTester tester, Widget page) async {
  final settings = _settings();
  await settings.load();
  final finance = FinanceService(
    database: AppDatabase(NativeDatabase.memory()),
    settings: settings,
  );
  await finance.initialize();
  final account = await finance.createAccount(
    name: 'Cash',
    type: AccountType.cash,
  );
  await finance.addIncome(
    accountId: account.id,
    categoryId: 'cat-income',
    amountMinorUnits: 250000,
  );
  await tester.pumpWidget(
    withProviders(
      MaterialApp(
        locale: const Locale('ar'),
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
    ),
  );
  await tester.pumpAndSettle();
  final visible = _visibleText(tester);
  await tester.pumpWidget(const SizedBox.shrink());
  await finance.close();
  return visible;
}
