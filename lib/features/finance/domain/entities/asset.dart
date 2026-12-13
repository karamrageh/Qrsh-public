import 'money.dart';

/// The kind of non-account asset tracked in the Wealth section.
enum AssetType {
  gold,
  property,
  vehicle,
  investment,
  other;

  static AssetType fromString(String value) => switch (value) {
    'gold' => AssetType.gold,
    'property' => AssetType.property,
    'vehicle' => AssetType.vehicle,
    'investment' => AssetType.investment,
    'other' => AssetType.other,
    _ => throw ArgumentError('Unknown asset type: $value'),
  };

  String get label => name;
}

/// An owned non-account asset.
///
/// [quantityScaled] is an integer with [quantityDecimalDigits] decimal places,
/// never a floating-point value. [purchaseCost] and [purchaseDate] are preserved
/// independently from the valuation history so a later market valuation cannot
/// overwrite what the user actually paid.
class Asset {
  const Asset({
    required this.id,
    required this.name,
    required this.type,
    required this.quantityScaled,
    required this.unit,
    required this.purchaseCost,
    required this.purchaseDate,
    this.notes,
    this.archived = false,
    required this.createdAt,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? createdAt;

  /// Quantity scale: 10^4. For example 50 grams is stored as `500000`.
  static const int quantityDecimalDigits = 4;

  final String id;
  final String name;
  final AssetType type;
  final int quantityScaled;
  final String unit;
  final Money purchaseCost;
  final DateTime purchaseDate;
  final String? notes;
  final bool archived;
  final DateTime createdAt;
  final DateTime updatedAt;

  Currency get currency => purchaseCost.currency;

  Asset copyWith({
    String? name,
    AssetType? type,
    int? quantityScaled,
    String? unit,
    Money? purchaseCost,
    DateTime? purchaseDate,
    String? notes,
    bool? archived,
    DateTime? updatedAt,
  }) {
    return Asset(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      quantityScaled: quantityScaled ?? this.quantityScaled,
      unit: unit ?? this.unit,
      purchaseCost: purchaseCost ?? this.purchaseCost,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      notes: notes ?? this.notes,
      archived: archived ?? this.archived,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Asset &&
          other.id == id &&
          other.name == name &&
          other.type == type &&
          other.quantityScaled == quantityScaled &&
          other.unit == unit &&
          other.purchaseCost == purchaseCost &&
          other.purchaseDate == purchaseDate &&
          other.notes == notes &&
          other.archived == archived &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    type,
    quantityScaled,
    unit,
    purchaseCost,
    purchaseDate,
    notes,
    archived,
    createdAt,
    updatedAt,
  );
}

/// A dated market valuation for an asset.
class AssetValuation {
  const AssetValuation({
    required this.id,
    required this.assetId,
    required this.value,
    required this.valuedAt,
    this.notes,
    required this.createdAt,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? createdAt;

  final String id;
  final String assetId;
  final Money value;
  final DateTime valuedAt;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Currency get currency => value.currency;

  AssetValuation copyWith({
    Money? value,
    DateTime? valuedAt,
    String? notes,
    DateTime? updatedAt,
  }) {
    return AssetValuation(
      id: id,
      assetId: assetId,
      value: value ?? this.value,
      valuedAt: valuedAt ?? this.valuedAt,
      notes: notes ?? this.notes,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AssetValuation &&
          other.id == id &&
          other.assetId == assetId &&
          other.value == value &&
          other.valuedAt == valuedAt &&
          other.notes == notes &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      Object.hash(id, assetId, value, valuedAt, notes, createdAt, updatedAt);
}

/// Pure valuation rules for non-account assets.
abstract final class AssetLedger {
  /// The most recent valuation for [asset], or `null` when none exists.
  static AssetValuation? latestValuation(
    Asset asset,
    List<AssetValuation> valuations,
  ) {
    AssetValuation? latest;
    for (final valuation in valuations) {
      if (valuation.assetId != asset.id) continue;
      if (latest == null ||
          valuation.valuedAt.isAfter(latest.valuedAt) ||
          (valuation.valuedAt.isAtSameMomentAs(latest.valuedAt) &&
              valuation.createdAt.isAfter(latest.createdAt))) {
        latest = valuation;
      }
    }
    return latest;
  }

  /// Current value: latest valuation, falling back to preserved purchase cost.
  static Money currentValue(Asset asset, List<AssetValuation> valuations) {
    return latestValuation(asset, valuations)?.value ?? asset.purchaseCost;
  }

  /// Total current value of active (non-archived) assets.
  static Money totalValue(List<Asset> assets, List<AssetValuation> valuations) {
    var total = const Money(0, Currency.egp);
    for (final asset in assets) {
      if (asset.archived) continue;
      total = total + currentValue(asset, valuations);
    }
    return total;
  }
}
