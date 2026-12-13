import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../core/localization/app_finance_format.dart';
import '../../core/settings/app_settings_controller.dart';
import '../gamification/data/drift_gamification_repository.dart';
import '../gamification/domain/gamification.dart';
import '../gamification/domain/repositories/gamification_repository.dart';
import 'domain/entities/account.dart';
import 'domain/entities/asset.dart';
import 'domain/entities/commitment.dart';
import 'domain/ledger/commitment_ledger.dart';
import 'domain/entities/category.dart';
import 'domain/entities/money.dart';
import 'domain/entities/asset_contribution.dart';
import 'domain/entities/net_worth_snapshot.dart';
import 'domain/finance_errors.dart';
import 'domain/entities/transaction.dart';
import 'domain/ledger/finance_ledger.dart';
import 'domain/repositories/asset_repository.dart';
import 'domain/repositories/finance_repository.dart';
import 'domain/usecases/asset_operations.dart';
import 'domain/usecases/finance_operations.dart';
import '../../core/persistence/app_database.dart';
import '../../core/persistence/app_database_factory.dart';
import 'data/repositories/drift_asset_repository.dart';
import 'data/repositories/drift_finance_repository.dart';

/// Outcome of a requested permanent account deletion.
enum AccountDeletionResult {
  /// The account was deleted because no transaction references it.
  deleted,

  /// Deletion was refused because ledger history references the account.
  /// The account and its history remain untouched; archive it instead.
  blockedByHistory,

  /// No account exists with the requested id.
  notFound,
}

/// Application-level financial service.
///
/// Owns the durable [AppDatabase] connection and the [FinanceRepository],
/// exposes reactive state to the UI, and orchestrates all financial operations
/// through the domain use cases. This is the single integration point between
/// the presentation layer and the persistence layer.
///
/// Demo mode is fully isolated: when [AppSettingsController.demoData] is true
/// the service returns clearly-labelled demonstration data and never writes to
/// or reports real user records as genuine.
class FinanceService extends ChangeNotifier {
  /// Constructs a [FinanceService] backed by a single [AppDatabase] instance.
  factory FinanceService({
    AppDatabase? database,
    required AppSettingsController settings,
  }) {
    final db = database ?? FinanceDatabaseFactory.create();
    return FinanceService._(
      database: db,
      settings: settings,
      repository: DriftFinanceRepository(db),
      assetRepository: DriftAssetRepository(db),
      gamificationRepository: DriftGamificationRepository(db),
    );
  }

  /// Constructs a [FinanceService] over supplied repository contracts, with no
  /// database at all.
  ///
  /// This is the seam a test uses to exercise a screen without SQLite, and the
  /// shape a remote backend would take: the service depends on the contracts,
  /// never on Drift.
  factory FinanceService.withRepositories({
    required AppSettingsController settings,
    required FinanceRepository repository,
    required AssetRepository assetRepository,
    required GamificationRepository gamificationRepository,
  }) {
    return FinanceService._(
      database: null,
      settings: settings,
      repository: repository,
      assetRepository: assetRepository,
      gamificationRepository: gamificationRepository,
    );
  }

  FinanceService._({
    required AppDatabase? database,
    required this.settings,
    required FinanceRepository repository,
    required AssetRepository assetRepository,
    required GamificationRepository gamificationRepository,
  }) : _db = database,
       _repo = repository,
       _assetRepo = assetRepository,
       _gamificationRepo = gamificationRepository;

  final AppSettingsController settings;
  final AppDatabase? _db;
  final FinanceRepository _repo;
  final AssetRepository _assetRepo;
  final GamificationRepository _gamificationRepo;

