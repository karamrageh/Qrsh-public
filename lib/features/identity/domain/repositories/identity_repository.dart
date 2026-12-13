import '../entities/local_account.dart';

/// Where the local account and the unlocked state live.
///
/// The interface exists so the storage can move: a keychain-backed store, or a
/// server-backed one when the account service arrives, without the screens or
/// the service changing.
abstract interface class IdentityRepository {
  Future<LocalAccount?> readAccount();

  Future<void> saveAccount(LocalAccount account);

  Future<void> clearAccount();

  Future<bool> readUnlocked();

  Future<void> writeUnlocked(bool unlocked);
}
