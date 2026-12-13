import '../entities/asset.dart';
import '../entities/money.dart';
import '../repositories/asset_repository.dart';
import 'finance_operations.dart' show newId;

/// Normalises a user-selected date to local midnight. Valuation uniqueness is
/// per day, so time-of-day noise cannot create duplicate history rows.
DateTime assetDateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

String _requiredText(String value, String field) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    throw ArgumentError('$field must not be empty');
  }
  return trimmed;
}

String? _optionalText(String? value) {
  final trimmed = value?.trim();
  return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
}

int _positiveQuantity(int value) {
  if (value <= 0) {
    throw ArgumentError('Asset quantity must be a positive scaled integer');
  }
  return value;
}

Money _nonNegativeMoney(Money value, String field) {
  if (value.amount < 0) {
    throw ArgumentError('$field must not be negative');
  }
  return value;
}

/// Creates an asset while preserving the user's purchase cost and date.
class CreateAsset {
  const CreateAsset(this._repository);
  final AssetRepository _repository;

  Future<Asset> call({
    required String name,
    required AssetType type,
    required int quantityScaled,
    required String unit,
    required Money purchaseCost,
    required DateTime purchaseDate,
    String? notes,
    DateTime? createdAt,
  }) async {
    final now = createdAt ?? DateTime.now();
    final asset = Asset(
      id: newId(),
      name: _requiredText(name, 'Asset name'),
      type: type,
      quantityScaled: _positiveQuantity(quantityScaled),
      unit: _requiredText(unit, 'Asset unit'),
      purchaseCost: _nonNegativeMoney(purchaseCost, 'Purchase cost'),
      purchaseDate: assetDateOnly(purchaseDate),
      notes: _optionalText(notes),
      createdAt: now,
      updatedAt: now,
    );
    await _repository.saveAsset(asset);
    return asset;
  }
}

/// Updates editable asset metadata without changing purchase cost or date.
class UpdateAsset {
  const UpdateAsset(this._repository);
  final AssetRepository _repository;

  Future<Asset> call({
    required String id,
    required String name,
    required AssetType type,
    required int quantityScaled,
    required String unit,
    String? notes,
  }) async {
    final existing = await _repository.findAsset(id);
    if (existing == null) {
      throw ArgumentError('Asset not found: $id');
    }
    final updated = existing.copyWith(
      name: _requiredText(name, 'Asset name'),
      type: type,
      quantityScaled: _positiveQuantity(quantityScaled),
      unit: _requiredText(unit, 'Asset unit'),
      notes: _optionalText(notes),
      updatedAt: DateTime.now(),
    );
    await _repository.updateAsset(updated);
    return updated;
  }
}

/// Records a dated market valuation. A repeated date updates that day's row
/// instead of appending a duplicate; older valuations remain untouched.
class RecordAssetValuation {
  const RecordAssetValuation(this._repository);
  final AssetRepository _repository;

  Future<AssetValuation> call({
    required String assetId,
    required Money value,
    required DateTime valuedAt,
    String? notes,
    DateTime? createdAt,
  }) async {
    final asset = await _repository.findAsset(assetId);
    if (asset == null) {
      throw ArgumentError('Asset not found: $assetId');
    }
    _nonNegativeMoney(value, 'Valuation value');
    if (value.currency != asset.currency) {
      throw ArgumentError(
        'Valuation currency ${value.currency.code} does not match asset '
        'currency ${asset.currency.code}',
      );
    }

    final date = assetDateOnly(valuedAt);
    final existing = await _repository.findValuation(assetId, date);
    final now = createdAt ?? DateTime.now();
    final valuation = existing == null
        ? AssetValuation(
            id: newId(),
            assetId: assetId,
            value: value,
            valuedAt: date,
            notes: _optionalText(notes),
            createdAt: now,
            updatedAt: now,
          )
        : AssetValuation(
            id: existing.id,
            assetId: existing.assetId,
            value: value,
            valuedAt: existing.valuedAt,
            notes: _optionalText(notes),
            createdAt: existing.createdAt,
            updatedAt: now,
          );
    await _repository.saveValuation(valuation);
    return valuation;
  }
}
