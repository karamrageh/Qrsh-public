import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/features/finance/data/persistence/app_database.drift.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/finance_service.dart';

AppSettingsController _settings() => AppSettingsController(
  storage: InMemorySettingsStorage({
    AppSettingsController.onboardingKey: 'true',
    AppSettingsController.demoKey: 'false',
  }),
);

void main() {
  test('a real account produces one snapshot for the day', () async {
    final settings = _settings();
    await settings.load();
    final finance = FinanceService(
      database: AppDatabase(NativeDatabase.memory()),
      settings: settings,
    );
    addTearDown(finance.close);

    await finance.initialize();
    // Nothing recorded yet, so nothing invented.
    expect(finance.netWorthSnapshots, isEmpty);

    await finance.createAccount(name: 'Cash', type: AccountType.cash);

    expect(finance.netWorthSnapshots, hasLength(1));
    expect(
      finance.netWorthSnapshots.single.netWorth.amount,
      finance.summary.netWorth.amount,
    );
  });

  test('a second write on the same day replaces rather than appends', () async {
    final settings = _settings();
    await settings.load();
    final finance = FinanceService(
      database: AppDatabase(NativeDatabase.memory()),
      settings: settings,
    );
    addTearDown(finance.close);

    await finance.initialize();
    await finance.createAccount(name: 'Cash', type: AccountType.cash);
    await finance.createAccount(name: 'Bank', type: AccountType.bank);

    // One row per calendar day, however often the summary recomputes.
    expect(finance.netWorthSnapshots, hasLength(1));
  });

  test('demo mode never records a fabricated figure', () async {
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
    expect(finance.netWorthSnapshots, isEmpty);
  });
}
