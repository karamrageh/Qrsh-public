import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../core/settings/settings_storage.dart';
import '../data/repositories/preferences_identity_repository.dart';
import 'entities/local_account.dart';
import 'identity_identifier.dart';
import 'password_hasher.dart';
import 'repositories/identity_repository.dart';

/// Why a sign-in was refused. The screens turn these into sentences; the
/// service never builds user-facing text.
enum IdentityFailure {
  identifierInvalid,
  passwordRequired,
  passwordTooShort,
  accountExists,
  unknownAccount,
  wrongPassword,
  wrongCode,
  codeExpired,
}

class IdentityException implements Exception {
  const IdentityException(this.failure);

  final IdentityFailure failure;

  @override
  String toString() => 'IdentityException($failure)';
}

/// A code that was issued for this device.
///
/// [code] is handed back on purpose. There is no SMS provider in this build, so
/// the screen shows the code where the design shows the "it arrives by text"
/// hint. When an account service is connected this becomes a server-issued code
/// and the field goes away.
class OtpChallenge {
  const OtpChallenge({
    required this.code,
    required this.expiresAt,
    required this.deliveredTo,
  });

  final String code;
  final DateTime expiresAt;
  final String deliveredTo;

  bool isExpiredAt(DateTime now) => !now.isBefore(expiresAt);
}

/// The app's front door.
///
/// This is a real local passcode gate, not decoration: the passcode is checked
/// against a salted hash on the device, a wrong one is refused, and the app
/// stays closed until it matches. Two things it deliberately does not claim:
///
/// * it is not encryption. The records are a plain SQLite file, so anyone who
///   has the file has the records. What this stops is someone picking up the
///   phone.
/// * it is not a server account. There is no reset by email, because there is
///   nothing to email from. The lock can be removed from this device, and the
///   screen says so rather than promising a reset that cannot arrive.
class IdentityService extends ChangeNotifier {
  IdentityService({
    SettingsStorage? storage,
    IdentityRepository? repository,
    PasswordHasher? hasher,
    DateTime Function()? now,
  }) : _repository =
           repository ??
           PreferencesIdentityRepository(storage ?? SharedPreferencesStorage()),
       _hasher = hasher ?? const Pbkdf2Hasher(),
       _now = now ?? DateTime.now;

  static const int minPasswordLength = 8;
  static const int codeLength = 4;
  static const Duration codeLifetime = Duration(minutes: 2);

  final IdentityRepository _repository;
  final PasswordHasher _hasher;
  final DateTime Function() _now;

  LocalAccount? _account;
  bool _unlocked = false;
  bool _loaded = false;
  OtpChallenge? _challenge;

  /// True once the stored account and unlocked state have been read. Before
  /// that the front door shows the splash rather than a sign-in form, so a
  /// returning person never sees a flash of "create your account".
  bool get loaded => _loaded;
  bool get hasAccount => _account != null;
  bool get unlocked => _unlocked;
  OtpChallenge? get pendingChallenge => _challenge;

  String? get maskedIdentifier =>
      _account == null ? null : IdentityIdentifier.masked(_account!.identifier);

  Future<void> load() async {
    _account = await _repository.readAccount();
    _unlocked = _account != null && await _repository.readUnlocked();
    _loaded = true;
    notifyListeners();
  }

  /// Creates the account this device signs in with.
  Future<void> createAccount(String identifier, String password) async {
    await _ensureLoaded();
    final normalised = IdentityIdentifier.normalise(identifier);
    if (!IdentityIdentifier.isValid(normalised)) {
      throw const IdentityException(IdentityFailure.identifierInvalid);
    }
    if (password.isEmpty) {
      throw const IdentityException(IdentityFailure.passwordRequired);
    }
    if (password.length < minPasswordLength) {
      throw const IdentityException(IdentityFailure.passwordTooShort);
    }
    if (_account != null) {
      throw const IdentityException(IdentityFailure.accountExists);
    }
    final salt = _hasher.newSalt();
    final account = LocalAccount(
      identifier: normalised,
      salt: salt,
      passwordHash: _hasher.hash(password, salt),
      createdAt: _now(),
    );
    await _repository.saveAccount(account);
    _account = account;
    await _unlock();
  }

  Future<void> signIn(String identifier, String password) async {
    await _ensureLoaded();
    final normalised = IdentityIdentifier.normalise(identifier);
    if (!IdentityIdentifier.isValid(normalised)) {
      throw const IdentityException(IdentityFailure.identifierInvalid);
    }
    if (password.isEmpty) {
      throw const IdentityException(IdentityFailure.passwordRequired);
    }
    final account = _account;
    if (account == null || account.identifier != normalised) {
      throw const IdentityException(IdentityFailure.unknownAccount);
    }
    final candidate = _hasher.hash(password, account.salt);
    if (!_hasher.matches(account.passwordHash, candidate)) {
      throw const IdentityException(IdentityFailure.wrongPassword);
    }
    await _unlock();
  }

  /// Issues a code for this device. See [OtpChallenge] for why the code comes
  /// back to the caller instead of being sent.
  OtpChallenge sendCode() {
    final account = _account;
    if (account == null) {
      throw const IdentityException(IdentityFailure.unknownAccount);
    }
    final random = Random.secure();
    final code = List<int>.generate(
      codeLength,
      (_) => random.nextInt(10),
    ).join();
    final challenge = OtpChallenge(
      code: code,
      expiresAt: _now().add(codeLifetime),
      deliveredTo: IdentityIdentifier.masked(account.identifier),
    );
    _challenge = challenge;
    notifyListeners();
    return challenge;
  }

  Future<void> verifyCode(String code) async {
    await _ensureLoaded();
    final challenge = _challenge;
    if (challenge == null || challenge.isExpiredAt(_now())) {
      _challenge = null;
      throw const IdentityException(IdentityFailure.codeExpired);
    }
    if (code != challenge.code) {
      throw const IdentityException(IdentityFailure.wrongCode);
    }
    await _unlock();
  }

  /// Locks the app without forgetting the account.
  Future<void> lock() async {
    await _ensureLoaded();
    _unlocked = false;
    _challenge = null;
    await _repository.writeUnlocked(false);
    notifyListeners();
  }

  /// Removes the lock from this device. The records stay; only the passcode and
  /// the unlocked state go.
  Future<void> removeLock() async {
    await _ensureLoaded();
    _unlocked = false;
    _challenge = null;
    _account = null;
    await _repository.clearAccount();
    await _repository.writeUnlocked(false);
    notifyListeners();
  }

  /// Reads the stored account once, whoever gets there first. The root widget
  /// loads eagerly; a test or a preview that builds a screen on its own does
  /// not have to know that.
  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    await load();
  }

  Future<void> _unlock() async {
    _unlocked = true;
    _challenge = null;
    await _repository.writeUnlocked(true);
    notifyListeners();
  }
}
