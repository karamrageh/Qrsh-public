import 'package:drift/drift.dart';

import '../../domain/entities/asset.dart';
import '../../domain/entities/asset_contribution.dart';
import '../../domain/repositories/asset_repository.dart';
import '../../../../core/persistence/app_database.dart';
import '../persistence/asset_mappers.dart';

/// Drift-backed implementation of [AssetRepository].
///
/// Asset and valuation writes are small, but deletes and valuation upserts are
/// still wrapped in database transactions so a failure cannot leave orphaned
/// valuation rows or a half-updated valuation.
class DriftAssetRepository implements AssetRepository {
  DriftAssetRepository(this._db);

  final AppDatabase _db;

  @override
  Future<List<Asset>> getAssets() async {
    final rows = await _db.managers.assetsTable.get();
    return rows.map(AssetMappers.toDomainAsset).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  @override
  Future<Asset?> findAsset(String id) async {
    final row = await _db.managers.assetsTable
        .filter((t) => t.id.equals(id))
        .getSingleOrNull();
    return row == null ? null : AssetMappers.toDomainAsset(row);
  }

  @override
  Future<void> saveAsset(Asset asset) async {
    await _db.managers.assetsTable.create(
      (o) => AssetMappers.toRowAsset(asset),
      onConflict: DoNothing(),
    );
  }

  @override
  Future<void> updateAsset(Asset asset) async {
    await _db.managers.assetsTable.replace(AssetMappers.toRowAsset(asset));
  }

  @override
  Future<void> archiveAsset(String id, {required bool archived}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.managers.assetsTable
        .filter((t) => t.id.equals(id))
        .update(
          (o) => o(archived: Value(archived ? 1 : 0), updatedAt: Value(now)),
        );
  }

  @override
  Future<void> deleteAsset(String id) async {
    await _db.transaction(() async {
      await _db.managers.assetValuationsTable
          .filter((t) => t.assetId.equals(id))
          .delete();
      await _db.managers.assetsTable.filter((t) => t.id.equals(id)).delete();
    });
  }

  @override
  Future<List<AssetValuation>> getValuations() async {
    final rows = await _db.managers.assetValuationsTable.get();
    return rows.map(AssetMappers.toDomainValuation).toList()..sort((a, b) {
      final byDate = b.valuedAt.compareTo(a.valuedAt);
      return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
    });
  }

  @override
  Future<List<AssetValuation>> getValuationsForAsset(String assetId) async {
    final rows = await _db.managers.assetValuationsTable
        .filter((t) => t.assetId.equals(assetId))
        .get();
    return rows.map(AssetMappers.toDomainValuation).toList()..sort((a, b) {
      final byDate = b.valuedAt.compareTo(a.valuedAt);
      return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
    });
  }

  @override
  Future<AssetValuation?> findValuation(
    String assetId,
    DateTime valuedAt,
  ) async {
    final row = await _db.managers.assetValuationsTable
        .filter(
          (t) =>
              t.assetId.equals(assetId) &
              t.valuedAt.equals(valuedAt.millisecondsSinceEpoch),
        )
        .getSingleOrNull();
    return row == null ? null : AssetMappers.toDomainValuation(row);
  }

  @override
  Future<void> saveValuation(AssetValuation valuation) async {
    await _db.transaction(() async {
      final existing = await findValuation(
        valuation.assetId,
        valuation.valuedAt,
      );
      if (existing == null) {
        await _db.managers.assetValuationsTable.create(
          (o) => AssetMappers.toRowValuation(valuation),
          onConflict: DoNothing(),
        );
        return;
      }
      final updated = existing.copyWith(
        value: valuation.value,
        notes: valuation.notes,
        updatedAt: valuation.updatedAt,
      );
      await _db.managers.assetValuationsTable.replace(
        AssetMappers.toRowValuation(updated),
      );
    });
  }

  @override
  Future<List<AssetContribution>> getContributions() async {
    final rows = await _db.managers.assetContributionsTable.get();
    return rows.map(AssetMappers.toDomainContribution).toList();
  }

  @override
  Future<List<AssetContribution>> getContributionsForAsset(
    String assetId,
  ) async {
    final rows = await (_db.select(
      _db.assetContributionsTable,
    )..where((t) => t.assetId.equals(assetId))).get();
    return rows.map(AssetMappers.toDomainContribution).toList();
  }

  @override
  Future<void> saveContribution(AssetContribution contribution) async {
    await _db
        .into(_db.assetContributionsTable)
        .insertOnConflictUpdate(AssetMappers.toRowContribution(contribution));
  }
}
