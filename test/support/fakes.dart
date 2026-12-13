import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/domain/entities/commitment.dart';
import 'package:qrsh/features/finance/domain/entities/asset.dart';
import 'package:qrsh/features/finance/domain/entities/asset_contribution.dart';
import 'package:qrsh/features/finance/domain/entities/category.dart';
import 'package:qrsh/features/finance/domain/entities/money.dart';
import 'package:qrsh/features/finance/domain/entities/net_worth_snapshot.dart';
import 'package:qrsh/features/finance/domain/entities/transaction.dart';
import 'package:qrsh/features/finance/domain/repositories/asset_repository.dart';
import 'package:qrsh/features/finance/domain/repositories/finance_repository.dart';
import 'package:qrsh/features/finance/finance_service.dart';
import 'package:qrsh/features/gamification/domain/gamification.dart';
import 'package:qrsh/features/gamification/domain/repositories/gamification_repository.dart';

/// In-memory financial persistence for tests that need a service and no
/// database.
///
/// It implements the repository contract, not the ledger: the arithmetic still
/// runs through the real domain use cases and [FinanceService]. A screen test
/// therefore exercises the same code the app runs, with none of SQLite's cost.
class FakeFinanceRepository implements FinanceRepository {
  final Map<String, Account> accounts = {};
  final Map<String, Category> categories = {};
  final Map<String, Transaction> transactions = {};
  final Map<String, NetWorthSnapshot> snapshots = {};

  @override
  Future<List<Account>> getAccounts() async => accounts.values.toList();

  @override
  Future<Account?> findAccount(String id) async => accounts[id];

  @override
  Future<void> saveAccount(Account account) async {
    accounts[account.id] = account;
  }

  @override
  Future<void> updateAccount(Account account) async {
    accounts[account.id] = account;
  }

  @override
  Future<void> archiveAccount(String id, {required bool archived}) async {
    final existing = accounts[id];
    if (existing == null) return;
    accounts[id] = Account(
      id: existing.id,
      name: existing.name,
      type: existing.type,
      kind: existing.kind,
      currency: existing.currency,
      openingBalance: existing.openingBalance,
      archived: archived,
      createdAt: existing.createdAt,
    );
  }

  @override
  Future<void> deleteAccount(String id) async {
    accounts.remove(id);
  }

  @override
  Future<int> countTransactionsForAccount(String id) async => transactions
      .values
      .where((t) => t.accountId == id || t.counterpartAccountId == id)
      .length;

  @override
  Future<List<Category>> getCategories() async => categories.values.toList();

  @override
  Future<Category?> findCategory(String id) async => categories[id];

  @override
  Future<void> saveCategory(Category category) async {
    categories[category.id] = category;
  }

  @override
  Future<void> deleteCategory(String id) async {
    categories.remove(id);
  }

  @override
  Future<List<Transaction>> getTransactions() async =>
      transactions.values.toList()..sort((a, b) => a.date.compareTo(b.date));

  @override
  Future<Transaction?> findTransaction(String id) async => transactions[id];

  @override
  Future<void> saveTransaction(Transaction transaction) async {
    transactions[transaction.id] = transaction;
  }

  @override
  Future<void> updateTransaction(Transaction transaction) async {
    transactions[transaction.id] = transaction;
  }

  @override
  Future<void> deleteTransaction(String id) async {
    transactions.remove(id);
  }

  @override
  Future<void> saveTransactionGroup(List<Transaction> group) async {
    for (final transaction in group) {
      transactions[transaction.id] = transaction;
    }
  }

  @override
  Future<void> seedDefaultCategories() async {
    if (categories.isNotEmpty) return;
    final now = DateTime(2026, 1, 1);
    for (final entry in const {
      'cat-income': ('Income', CategoryType.income),
      'cat-expense': ('Expense', CategoryType.expense),
      'cat-transfer': ('Transfer', CategoryType.transfer),
      'cat-fee': ('Fee', CategoryType.fee),
    }.entries) {
      categories[entry.key] = Category(
        id: entry.key,
        name: entry.value.$1,
        type: entry.value.$2,
        createdAt: now,
      );
    }
  }

  final Map<String, Commitment> commitments = {};

  @override
  Future<List<Commitment>> getCommitments() async =>
      commitments.values.toList();

  @override
  Future<void> saveCommitment(Commitment commitment) async {
    commitments[commitment.id] = commitment;
  }

  @override
  Future<void> updateCommitment(Commitment commitment) async {
    commitments[commitment.id] = commitment;
  }

  @override
  Future<void> deleteCommitment(String id) async {
    commitments.remove(id);
  }

  @override
  Future<void> saveNetWorthSnapshot(NetWorthSnapshot snapshot) async {
    snapshots[snapshot.dayKey] = snapshot;
  }

