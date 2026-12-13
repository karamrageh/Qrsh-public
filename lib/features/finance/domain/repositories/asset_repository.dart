import '../entities/asset.dart';

/// Contract for durable non-account asset persistence.
abstract interface class AssetRepository {
  Future<List<Asset>> getAssets();
  Future<Asset?> findAsset(String id);
  Future<void> saveAsset(Asset asset);
  Future<void> updateAsset(Asset asset);
  Future<void> archiveAsset(String id, {required bool archived});
  Future<void> deleteAsset(String id);

  Future<List<AssetValuation>> getValuations();
  Future<List<AssetValuation>> getValuationsForAsset(String assetId);
  Future<AssetValuation?> findValuation(String assetId, DateTime valuedAt);

  /// Inserts a valuation, or updates the existing row for the same asset/date.
  Future<void> saveValuation(AssetValuation valuation);
}
