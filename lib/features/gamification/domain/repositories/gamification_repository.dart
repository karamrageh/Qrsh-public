import '../gamification.dart';

/// Contract for durable progression persistence.
abstract interface class GamificationRepository {
  Future<List<XpEvent>> getXpEvents();
  Future<List<AchievementUnlock>> getUnlocks();

  /// Returns `true` when the event was inserted, `false` when the same
  /// [XpEvent.eventKey] already existed (award only once).
  Future<bool> recordXpEvent(XpEvent event);

  /// Returns `true` when the achievement was newly unlocked.
  Future<bool> unlockAchievement(AchievementUnlock unlock);
}
