import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/finance/domain/ledger/gameya.dart';

void main() {
  test('members are derived from the pot and the instalment', () {
    final gameya = Gameya.fromPot(
      potMinorUnits: 600000,
      installmentMinorUnits: 100000,
    );

    expect(gameya.memberCount, 6);
    expect(gameya.isExact, isTrue);
    expect(gameya.payoutMinorUnits, 600000);
  });

  test('a pot that does not divide evenly reports the remainder', () {
    final gameya = Gameya.fromPot(
      potMinorUnits: 605000,
      installmentMinorUnits: 100000,
    );

    // Six members, and 50.00 left over. The remainder is not rounded into a
    // seventh member.
    expect(gameya.memberCount, 6);
    expect(gameya.remainderMinorUnits, 5000);
    expect(gameya.isExact, isFalse);
  });

  test('a pot smaller than two instalments is not a gam\'eya', () {
    final gameya = Gameya.fromPot(
      potMinorUnits: 100000,
      installmentMinorUnits: 100000,
    );

    expect(gameya.memberCount, 1);
  });
}
