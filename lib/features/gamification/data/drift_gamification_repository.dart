import 'package:drift/drift.dart';

import '../domain/gamification.dart';
import '../domain/repositories/gamification_repository.dart';
import '../../finance/data/persistence/app_database.drift.dart';

/// Drift-backed progression persistence.
///
/// Inserts use `InsertMode.insertOrIgnore` against the unique `eventKey` /
/// achievement primary key, so re-awarding the same event can never duplicate
/// XP or an unlock.
class DriftGamificationRepository implements GamificationRepository {
  DriftGamificationRepository(this._db);

  final AppDatabase _db;

  @override
  Future<List<XpEvent>> getXpEvents() async {
    final rows = await _db.managers.xpEventsTable.get();
    return rows
        .map(
          (row) => XpEvent(
            id: row.id,
            eventKey: row.eventKey,
            xp: row.xp,
            source: row.source,
            occurredAt: DateTime.fromMillisecondsSinceEpoch(row.occurredAt),
            createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
          ),
        )
        .toList()
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
  }

  @override
  Future<List<AchievementUnlock>> getUnlocks() async {
    final rows = await _db.managers.achievementUnlocksTable.get();
    return rows
        .map(
          (row) => AchievementUnlock(
            achievementId: row.achievementId,
            xpAwarded: row.xpAwarded,
            unlockedAt: DateTime.fromMillisecondsSinceEpoch(row.unlockedAt),
            createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
          ),
        )
        .toList()
      ..sort((a, b) => a.unlockedAt.compareTo(b.unlockedAt));
  }

  @override
  Future<bool> recordXpEvent(XpEvent event) async {
    final affected = await _db
        .into(_db.xpEventsTable)
        .insert(
          XpEventsTableCompanion.insert(
            id: event.id,
            eventKey: event.eventKey,
            xp: event.xp,
            source: event.source,
            occurredAt: event.occurredAt.millisecondsSinceEpoch,
            createdAt: event.createdAt.millisecondsSinceEpoch,
          ),
          mode: InsertMode.insertOrIgnore,
        );
    return affected > 0;
  }

  @override
  Future<bool> unlockAchievement(AchievementUnlock unlock) async {
    final affected = await _db
        .into(_db.achievementUnlocksTable)
        .insert(
          AchievementUnlocksTableCompanion.insert(
            achievementId: unlock.achievementId,
            xpAwarded: unlock.xpAwarded,
            unlockedAt: unlock.unlockedAt.millisecondsSinceEpoch,
            createdAt: unlock.createdAt.millisecondsSinceEpoch,
          ),
          mode: InsertMode.insertOrIgnore,
        );
    return affected > 0;
  }
}
