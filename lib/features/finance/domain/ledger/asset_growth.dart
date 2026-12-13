import '../entities/asset.dart';
import '../entities/asset_contribution.dart';
import '../entities/money.dart';

/// Which way the money the user put in has moved.
enum AssetGrowthDirection { up, down, flat }

/// What the user put into their assets against what those assets are worth.
///
/// The rule that keeps it honest: both sides are recorded facts, never
/// assumptions. What was put in is the sum of recorded contributions, or the
/// purchase cost the user entered for an asset that has no contributions -
/// both are things the user told the app. What it is worth comes from a
/// recorded valuation. With no valuation recorded there is nothing to compare,
/// so [hasBasis] is false and the caller says so instead of printing a zero.
class AssetGrowth {
  const AssetGrowth({
    required this.contributed,
    required this.currentValue,
    required this.hasBasis,
  });

  /// Money the user recorded putting into active assets.
  final Money contributed;

  /// What those assets are worth now, from their latest valuations.
  final Money currentValue;

  /// Whether a valuation exists for anything the user has money in. False
  /// means there is nothing to compare yet.
  final bool hasBasis;

  /// Current value minus what was put in. Zero when there is no basis; callers
  /// must check [hasBasis] before showing it.
  Money get difference => hasBasis
      ? Money(currentValue.amount - contributed.amount, currentValue.currency)
      : const Money(0, Currency.egp);

  AssetGrowthDirection get direction {
    if (!hasBasis) return AssetGrowthDirection.flat;
    final delta = difference.amount;
    if (delta > 0) return AssetGrowthDirection.up;
    if (delta < 0) return AssetGrowthDirection.down;
    return AssetGrowthDirection.flat;
  }

  static AssetGrowth of({
    required List<Asset> assets,
    required List<AssetValuation> valuations,
    required List<AssetContribution> contributions,
  }) {
    final active = assets.where((asset) => !asset.archived).toList();
    var contributed = const Money(0, Currency.egp);
    var currentValue = const Money(0, Currency.egp);
    var hasBasis = false;

    for (final asset in active) {
      final putIn = contributions
          .where((contribution) => contribution.assetId == asset.id)
          .fold<Money>(
            const Money(0, Currency.egp),
            (sum, contribution) => sum + contribution.amount,
          );
      contributed =
          contributed + (putIn.amount == 0 ? asset.purchaseCost : putIn);

      final valuation = AssetLedger.latestValuation(asset, valuations);
      if (valuation != null) hasBasis = true;
      currentValue = currentValue + (valuation?.value ?? asset.purchaseCost);
    }

    return AssetGrowth(
      contributed: contributed,
      currentValue: currentValue,
      hasBasis: hasBasis,
    );
  }
}
