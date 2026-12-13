import 'package:qrsh/features/identity/domain/entities/local_account.dart';
import 'package:qrsh/features/identity/domain/identity_service.dart';
import 'package:qrsh/features/identity/domain/password_hasher.dart';
import 'package:qrsh/features/identity/domain/repositories/identity_repository.dart';

/// A hasher that is instant, so a widget test is not paying 60,000 rounds of
/// PBKDF2 every time it opens the front door. The real hasher has its own test.
class PlainHasher implements PasswordHasher {
  const PlainHasher();

  @override
  String newSalt() => 'salt';

  @override
  String hash(String password, String salt) => 'plain:$salt:$password';

  @override
  bool matches(String expected, String actual) => expected == actual;
}

class InMemoryIdentityRepository implements IdentityRepository {
  InMemoryIdentityRepository({this.account, this.unlocked = false});

  LocalAccount? account;
  bool unlocked;

  @override
  Future<LocalAccount?> readAccount() async => account;

  @override
  Future<void> saveAccount(LocalAccount value) async => account = value;

  @override
  Future<void> clearAccount() async => account = null;

  @override
  Future<bool> readUnlocked() async => unlocked;

  @override
  Future<void> writeUnlocked(bool value) async => unlocked = value;
}

const String testPassword = 'correct horse';

/// A front door with an account on the device, already made.
IdentityService testIdentity({
  bool hasAccount = true,
  bool unlocked = true,
  DateTime Function()? now,
}) {
  final account = hasAccount
      ? LocalAccount(
          identifier: 'name@example.com',
          salt: 'salt',
          passwordHash: 'plain:salt:$testPassword',
          createdAt: DateTime.utc(2026, 1, 1),
        )
      : null;
  return IdentityService(
    repository: InMemoryIdentityRepository(
      account: account,
      unlocked: hasAccount && unlocked,
    ),
    hasher: const PlainHasher(),
    now: now,
  );
}