  // Domain use cases, constructed against the repository on demand.
  AddIncome get _addIncome => AddIncome(_repo);
  AddExpense get _addExpense => AddExpense(_repo);
  AddFee get _addFee => AddFee(_repo);
  AddTransfer get _addTransfer => AddTransfer(_repo);
  AddBorrowing get _addBorrowing => AddBorrowing(_repo);
  AddRepayment get _addRepayment => AddRepayment(_repo);
  CreateAccount get _createAccount => CreateAccount(_repo);
  CreateAsset get _createAsset => CreateAsset(_assetRepo);
  UpdateAsset get _updateAsset => UpdateAsset(_assetRepo);
  RecordAssetValuation get _recordAssetValuation =>
      RecordAssetValuation(_assetRepo);

  AppDatabase? get database => _db;
  FinanceRepository get repository => _repo;

  // -- Reactive state --------------------------------------------------------
  List<Account> _accounts = const [];
  List<Category> _categories = const [];
  List<Transaction> _transactions = const [];
  List<Asset> _assets = const [];
  List<AssetValuation> _valuations = const [];
  List<AssetContribution> _contributions = const [];
  List<Commitment> _commitments = const [];
  List<NetWorthSnapshot> _snapshots = const [];
  List<XpEvent> _xpEvents = const [];
  List<AchievementUnlock> _achievementUnlocks = const [];
  FinanceSummary _summary = const FinanceSummary(
    totalAssets: Money(0, Currency.egp),
    totalLiabilities: Money(0, Currency.egp),
    netWorth: Money(0, Currency.egp),
    availableLiquidFunds: Money(0, Currency.egp),
    monthlyIncome: Money(0, Currency.egp),
    monthlyExpenses: Money(0, Currency.egp),
    netCashFlow: Money(0, Currency.egp),
  );
  bool _loading = true;
  bool _initialized = false;

  List<Account> get accounts => _accounts;
  List<Category> get categories => _categories;
  List<Transaction> get transactions => _transactions;
  List<Asset> get assets => _assets;
  List<AssetValuation> get valuations => _valuations;

  /// Money put into assets, as recorded facts.
  List<AssetContribution> get contributions => _contributions;

  /// Known future outflows. Never part of net worth; see [Commitment].
  List<Commitment> get commitments => _commitments;

  /// What the user was worth on recent days, oldest first. Drawn from stored
  /// rows, never recomputed: a past net worth cannot be derived from accounts
  /// that have moved since.
  List<NetWorthSnapshot> get netWorthSnapshots => _snapshots;
  List<XpEvent> get xpEvents => _xpEvents;
  List<AchievementUnlock> get achievementUnlocks => _achievementUnlocks;
  FinanceSummary get summary => _summary;
  bool get isLoading => _loading;
  bool get isInitialized => _initialized;

  /// Total XP is always the sum of the persisted event log.
  int get totalXp => _xpEvents.fold(0, (sum, event) => sum + event.xp);

  LevelProgress get levelProgress => LevelSystem.progressFor(totalXp);

  bool isAchievementUnlocked(String id) =>
      _achievementUnlocks.any((unlock) => unlock.achievementId == id);

  List<Asset> get activeAssets =>
      _assets.where((asset) => !asset.archived).toList(growable: false);

  /// Latest valuation records keyed by asset id, for compact UI display.
  Map<String, AssetValuation> get latestValuations {
    final result = <String, AssetValuation>{};
    for (final asset in _assets) {
      final latest = AssetLedger.latestValuation(asset, _valuations);
      if (latest != null) result[asset.id] = latest;
    }
    return result;
  }

  Money currentValueOf(Asset asset) =>
      AssetLedger.currentValue(asset, _valuations);

  /// Accounts that are still active. Archived accounts remain in the database
  /// (and in historical transactions) but must not appear in pickers or in
  /// current balance / net-worth totals.
  List<Account> get activeAccounts =>
      _accounts.where((account) => !account.archived).toList(growable: false);

  /// Number of loaded ledger rows that reference [id] as the primary or
  /// counterpart account. The repository re-checks this before deleting.
  int transactionCountForAccount(String id) => _transactions
      .where((t) => t.accountId == id || t.counterpartAccountId == id)
      .length;

