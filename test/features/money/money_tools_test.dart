import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as fl;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_localizations.dart';
import 'package:qrsh/core/persistence/app_database.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/features/credit/presentation/credit_page.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/domain/entities/money.dart';
import 'package:qrsh/features/finance/finance_service.dart';
import 'package:qrsh/features/installments/presentation/gameya_page.dart';
import 'package:qrsh/features/installments/presentation/installment_page.dart';
import 'package:qrsh/features/money/presentation/money_page.dart';

import '../../support/providers.dart';

AppSettingsController _settings({String locale = 'ar'}) =>
    AppSettingsController(
      storage: InMemorySettingsStorage({
        AppSettingsController.localeKey: locale,
        AppSettingsController.onboardingKey: 'true',
        AppSettingsController.demoKey: 'false',
      }),
    );

Future<FinanceService> _finance(AppSettingsController settings) async {
  final finance = FinanceService(
    database: AppDatabase(NativeDatabase.memory()),
    settings: settings,
  );
  addTearDown(finance.close);
  await finance.initialize();
  return finance;
}

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('ar'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    GlobalMaterialLocalizations.delegate,
    fl.GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    AppLocalizations(),
  ],
  home: home,
);

void main() {
  testWidgets('the tools card reaches instalments, gam\'eya and credit', (
    tester,
  ) async {
    final settings = _settings();
    await settings.load();
    final finance = await _finance(settings);
    await tester.pumpWidget(
      withProviders(
        _app(const MoneyPage()),
        settings: settings,
        finance: finance,
      ),
    );
    await tester.pumpAndSettle();

    final tools = find.byKey(const ValueKey('money-tools'));
    await tester.ensureVisible(tools);
    await tester.pumpAndSettle();
    expect(tools, findsOneWidget);

    Future<void> opens(String key, Type page) async {
      final row = find.byKey(ValueKey(key));
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byType(page), findsOneWidget, reason: '$key did not open');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }

    await opens('tool-instalments', InstallmentPage);
    await opens('tool-gameya', GameyaPage);
    await opens('tool-credit', CreditPage);
  });

  testWidgets('an empty tool says what the user would do there', (
    tester,
  ) async {
    final settings = _settings();
    await settings.load();
    final finance = await _finance(settings);
    await tester.pumpWidget(
      withProviders(
        _app(const MoneyPage()),
        settings: settings,
        finance: finance,
      ),
    );
    await tester.pumpAndSettle();

    final tools = find.byKey(const ValueKey('money-tools'));
    await tester.ensureVisible(tools);
    await tester.pumpAndSettle();

    // Nothing recorded: each row explains itself rather than sitting empty.
    expect(
      find.text('احسب التكلفة الحقيقية لأي تقسيط قبل ما تاخده.'),
      findsOneWidget,
    );
    expect(find.text('شوف دورك في الجمعية وتكلفته.'), findsOneWidget);
    expect(
      find.text('حدّد حد بطاقتك عشان تشوف المستخدم والمتاح.'),
      findsOneWidget,
    );
  });

  testWidgets('the credit row states what is used of the limit', (
    tester,
  ) async {
    final settings = _settings();
    await settings.load();
    final finance = await _finance(settings);
    await finance.createAccount(
      name: 'Visa',
      type: AccountType.liability,
      openingBalance: const Money(-120000, Currency.egp),
      creditLimit: const Money(500000, Currency.egp),
    );

    await tester.pumpWidget(
      withProviders(
        _app(const MoneyPage()),
        settings: settings,
        finance: finance,
      ),
    );
    await tester.pumpAndSettle();

    final tools = find.byKey(const ValueKey('money-tools'));
    await tester.ensureVisible(tools);
    await tester.pumpAndSettle();

    // 1,200.00 used of a 5,000.00 limit, stated as capacity.
    expect(find.textContaining('1,200.00'), findsWidgets);
    expect(find.textContaining('5,000.00'), findsWidgets);
  });

  testWidgets('a card and its limit are added in one flow', (tester) async {
    final settings = _settings();
    await settings.load();
    final finance = await _finance(settings);

    await tester.pumpWidget(
      withProviders(
        _app(const CreditPage()),
        settings: settings,
        finance: finance,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('credit-add-card')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'ماستر');
    await tester.enterText(find.byType(TextField).at(1), '8000');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    final card = finance.accounts.single;
    expect(card.name, 'ماستر');
    expect(card.type, AccountType.liability);
    expect(card.creditLimit?.amount, 800000);
  });

  testWidgets('an empty card is deleted outright', (tester) async {
    final settings = _settings();
    await settings.load();
    final finance = await _finance(settings);
    final card = await finance.createAccount(
      name: 'Visa',
      type: AccountType.liability,
    );

    await tester.pumpWidget(
      withProviders(
        _app(const CreditPage()),
        settings: settings,
        finance: finance,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ValueKey('credit-menu-${card.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف الحساب'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();

    expect(finance.accounts.where((a) => a.id == card.id), isEmpty);
  });

  testWidgets('a card with history is archived, not erased', (tester) async {
    final settings = _settings();
    await settings.load();
    final finance = await _finance(settings);
    final card = await finance.createAccount(
      name: 'Visa',
      type: AccountType.liability,
      openingBalance: const Money(-50000, Currency.egp),
    );
    await finance.addExpense(
      accountId: card.id,
      categoryId: 'cat-expense',
      amountMinorUnits: 25000,
    );

    await tester.pumpWidget(
      withProviders(
        _app(const CreditPage()),
        settings: settings,
        finance: finance,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ValueKey('credit-menu-${card.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف الحساب'));
    await tester.pumpAndSettle();

    // The ledger keeps its history: the card is archived, and the app says so
    // before anything happens.
    expect(find.textContaining('أرشفة'), findsWidgets);
    await tester.tap(find.text('أرشفة بدلاً من ذلك'));
    await tester.pumpAndSettle();

    final archived = finance.accounts.firstWhere((a) => a.id == card.id);
    expect(archived.archived, isTrue);
  });

  testWidgets('a limit can be set from the credit screen', (tester) async {
    final settings = _settings();
    await settings.load();
    final finance = await _finance(settings);
    final card = await finance.createAccount(
      name: 'Visa',
      type: AccountType.liability,
      openingBalance: const Money(-120000, Currency.egp),
    );

    await tester.pumpWidget(
      withProviders(
        _app(const CreditPage()),
        settings: settings,
        finance: finance,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('credit-empty')).evaluate().isEmpty,
      isTrue,
    );

    await tester.tap(find.byKey(ValueKey('credit-set-limit-${card.id}')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '5000');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    final updated = finance.accounts.firstWhere((a) => a.id == card.id);
    expect(updated.creditLimit?.amount, 500000);
  });
}
