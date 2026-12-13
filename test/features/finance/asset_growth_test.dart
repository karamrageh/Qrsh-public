import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/finance/domain/entities/asset.dart';
import 'package:qrsh/features/finance/domain/entities/asset_contribution.dart';
import 'package:qrsh/features/finance/domain/entities/money.dart';
import 'package:qrsh/features/finance/domain/ledger/asset_growth.dart';

Asset _asset({int purchaseCost = 4000000, bool archived = false}) => Asset(
  id: 'asset-1',
  name: 'Gold',
  type: AssetType.gold,
  quantityScaled: 100000,
  unit: 'gram',
  purchaseCost: Money(purchaseCost, Currency.egp),
  purchaseDate: DateTime(2026, 1, 1),
  archived: archived,
  createdAt: DateTime(2026, 1, 1),
);

AssetValuation _valuation(int value, {int day = 1}) => AssetValuation(
  id: 'val-$day',
  assetId: 'asset-1',
  value: Money(value, Currency.egp),
  valuedAt: DateTime(2026, 3, day),
  createdAt: DateTime(2026, 3, day),
);

AssetContribution _contribution(int amount, {int day = 1}) => AssetContribution(
  id: 'c-$day',
  assetId: 'asset-1',
  amount: Money(amount, Currency.egp),
  contributedAt: DateTime(2026, 2, day),
  createdAt: DateTime(2026, 2, day),
);

void main() {
  group('Asset growth', () {
    test('has no basis until a valuation is recorded', () {
      final growth = AssetGrowth.of(
        assets: [_asset()],
        valuations: const [],
        contributions: const [],
      );

      // The purchase cost is a recorded fact, so it is what was put in, but
      // nothing has been valued: there is no growth to report yet.
      expect(growth.contributed.amount, 4000000);
      expect(growth.hasBasis, isFalse);
      expect(growth.direction, AssetGrowthDirection.flat);
    });

    test('compares what was put in with what it is worth now', () {
      final growth = AssetGrowth.of(
        assets: [_asset()],
        valuations: [_valuation(4600000)],
        contributions: const [],
      );

      expect(growth.hasBasis, isTrue);
      expect(growth.contributed.amount, 4000000);
      expect(growth.currentValue.amount, 4600000);
      expect(growth.difference.amount, 600000);
      expect(growth.direction, AssetGrowthDirection.up);
    });

    test('a fall in value reads as down, not as an absolute gain', () {
      final growth = AssetGrowth.of(
        assets: [_asset()],
        valuations: [_valuation(3500000)],
        contributions: const [],
      );

      expect(growth.difference.amount, -500000);
      expect(growth.direction, AssetGrowthDirection.down);
    });

    test('recorded contributions replace the purchase cost, not add to it', () {
      final growth = AssetGrowth.of(
        assets: [_asset()],
        valuations: [_valuation(4600000)],
        contributions: [_contribution(3000000), _contribution(1000000, day: 2)],
      );

      expect(growth.contributed.amount, 4000000);
      expect(growth.difference.amount, 600000);
    });

    test('archived assets are not part of the comparison', () {
      final growth = AssetGrowth.of(
        assets: [_asset(archived: true)],
        valuations: [_valuation(4600000)],
        contributions: const [],
      );

      expect(growth.contributed.amount, 0);
      expect(growth.currentValue.amount, 0);
      expect(growth.hasBasis, isFalse);
    });
  });
}
