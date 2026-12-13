import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/identity/domain/identity_identifier.dart';
import 'package:qrsh/features/identity/domain/identity_service.dart';
import 'package:qrsh/features/identity/domain/password_hasher.dart';

import '../../support/identity_fixtures.dart';

void main() {
  group('the local passcode gate', () {
    test('a wrong passcode is refused and the app stays locked', () async {
      final identity = testIdentity(unlocked: false);

      await expectLater(
        identity.signIn('name@example.com', 'not the password'),
        throwsA(
          isA<IdentityException>().having(
            (e) => e.failure,
            'failure',
            IdentityFailure.wrongPassword,
          ),
        ),
      );
      expect(identity.unlocked, isFalse);
    });

    test('the right passcode unlocks', () async {
      final identity = testIdentity(unlocked: false);

      await identity.signIn('name@example.com', testPassword);

      expect(identity.unlocked, isTrue);
    });

    test('another identifier on the same device is refused', () async {
      final identity = testIdentity(unlocked: false);

      await expectLater(
        identity.signIn('someone@example.com', testPassword),
        throwsA(
          isA<IdentityException>().having(
            (e) => e.failure,
            'failure',
            IdentityFailure.unknownAccount,
          ),
        ),
      );
    });

    test('a new account is made, hashed, and unlocks once', () async {
      final identity = testIdentity(hasAccount: false);

      await identity.createAccount('  Name@Example.com ', 'a long passcode');

      expect(identity.unlocked, isTrue);
      expect(identity.hasAccount, isTrue);
      expect(identity.maskedIdentifier, 'n•••@example.com');
      await identity.lock();
      expect(identity.unlocked, isFalse);
      await identity.signIn('name@example.com', 'a long passcode');
      expect(identity.unlocked, isTrue);
    });

    test('a passcode shorter than the minimum is refused', () async {
      final identity = testIdentity(hasAccount: false);

      await expectLater(
        identity.createAccount('name@example.com', 'short'),
        throwsA(
          isA<IdentityException>().having(
            (e) => e.failure,
            'failure',
            IdentityFailure.passwordTooShort,
          ),
        ),
      );
      expect(identity.hasAccount, isFalse);
    });

    test(
      'removing the lock forgets the passcode but allows a new one',
      () async {
        final identity = testIdentity(unlocked: false);

        await identity.removeLock();

        expect(identity.hasAccount, isFalse);
        expect(identity.unlocked, isFalse);
        await identity.createAccount('name@example.com', 'another passcode');
        expect(identity.unlocked, isTrue);
      },
    );
  });

  group('the code path', () {
    test('a wrong code is refused, the issued one unlocks', () async {
      final identity = testIdentity(unlocked: false);
      await identity.load();
      final challenge = identity.sendCode();

      final wrong = challenge.code == '0000' ? '1111' : '0000';
      await expectLater(
        identity.verifyCode(wrong),
        throwsA(
          isA<IdentityException>().having(
            (e) => e.failure,
            'failure',
            IdentityFailure.wrongCode,
          ),
        ),
      );
      expect(identity.unlocked, isFalse);

      await identity.verifyCode(challenge.code);
      expect(identity.unlocked, isTrue);
    });

    test('a code past its lifetime is refused', () async {
      var now = DateTime.utc(2026, 1, 1, 12);
      final identity = testIdentity(unlocked: false, now: () => now);
      await identity.load();
      final challenge = identity.sendCode();

      now = now.add(IdentityService.codeLifetime + const Duration(seconds: 1));

      await expectLater(
        identity.verifyCode(challenge.code),
        throwsA(
          isA<IdentityException>().having(
            (e) => e.failure,
            'failure',
            IdentityFailure.codeExpired,
          ),
        ),
      );
      expect(identity.unlocked, isFalse);
    });

    test('a code is four digits', () async {
      final identity = testIdentity();
      await identity.load();
      final challenge = identity.sendCode();

      expect(challenge.code, matches(RegExp(r'^\d{4}$')));
      expect(challenge.deliveredTo, 'n•••@example.com');
    });
  });

  group('identifiers', () {
    test('a phone number is masked but recognisable', () {
      expect(IdentityIdentifier.masked('+201066021103'), '+20 106 … 1103');
    });

    test('spacing and case do not make a second account', () {
      expect(
        IdentityIdentifier.normalise(' +20 106 602 1103 '),
        '+201066021103',
      );
      expect(
        IdentityIdentifier.normalise('Name@Example.COM'),
        'name@example.com',
      );
    });

    test('nonsense is not an identifier', () {
      expect(IdentityIdentifier.isValid('hello'), isFalse);
      expect(IdentityIdentifier.isValid('a@b'), isFalse);
      expect(IdentityIdentifier.isValid('12345'), isFalse);
    });
  });

  group('the passcode hash', () {
    const hasher = Pbkdf2Hasher(iterations: 2);

    test('the same passcode and salt give the same key', () {
      final salt = hasher.newSalt();
      expect(hasher.hash('secret', salt), hasher.hash('secret', salt));
    });

    test('a different salt gives a different key', () {
      final one = hasher.hash('secret', hasher.newSalt());
      final two = hasher.hash('secret', hasher.newSalt());
      expect(one, isNot(two));
    });

    test('the comparison rejects a different key', () {
      final salt = hasher.newSalt();
      final key = hasher.hash('secret', salt);
      expect(hasher.matches(key, hasher.hash('other', salt)), isFalse);
      expect(hasher.matches(key, key), isTrue);
    });
  });
}
