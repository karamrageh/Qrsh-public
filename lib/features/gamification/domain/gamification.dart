/// Stable XP event keys. Each key can be awarded at most once because it is
/// persisted as a unique row in `xp_events`.
abstract final class XpEventKeys {
  static const String firstAccount = 'first_account';
  static const String firstIncome = 'first_income';
  static const String firstExpense = 'first_expense';
  static const String firstTransfer = 'first_transfer';
  static const String firstBorrowing = 'first_borrowing';
  static const String firstRepayment = 'first_repayment';
  static const String firstAsset = 'first_asset';
  static const String firstAssetValuation = 'first_asset_valuation';

  /// Every key, in the order a user is likely to earn them. The Journey screen
  /// uses this to name the next milestone that has not been recorded.
  static const List<String> all = [
    firstAccount,
    firstIncome,
    firstExpense,
    firstTransfer,
    firstBorrowing,
    firstRepayment,
    firstAsset,
    firstAssetValuation,
  ];
}

/// Centralized, configurable XP award table.
///
/// Values live in one place so progression tuning never requires touching
/// financial operations. Awarding is idempotent per [XpEventKeys] value.
abstract final class XpRules {
  static const int firstAccount = 50;
  static const int firstIncome = 30;
  static const int firstExpense = 30;
  static const int firstTransfer = 20;
  static const int firstBorrowing = 20;
  static const int firstRepayment = 30;
  static const int firstAsset = 50;
  static const int firstAssetValuation = 10;

  static const Map<String, int> awards = {
    XpEventKeys.firstAccount: firstAccount,
    XpEventKeys.firstIncome: firstIncome,
    XpEventKeys.firstExpense: firstExpense,
    XpEventKeys.firstTransfer: firstTransfer,
    XpEventKeys.firstBorrowing: firstBorrowing,
    XpEventKeys.firstRepayment: firstRepayment,
    XpEventKeys.firstAsset: firstAsset,
    XpEventKeys.firstAssetValuation: firstAssetValuation,
  };

  static int? xpFor(String eventKey) => awards[eventKey];
}

/// A persisted, idempotent XP award.
class XpEvent {
  const XpEvent({
    required this.id,
    required this.eventKey,
    required this.xp,
    required this.source,
    required this.occurredAt,
    required this.createdAt,
  });

  final String id;
  final String eventKey;
  final int xp;
  final String source;
  final DateTime occurredAt;
  final DateTime createdAt;
}

/// A persisted achievement unlock. Definitions stay in [AchievementCatalog].
class AchievementUnlock {
  const AchievementUnlock({
    required this.achievementId,
    required this.xpAwarded,
    required this.unlockedAt,
    required this.createdAt,
  });

  final String achievementId;
  final int xpAwarded;
  final DateTime unlockedAt;
  final DateTime createdAt;
}

/// Centralized achievement definition. `eventKey` links an achievement to the
/// qualifying XP event; `xp` is the audit value recorded on unlock.
class AchievementDefinition {
  const AchievementDefinition({required this.id, required this.eventKey});

  final String id;
  final String eventKey;

  int get xp => XpRules.xpFor(eventKey) ?? 0;
}

abstract final class AchievementCatalog {
  static const List<AchievementDefinition> all = [
    AchievementDefinition(
      id: 'account_opened',
      eventKey: XpEventKeys.firstAccount,
    ),
    AchievementDefinition(
      id: 'income_started',
      eventKey: XpEventKeys.firstIncome,
    ),
    AchievementDefinition(
      id: 'expense_tracked',
      eventKey: XpEventKeys.firstExpense,
    ),
    AchievementDefinition(
      id: 'transfer_made',
      eventKey: XpEventKeys.firstTransfer,
    ),
    AchievementDefinition(
      id: 'borrowing_tracked',
      eventKey: XpEventKeys.firstBorrowing,
    ),
    AchievementDefinition(
      id: 'repayment_made',
      eventKey: XpEventKeys.firstRepayment,
    ),
    AchievementDefinition(id: 'asset_added', eventKey: XpEventKeys.firstAsset),
    AchievementDefinition(
      id: 'asset_valued',
      eventKey: XpEventKeys.firstAssetValuation,
    ),
  ];

  static AchievementDefinition? forEvent(String eventKey) {
    for (final definition in all) {
      if (definition.eventKey == eventKey) return definition;
    }
    return null;
  }

  static AchievementDefinition? byId(String id) {
    for (final definition in all) {
      if (definition.id == id) return definition;
    }
    return null;
  }
}

/// One level band. Thresholds are centralized and cumulative.
class LevelDefinition {
  const LevelDefinition({
    required this.level,
    required this.minXp,
    required this.stageKey,
  });

  final int level;
  final int minXp;

  /// Localization key for the stage name (`stage1` … `stage5`).
  final String stageKey;
}

/// Derived level state for a total XP amount.
class LevelProgress {
  const LevelProgress({
    required this.totalXp,
    required this.level,
    required this.stageKey,
    required this.xpIntoLevel,
    required this.xpForNextLevel,
  });

  final int totalXp;
  final int level;
  final String stageKey;
  final int xpIntoLevel;

  /// XP span of the current level, or `null` at the maximum level.
  final int? xpForNextLevel;

  bool get isMaxLevel => xpForNextLevel == null;

  /// Progress within the current level, clamped to `0..1`.
  double get progress {
    final span = xpForNextLevel;
    if (span == null || span <= 0) return 1;
    return (xpIntoLevel / span).clamp(0.0, 1.0);
  }

  /// XP still needed to reach the next level, or `null` at max level.
  int? get xpRemaining {
    final span = xpForNextLevel;
    if (span == null) return null;
    return span - xpIntoLevel;
  }
}

abstract final class LevelSystem {
  static const List<LevelDefinition> levels = [
    LevelDefinition(level: 1, minXp: 0, stageKey: 'stage1'),
    LevelDefinition(level: 2, minXp: 100, stageKey: 'stage2'),
    LevelDefinition(level: 3, minXp: 250, stageKey: 'stage3'),
    LevelDefinition(level: 4, minXp: 450, stageKey: 'stage4'),
    LevelDefinition(level: 5, minXp: 700, stageKey: 'stage5'),
  ];

  static LevelProgress progressFor(int totalXp) {
    final xp = totalXp < 0 ? 0 : totalXp;
    var index = 0;
    for (var i = 0; i < levels.length; i++) {
      if (xp >= levels[i].minXp) index = i;
    }
    final current = levels[index];
    final next = index + 1 < levels.length ? levels[index + 1] : null;
    return LevelProgress(
      totalXp: xp,
      level: current.level,
      stageKey: current.stageKey,
      xpIntoLevel: xp - current.minXp,
      xpForNextLevel: next == null ? null : next.minXp - current.minXp,
    );
  }
}