  @override
  Future<List<NetWorthSnapshot>> getNetWorthSnapshots({int limit = 30}) async {
    final ordered = snapshots.values.toList()
      ..sort((a, b) => a.capturedAt.compareTo(b.capturedAt));
    return ordered.length <= limit
        ? ordered
        : ordered.sublist(ordered.length - limit);
  }
}

/// In-memory asset persistence for the same purpose.
class FakeAssetRepository implements AssetRepository {
  final Map<String, Asset> assets = {};
  final List<AssetValuation> valuations = [];
  final List<AssetContribution> contributions = [];

  @override
  Future<List<Asset>> getAssets() async => assets.values.toList();

  @override
  Future<Asset?> findAsset(String id) async => assets[id];

  @override
  Future<void> saveAsset(Asset asset) async {
    assets[asset.id] = asset;
  }

  @override
  Future<void> updateAsset(Asset asset) async {
    assets[asset.id] = asset;
  }

  @override
  Future<void> archiveAsset(String id, {required bool archived}) async {
    final existing = assets[id];
    if (existing == null) return;
    assets[id] = Asset(
      id: existing.id,
      name: existing.name,
      type: existing.type,
      quantityScaled: existing.quantityScaled,
      unit: existing.unit,
      purchaseCost: existing.purchaseCost,
      purchaseDate: existing.purchaseDate,
      notes: existing.notes,
      archived: archived,
      createdAt: existing.createdAt,
    );
  }

  @override
  Future<void> deleteAsset(String id) async {
    assets.remove(id);
  }

  @override
  Future<List<AssetValuation>> getValuations() async => List.of(valuations);

  @override
  Future<List<AssetValuation>> getValuationsForAsset(String assetId) async =>
      valuations.where((v) => v.assetId == assetId).toList();

  @override
  Future<AssetValuation?> findValuation(
    String assetId,
    DateTime valuedAt,
  ) async {
    for (final valuation in valuations) {
      if (valuation.assetId == assetId && valuation.valuedAt == valuedAt) {
        return valuation;
      }
    }
    return null;
  }

  @override
  Future<void> saveValuation(AssetValuation valuation) async {
    valuations.add(valuation);
  }

  @override
  Future<List<AssetContribution>> getContributions() async =>
      List.of(contributions);

  @override
  Future<List<AssetContribution>> getContributionsForAsset(
    String assetId,
  ) async => contributions.where((c) => c.assetId == assetId).toList();

  @override
  Future<void> saveContribution(AssetContribution contribution) async {
    contributions.add(contribution);
  }
}

/// In-memory progression persistence.
class FakeGamificationRepository implements GamificationRepository {
  final List<XpEvent> events = [];
  final List<AchievementUnlock> unlocks = [];

  @override
  Future<List<XpEvent>> getXpEvents() async => List.of(events);

  @override
  Future<List<AchievementUnlock>> getUnlocks() async => List.of(unlocks);

  @override
  Future<bool> recordXpEvent(XpEvent event) async {
    if (events.any((e) => e.eventKey == event.eventKey)) return false;
    events.add(event);
    return true;
  }

  @override
  Future<bool> unlockAchievement(AchievementUnlock unlock) async {
    if (unlocks.any((u) => u.achievementId == unlock.achievementId)) {
      return false;
    }
    unlocks.add(unlock);
    return true;
  }
}

/// A service over the in-memory repositories: no database, no file system.
Future<({FinanceService service, AppSettingsController settings})>
fakeFinanceService({
  bool demoData = false,
  FakeFinanceRepository? repository,
  FakeAssetRepository? assetRepository,
  FakeGamificationRepository? gamificationRepository,
}) async {
  final settings = AppSettingsController(
    storage: InMemorySettingsStorage({
      AppSettingsController.demoKey: demoData ? 'true' : 'false',
      AppSettingsController.localeKey: 'en',
    }),
  );
  // Load first: without it the controller keeps the build's default, which is
  // demonstration data on in a debug build.
  await settings.load();
  final service = FinanceService.withRepositories(
    settings: settings,
    repository: repository ?? FakeFinanceRepository(),
    assetRepository: assetRepository ?? FakeAssetRepository(),
    gamificationRepository:
        gamificationRepository ?? FakeGamificationRepository(),
  );
  return (service: service, settings: settings);
}

/// An account to seed the fake with.
Account fakeAccount({
  String id = 'acc-cash',
  String name = 'Cash',
  AccountType type = AccountType.cash,
  AccountKind kind = AccountKind.asset,
  int openingMinorUnits = 0,
  bool archived = false,
}) {
  return Account(
    id: id,
    name: name,
    type: type,
    kind: kind,
    openingBalance: Money(openingMinorUnits, Currency.egp),
    archived: archived,
    createdAt: DateTime(2026, 1, 1),
  );
}
