import 'package:drift/native.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/features/finance/data/persistence/app_database.drift.dart';
import 'package:qrsh/features/finance/data/repositories/drift_finance_repository.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/domain/entities/money.dart';
import 'package:qrsh/features/finance/finance_service.dart';

/// Shared in-memory harness for financial core tests.
///
/// Every fixture owns exactly one [AppDatabase] backed by an in-memory SQLite
/// connection, the real [DriftFinanceRepository] and a [FinanceService] built
/// on top of them. Tests therefore exercise the genuine persistence and
/// service layers rather than mocks.
class FinanceTestFixture {
  FinanceTestFixture._({
    required this.database,
    required this.repository,
    required this.settings,
    required this.service,
  });

  final AppDatabase database;
  final DriftFinanceRepository repository;
  final AppSettingsController settings;
  final FinanceService service;

  bool _disposed = false;

  static FinanceTestFixture create() {
    final database = AppDatabase(NativeDatabase.memory());
    final repository = DriftFinanceRepository(database);
    final settings = AppSettingsController(storage: InMemorySettingsStorage());
    final service = FinanceService(database: database, settings: settings);
    return FinanceTestFixture._(
      database: database,
      repository: repository,
      settings: settings,
      service: service,
    );
  }

  /// Persists an account directly through the repository.
  Future<Account> seedAccount({
    required String id,
    String name = 'Cash',
    AccountType type = AccountType.cash,
    AccountKind kind = AccountKind.asset,
    Currency currency = Currency.egp,
    int openingMinorUnits = 0,
    bool archived = false,
  }) async {
    final account = Account(
      id: id,
      name: name,
      type: type,
      kind: kind,
      currency: currency,
      openingBalance: Money(openingMinorUnits, currency),
      archived: archived,
      createdAt: DateTime(2026, 1, 1),
    );
    await repository.saveAccount(account);
    return account;
  }

  /// Releases the service (which closes the database) and the settings
  /// controller. Awaiting this guarantees the database is fully closed before
  /// the next test opens another instance. Safe to call more than once.
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await service.close();
    settings.dispose();
  }
}
