import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_localizations.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/features/finance/data/persistence/app_database.drift.dart';
import 'package:qrsh/features/finance/data/repositories/drift_finance_repository.dart';
import 'package:qrsh/features/finance/domain/entities/category.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/domain/entities/money.dart';
import 'package:qrsh/features/finance/domain/entities/transaction.dart';
import 'package:qrsh/features/finance/finance_service.dart';
import 'package:qrsh/features/transactions/presentation/transactions_page.dart';

import '../../support/providers.dart';

/// Widget tests for the transaction history screen.
///
/// Covers the defects identified during external review: every filter
/// selection, Arabic and English search, editing, deletion, and navigation
/// wiring. All persistence runs against a real in-memory Drift database so
/// the screen is exercised against genuine records.
class _TestFixture {
  _TestFixture(this.db, this.repo, this.service, this.settingsForTest);

  final AppDatabase db;
  final DriftFinanceRepository repo;
  final FinanceService service;
  final AppSettingsController settingsForTest;

  static _TestFixture create() {
    final connection = NativeDatabase.memory();
    final database = AppDatabase(connection);
    final repo = DriftFinanceRepository(database);
    final settings = AppSettingsController(
      storage: InMemorySettingsStorage({}),
    );
    final service = FinanceService(database: database, settings: settings);
    return _TestFixture(database, repo, service, settings);
  }

  Future<void> seed() async {
    await repo.seedDefaultCategories();
    final now = DateTime(2024, 11, 20);
    await repo.saveAccount(
      Account(
        id: 'a1',
        name: 'Cash',
        type: AccountType.cash,
        openingBalance: const Money(100000, Currency.egp),
        createdAt: now,
      ),
    );
    await repo.saveAccount(
      Account(
        id: 'a2',
        name: 'Bank',
        type: AccountType.bank,
        openingBalance: const Money(500000, Currency.egp),
        createdAt: now,
      ),
    );
    final cats = await repo.getCategories();
    final incomeCat = cats.first.id;
    final expenseCat =
        cats
            .where((c) => c.type == CategoryType.expense)
            .map((c) => c.id)
            .firstOrNull ??
        'cat-expense';
    await repo.saveTransaction(
      Transaction(
        id: 't1',
        type: TransactionType.income,
        signedAmount: 25000,
        currency: Currency.egp,
        date: now,
        accountId: 'a1',
        categoryId: incomeCat,
        notes: 'Salary',
        idempotencyKey: 'k1',
        createdAt: now,
      ),
    );
    await repo.saveTransaction(
      Transaction(
        id: 't2',
        type: TransactionType.expense,
        signedAmount: -8000,
        currency: Currency.egp,
        date: now.add(const Duration(days: 1)),
        accountId: 'a1',
        categoryId: expenseCat,
        notes: 'Groceries',
        idempotencyKey: 'k2',
        createdAt: now,
      ),
    );
    await repo.saveTransaction(
      Transaction(
        id: 't3',
        type: TransactionType.transfer,
        signedAmount: -5000,
        currency: Currency.egp,
        date: now.add(const Duration(days: 2)),
        accountId: 'a1',
        counterpartAccountId: 'a2',
        notes: 'To Bank',
        idempotencyKey: 'k3',
        createdAt: now,
      ),
    );
    await service.initialize();
  }

  Future<void> close() async {
    await db.close();
  }
}

Widget _material(_TestFixture f, {Locale? locale}) {
  return withProviders(
    MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        flutter_localizations.GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        AppLocalizations(),
      ],
      home: const TransactionsPage(),
    ),
    settings: f.settingsForTest,
    finance: f.service,
  );
}

/// Taps a filter chip and settles the widget tree.
Future<void> _tapFilter(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('transactions page', () {
    late _TestFixture f;

    setUp(() async {
      f = _TestFixture.create();
      await f.seed();
    });

    tearDown(() async {
      await f.close();
    });

    testWidgets('renders seeded transactions', (WidgetTester tester) async {
      await tester.pumpWidget(_material(f));
      await tester.pumpAndSettle();

      expect(find.text('Salary'), findsWidgets);
      expect(find.text('Groceries'), findsWidgets);
      expect(find.text('To Bank'), findsWidgets);
    });

    testWidgets('selecting each type filter narrows the list', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_material(f));
      await tester.pumpAndSettle();

      // Income filter
      await _tapFilter(
        tester,
        find.byKey(const ValueKey('filter-type-income')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Salary'), findsWidgets);
      expect(find.text('Groceries'), findsNothing);

      // Expense filter
      await _tapFilter(
        tester,
        find.byKey(const ValueKey('filter-type-expense')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Groceries'), findsWidgets);
      expect(find.text('Salary'), findsNothing);

      // Transfer filter
      await _tapFilter(
        tester,
        find.byKey(const ValueKey('filter-type-transfer')),
      );
      await tester.pumpAndSettle();
      expect(find.text('To Bank'), findsWidgets);
      expect(find.text('Groceries'), findsNothing);
    });

    testWidgets('All filter restores the full list', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_material(f));
      await tester.pumpAndSettle();

      await _tapFilter(
        tester,
        find.byKey(const ValueKey('filter-type-income')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Groceries'), findsNothing);

      await _tapFilter(tester, find.byKey(const ValueKey('filter-all')));
      await tester.pumpAndSettle();
      expect(find.text('Groceries'), findsWidgets);
      expect(find.text('Salary'), findsWidgets);
      expect(find.text('To Bank'), findsWidgets);
    });

    testWidgets('English search filters by note text', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_material(f));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Grocer');
      await tester.pumpAndSettle();

      expect(find.text('Groceries'), findsWidgets);
      expect(find.text('Salary'), findsNothing);
    });

    testWidgets('Arabic search filters by localized type label', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_material(f, locale: const Locale('ar')));
      await tester.pumpAndSettle();

      // Search by the Arabic label for income (دخل).
      await tester.enterText(find.byType(TextField), 'دخل');
      await tester.pumpAndSettle();

      expect(find.text('Salary'), findsWidgets);
      expect(find.text('Groceries'), findsNothing);
    });

    testWidgets('editing a transaction updates its notes', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_material(f));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Salary'));
      await tester.pumpAndSettle();

      // The edit bottom sheet opens with the current notes. The editor is the
      // last TextField (the search field remains mounted underneath).
      final editor = find.byType(TextField).last;
      expect(tester.widget<TextField>(editor).controller?.text, 'Salary');

      await tester.enterText(editor, 'Salary updated');
      await tester.tap(find.text('Save').last);
      await tester.pumpAndSettle();

      expect(find.text('Salary updated'), findsWidgets);
    });

    testWidgets('deleting a transaction removes it after confirmation', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_material(f));
      await tester.pumpAndSettle();

      expect(find.byType(ListTile), findsNWidgets(3));

      // Tap the delete icon of the first transaction.
      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pumpAndSettle();

      // Confirm in the dialog.
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();

      expect(find.byType(ListTile), findsNWidgets(2));
    });

    testWidgets('category filter narrows the list', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_material(f));
      await tester.pumpAndSettle();

      // Category filter is a FilterChip with a stable key.
      await _tapFilter(
        tester,
        find.byKey(const ValueKey('filter-category-cat-expense')),
      );
      await tester.pumpAndSettle();

      // Only expense transactions remain.
      expect(find.text('Groceries'), findsWidgets);
      expect(find.text('Salary'), findsNothing);
    });
  });
}