  /// The derived balance for each account, keyed by account id.
  Map<String, Money> get accountBalances => {
    for (final a in _accounts) a.id: FinanceLedger.balanceOf(a, _transactions),
  };

  /// Loads accounts, categories, transactions and computes the ledger summary
  /// for the current month.
  ///
  /// Demo isolation: this method only loads the *real* database. It never seeds
  /// or writes demonstration accounts/transactions, so enabling demo mode (a
  /// presentational overlay) cannot create, modify or delete a real user
  /// record. The only seed performed is the idempotent structural default
  /// category set, which is required for the app to function and which never
  /// overwrites existing user data.
  Future<void> initialize() async {
    if (_initialized) return;
    _loading = true;
    notifyListeners();
    try {
      await _repo.seedDefaultCategories();
      _accounts = await _repo.getAccounts();
      _categories = await _repo.getCategories();
      _transactions = await _repo.getTransactions();
      _assets = await _assetRepo.getAssets();
      _valuations = await _assetRepo.getValuations();
      _contributions = await _assetRepo.getContributions();
      _xpEvents = await _gamificationRepo.getXpEvents();
      _achievementUnlocks = await _gamificationRepo.getUnlocks();
      _commitments = await _repo.getCommitments();
      final now = DateTime.now();
      _summary = FinanceLedger.summary(
        _accounts,
        _transactions,
        DateTime(now.year, now.month, 1),
        assets: _assets,
        valuations: _valuations,
        commitments: _commitments,
      );
      await _recordSnapshot();
      _snapshots = await _repo.getNetWorthSnapshots();
      _initialized = true;
    } catch (_) {
      // A persistence failure must not crash the app. Leave state empty and
      // let the UI show the empty state; the user can retry.
      _initialized = true;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Recomputes the summary after a write operation.
  Future<void> _refresh() async {
    _accounts = await _repo.getAccounts();
    _transactions = await _repo.getTransactions();
    _assets = await _assetRepo.getAssets();
    _valuations = await _assetRepo.getValuations();
    _contributions = await _assetRepo.getContributions();
    _xpEvents = await _gamificationRepo.getXpEvents();
    _achievementUnlocks = await _gamificationRepo.getUnlocks();
    _commitments = await _repo.getCommitments();
    final now = DateTime.now();
    _summary = FinanceLedger.summary(
      _accounts,
      _transactions,
      DateTime(now.year, now.month, 1),
      assets: _assets,
      valuations: _valuations,
      commitments: _commitments,
    );
    await _recordSnapshot();
    _snapshots = await _repo.getNetWorthSnapshots();
    notifyListeners();
  }

  /// Writes today's reading, once per day.
  ///
  /// Skipped in demo mode, because demo figures are fabricated and would poison
  /// a real history, and skipped while there is nothing recorded, because an
  /// empty database is not a net worth of zero.
  Future<void> _recordSnapshot() async {
    if (demoMode) return;
    if (_accounts.isEmpty && _transactions.isEmpty && _assets.isEmpty) return;
    final now = DateTime.now();
    await _repo.saveNetWorthSnapshot(
      NetWorthSnapshot(
        dayKey: NetWorthSnapshot.dayKeyFor(now),
        capturedAt: now,
        netWorth: _summary.netWorth,
        totalAssets: _summary.totalAssets,
        totalLiabilities: _summary.totalLiabilities,
        totalCommitments: _summary.totalCommitments,
      ),
    );
  }

  /// Records a known future outflow. It never enters net worth; it reduces
  /// what is available after commitments, which is the figure that answers
  /// "can I spend this".
  Future<Commitment> addCommitment({
    required String label,
    required Money amount,
    required CommitmentKind kind,
    DateTime? dueDate,
    bool recurring = false,
  }) async {
    final commitment = Commitment(
      id: const Uuid().v4(),
      label: label.trim(),
      amount: amount,
      kind: kind,
      dueDate: dueDate,
      recurring: recurring,
    );
    await _repo.saveCommitment(commitment);
    await _refresh();
    return commitment;
  }

  Future<void> updateCommitment(Commitment commitment) async {
    await _repo.updateCommitment(commitment);
    await _refresh();
  }

  Future<void> deleteCommitment(String id) async {
    await _repo.deleteCommitment(id);
    await _refresh();
  }

  /// Commitments falling due in the month containing [month].
  List<Commitment> commitmentsDueIn(DateTime month) =>
      CommitmentLedger.dueInMonth(_commitments, month);

  /// Awards a first-time XP event exactly once. The persisted event key is
  /// unique, so repeated operations never duplicate XP or unlocks.
  Future<void> _award(String eventKey) async {
    final xp = XpRules.xpFor(eventKey);
    if (xp == null) return;
    final now = DateTime.now();
    final inserted = await _gamificationRepo.recordXpEvent(
      XpEvent(
        id: newId(),
        eventKey: eventKey,
        xp: xp,
        source: eventKey,
        occurredAt: now,
        createdAt: now,
      ),
    );
    if (!inserted) return;
    final achievement = AchievementCatalog.forEvent(eventKey);
    if (achievement == null) return;
    await _gamificationRepo.unlockAchievement(
      AchievementUnlock(
        achievementId: achievement.id,
        xpAwarded: xp,
        unlockedAt: now,
        createdAt: now,
      ),
    );
  }

  // -- Accounts ---------------------------------------------------------------
  Future<Account> createAccount({
    required String name,
    required AccountType type,
    Currency currency = Currency.egp,
    Money openingBalance = const Money(0, Currency.egp),
    AccountKind? kind,
    Money? creditLimit,
  }) async {
    final account = await _createAccount.call(
      name: name,
      type: type,
      kind: kind,
      currency: currency,
      openingBalance: openingBalance,
      creditLimit: creditLimit,
    );
    await _award(XpEventKeys.firstAccount);
    await _refresh();
    return account;
  }

  Future<void> archiveAccount(String id, {required bool archived}) async {
    await _repo.archiveAccount(id, archived: archived);
    await _refresh();
  }

  /// Updates editable account metadata. The opening balance and creation date
  /// are intentionally immutable so historical derived balances cannot change
  /// retroactively.
  ///
  /// Selecting [AccountType.liability] always yields [AccountKind.liability].
  /// Every other type preserves the account's existing kind, so a custom
  /// account that was explicitly declared a liability stays a liability when
  /// it is renamed or re-typed.
  Future<Account> updateAccount({
    required String id,
    required String name,
    required AccountType type,
    Money? creditLimit,
    bool clearCreditLimit = false,
  }) async {
    final existing = await _repo.findAccount(id);
    if (existing == null) {
      throw ArgumentError('Account not found: $id');
    }
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Account name must not be empty');
    }
    final kind = type == AccountType.liability
        ? AccountKind.liability
        : existing.kind;
    // A limit is a ceiling on borrowing, so it only means anything on a
    // liability account; clearing it is explicit because a null argument is
    // otherwise indistinguishable from "leave it alone".
    final nextLimit = type == AccountType.liability
        ? (clearCreditLimit ? null : creditLimit ?? existing.creditLimit)
        : null;
    final updated = clearCreditLimit || nextLimit == null
        ? Account(
            id: existing.id,
            name: trimmed,
            type: type,
            kind: kind,
            currency: existing.currency,
            openingBalance: existing.openingBalance,
            creditLimit: nextLimit,
            archived: existing.archived,
            createdAt: existing.createdAt,
            updatedAt: DateTime.now(),
          )
        : existing.copyWith(
            name: trimmed,
            type: type,
            kind: kind,
            creditLimit: nextLimit,
            updatedAt: DateTime.now(),
          );
    await _repo.updateAccount(updated);
    await _refresh();
    return updated;
  }

  /// Attempts a permanent deletion. If any ledger row references the account
  /// (including as a transfer/borrowing counterpart) the deletion is refused
  /// and the caller must offer archiving instead. Financial history is never
  /// deleted or detached implicitly.
  Future<AccountDeletionResult> deleteAccount(String id) async {
    final existing = await _repo.findAccount(id);
    if (existing == null) return AccountDeletionResult.notFound;
    final historyCount = await _repo.countTransactionsForAccount(id);
    if (historyCount > 0) return AccountDeletionResult.blockedByHistory;
    try {
      await _repo.deleteAccount(id);
    } on StateError {
      // A concurrent write added history after the check above.
      return AccountDeletionResult.blockedByHistory;
    }
    await _refresh();
    return AccountDeletionResult.deleted;
  }

  // -- Assets ---------------------------------------------------------------
  Future<Asset> createAsset({
    required String name,
    required AssetType type,
    required int quantityScaled,
    required String unit,
    required Money purchaseCost,
    required DateTime purchaseDate,
    String? notes,
  }) async {
    final asset = await _createAsset.call(
      name: name,
      type: type,
      quantityScaled: quantityScaled,
      unit: unit,
      purchaseCost: purchaseCost,
      purchaseDate: purchaseDate,
      notes: notes,
    );
    await _award(XpEventKeys.firstAsset);
    await _refresh();
    return asset;
  }

  Future<Asset> updateAsset({
    required String id,
    required String name,
    required AssetType type,
    required int quantityScaled,
    required String unit,
    String? notes,
  }) async {
    final asset = await _updateAsset.call(
      id: id,
      name: name,
      type: type,
      quantityScaled: quantityScaled,
      unit: unit,
      notes: notes,
    );
    await _refresh();
    return asset;
  }

  Future<void> archiveAsset(String id, {required bool archived}) async {
    await _assetRepo.archiveAsset(id, archived: archived);
    await _refresh();
  }

  /// Deletes an asset and its own valuation history atomically. Accounts and
  /// financial transaction history are never touched.
  Future<void> deleteAsset(String id) async {
    await _assetRepo.deleteAsset(id);
    await _refresh();
  }

  Future<AssetValuation> recordValuation({
    required String assetId,
    required Money value,
    required DateTime valuedAt,
    String? notes,
  }) async {
    final valuation = await _recordAssetValuation.call(
      assetId: assetId,
      value: value,
      valuedAt: valuedAt,
      notes: notes,
    );
    await _award(XpEventKeys.firstAssetValuation);
    await _refresh();
    return valuation;
  }

  List<AssetValuation> valuationsForAsset(String assetId) => _valuations
      .where((valuation) => valuation.assetId == assetId)
      .toList(growable: false);

  List<AssetContribution> contributionsForAsset(String assetId) =>
      _contributions
          .where((contribution) => contribution.assetId == assetId)
          .toList(growable: false);

  /// Records money the user put into an asset, with the date it went in.
  ///
  /// This is a fact about the user's own action, not a valuation: it never
  /// changes the asset's current value, and a valuation never creates one.
  Future<AssetContribution> recordContribution({
    required String assetId,
    required Money amount,
    required DateTime contributedAt,
    String? note,
  }) async {
    if (amount.amount <= 0) {
      throw ArgumentError.value(amount.amount, 'amount', 'must be positive');
    }
    final now = DateTime.now();
    final contribution = AssetContribution(
      id: newId(),
      assetId: assetId,
      amount: amount,
      contributedAt: contributedAt,
      note: note,
      createdAt: now,
    );
    await _assetRepo.saveContribution(contribution);
    await _refresh();
    return contribution;
  }

  // -- Operations ---------------------------------------------------------------

  /// Refuses a write against an account that no longer exists.
  ///
  /// The ledger records what happened to real accounts. A transaction pointing
  /// at a deleted one would sit in the totals with nothing behind it, so the
  /// write is refused instead of persisted.
  Future<void> _requireAccounts(List<String> accountIds) async {
    for (final id in accountIds) {
      if (await _repo.findAccount(id) == null) {
        throw AccountNotFoundException(id);
      }
    }
  }

  Future<void> addIncome({
    required String accountId,
    required String categoryId,
    required int amountMinorUnits,
    DateTime? date,
    String notes = '',
  }) async {
    await _requireAccounts([accountId]);
    await _addIncome.call(
      accountId: accountId,
      categoryId: categoryId,
      amountMinorUnits: amountMinorUnits,
      date: date ?? DateTime.now(),
      notes: notes,
    );
    await _award(XpEventKeys.firstIncome);
    await _refresh();
  }

  Future<void> addExpense({
    required String accountId,
    required String categoryId,
    required int amountMinorUnits,
    DateTime? date,
    String notes = '',
  }) async {
    await _requireAccounts([accountId]);
    await _addExpense.call(
      accountId: accountId,
      categoryId: categoryId,
      amountMinorUnits: amountMinorUnits,
      date: date ?? DateTime.now(),
      notes: notes,
    );
    await _award(XpEventKeys.firstExpense);
    await _refresh();
  }

  Future<void> addFee({
    required String accountId,
    required String categoryId,
    required int amountMinorUnits,
    DateTime? date,
    String notes = '',
  }) async {
    await _requireAccounts([accountId]);
    await _addFee.call(
      accountId: accountId,
      categoryId: categoryId,
      amountMinorUnits: amountMinorUnits,
      date: date ?? DateTime.now(),
      notes: notes,
    );
    await _refresh();
  }

  Future<void> addTransfer({
    required String fromAccountId,
    required String toAccountId,
    required int amountMinorUnits,
    DateTime? date,
    String notes = '',
  }) async {
    await _requireAccounts([fromAccountId, toAccountId]);
    await _addTransfer.call(
      fromAccountId: fromAccountId,
      toAccountId: toAccountId,
      amountMinorUnits: amountMinorUnits,
      date: date ?? DateTime.now(),
      notes: notes,
    );
    await _award(XpEventKeys.firstTransfer);
    await _refresh();
  }

  Future<void> addBorrowing({
    required String assetAccountId,
    required String liabilityAccountId,
    required int amountMinorUnits,
    DateTime? date,
    String notes = '',
  }) async {
    await _requireAccounts([assetAccountId, liabilityAccountId]);
    await _addBorrowing.call(
      assetAccountId: assetAccountId,
      liabilityAccountId: liabilityAccountId,
      amountMinorUnits: amountMinorUnits,
      date: date ?? DateTime.now(),
      notes: notes,
    );
    await _award(XpEventKeys.firstBorrowing);
    await _refresh();
  }

  Future<void> addRepayment({
    required String assetAccountId,
    required String liabilityAccountId,
    required int amountMinorUnits,
    DateTime? date,
    String notes = '',
  }) async {
    await _requireAccounts([assetAccountId, liabilityAccountId]);
    await _addRepayment.call(
      assetAccountId: assetAccountId,
      liabilityAccountId: liabilityAccountId,
      amountMinorUnits: amountMinorUnits,
      date: date ?? DateTime.now(),
      notes: notes,
    );
    await _award(XpEventKeys.firstRepayment);
    await _refresh();
  }

  // -- Transactions --------------------------------------------------------------
  Future<void> updateTransaction(Transaction transaction) async {
    await _repo.updateTransaction(transaction);
    await _refresh();
  }

  Future<void> deleteTransaction(String id) async {
    await _repo.deleteTransaction(id);
    await _refresh();
  }

  // -- Demo mode --------------------------------------------------------------
  /// Whether the service should present demonstration data.
  bool get demoMode => settings.demoData;

  /// Demo summary used when demo mode is active. These values are clearly
  /// labelled demonstration data, never real user records.
  FinanceSummary get demoSummary => const FinanceSummary(
    totalAssets: Money(12843000, Currency.egp),
    // Rent and internet are commitments, not debts. Net worth is therefore
    // assets with nothing subtracted until a real liability exists.
    totalLiabilities: Money(0, Currency.egp),
    netWorth: Money(12843000, Currency.egp),
    availableLiquidFunds: Money(10343000, Currency.egp),
    monthlyIncome: Money(824000, Currency.egp),
    monthlyExpenses: Money(318000, Currency.egp),
    netCashFlow: Money(506000, Currency.egp),
    totalCommitments: Money(695000, Currency.egp),
  );

  /// Demo commitments. The only place fabricated commitment values live.
  ///
  /// This is the single definition of the demo's 6,950.00 of upcoming bills;
  /// DemoFinanceData no longer restates it.
  List<Commitment> get demoCommitments => [
    Commitment(
      id: 'demo-rent',
      label: 'Rent',
      amount: const Money(650000, Currency.egp),
      kind: CommitmentKind.housing,
      recurring: true,
    ),
    Commitment(
      id: 'demo-internet',
      label: 'Internet',
      amount: const Money(45000, Currency.egp),
      kind: CommitmentKind.utility,
      recurring: true,
    ),
  ];

  /// Formatted demo values for display, clearly labelled as demo.
  Map<String, String> demoValues(Locale locale, String currency) => {
    'netWorth': AppFinanceFormat.currency(
      _moneyToText(demoSummary.netWorth),
      locale: locale,
      symbol: currency,
    ),
    'totalBalance': AppFinanceFormat.currency(
      _moneyToText(demoSummary.availableLiquidFunds),
      locale: locale,
      symbol: currency,
    ),
    'income': AppFinanceFormat.currency(
      _moneyToText(demoSummary.monthlyIncome),
      locale: locale,
      symbol: currency,
    ),
    'expenses': AppFinanceFormat.currency(
      _moneyToText(demoSummary.monthlyExpenses),
      locale: locale,
      symbol: currency,
    ),
    'assets': AppFinanceFormat.currency(
      _moneyToText(demoSummary.totalAssets),
      locale: locale,
      symbol: currency,
    ),
    'liabilities': AppFinanceFormat.currency(
      _moneyToText(demoSummary.totalLiabilities),
      locale: locale,
      symbol: currency,
    ),
    'availableAfterCommitments': AppFinanceFormat.currency(
      _moneyToText(demoSummary.availableAfterCommitments),
      locale: locale,
      symbol: currency,
    ),
    'commitments': AppFinanceFormat.currency(
      _moneyToText(demoSummary.totalCommitments),
      locale: locale,
      symbol: currency,
    ),
    'liquid': AppFinanceFormat.currency(
      _moneyToText(demoSummary.availableLiquidFunds),
      locale: locale,
      symbol: currency,
    ),
    'netCashFlow': AppFinanceFormat.currency(
      _moneyToText(demoSummary.netCashFlow),
      locale: locale,
      symbol: currency,
    ),
  };

  /// Converts a [Money] amount in minor units to a major-unit string with the
  /// correct number of decimal places. Used for display formatting only;
  /// accounting always stays in integer minor units.
  static String _moneyToText(Money m) {
    final sign = m.amount < 0 ? '-' : '';
    final abs = m.amount.abs();
    final pow = Money.pow10(m.currency.decimalDigits);
    final major = abs ~/ pow;
    final minor = abs % pow;
    final minorStr = minor.toString().padLeft(m.currency.decimalDigits, '0');
    return '$sign$major.$minorStr';
  }

  bool _closed = false;

  /// Closes the underlying database, awaiting its release before notifying
  /// listeners that the service is gone. Tests should await this to avoid
  /// overlapping database instances.
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await _db?.close();
    super.dispose();
  }

  @override
  void dispose() {
    // [dispose] cannot be asynchronous. The close future is intentionally
    // started here; callers that need an ordered shutdown (for example tests
    // opening the same file again) should await [close] instead.
    if (_closed) return;
    _closed = true;
    unawaited(_db?.close());
    super.dispose();
  }
}
