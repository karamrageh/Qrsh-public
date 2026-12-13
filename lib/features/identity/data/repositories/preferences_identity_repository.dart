import 'dart:convert';

import '../../../../core/settings/settings_storage.dart';
import '../../domain/entities/local_account.dart';
import '../../domain/repositories/identity_repository.dart';

/// Keeps the local account in the app's own preferences.
///
/// A passcode hash and a salt are the only things stored, and they are stored
/// as JSON so the record can gain a field without a migration.
class PreferencesIdentityRepository implements IdentityRepository {
  const PreferencesIdentityRepository(this._storage);

  static const String accountKey = 'qrsh.identity.account';
  static const String unlockedKey = 'qrsh.identity.unlocked';

  final SettingsStorage _storage;

  @override
  Future<LocalAccount?> readAccount() async {
    final raw = await _storage.read(accountKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return null;
      return LocalAccount.fromJson(decoded);
    } on FormatException {
      // A record this build cannot read is treated as no account rather than
      // as a crash on the front door.
      return null;
    }
  }

  @override
  Future<void> saveAccount(LocalAccount account) {
    return _storage.write(accountKey, jsonEncode(account.toJson()));
  }

  @override
  Future<void> clearAccount() => _storage.write(accountKey, '');

  @override
  Future<bool> readUnlocked() async =>
      await _storage.read(unlockedKey) == 'true';

  @override
  Future<void> writeUnlocked(bool unlocked) =>
      _storage.write(unlockedKey, unlocked.toString());
}
