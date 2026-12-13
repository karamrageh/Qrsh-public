import 'package:drift/drift.dart';

import '../../domain/entities/asset.dart';
import '../../domain/entities/asset_contribution.dart';
import '../../domain/entities/money.dart';

import '../../../../core/persistence/app_database.dart';

/// Maps Drift asset rows to the pure-Dart asset domain and back.
abstract final class AssetMappers {
  static Asset toDomainAsset(AssetsTableData row) {
    final currency = Currency.fromCode(row.currency);
    return Asset(
      id: row.id,
      name: row.name,
      type: AssetType.fromString(row.type),
      quantityScaled: row.quantity,
      unit: row.unit,
      purchaseCost: Money(row.purchaseCostMinorUnits, currency),
      purchaseDate: DateTime.fromMillisecondsSinceEpoch(row.purchaseDate),
      notes: row.notes,
      archived: row.archived == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt),
    );
  }

  static AssetsTableCompanion toRowAsset(Asset asset) {
    return AssetsTableCompanion.insert(
      id: asset.id,
      name: asset.name,
      type: asset.type.name,
      quantity: asset.quantityScaled,
      unit: asset.unit,
      purchaseCostMinorUnits: asset.purchaseCost.amount,
      purchaseDate: asset.purchaseDate.millisecondsSinceEpoch,
      currency: asset.currency.code,
      notes: Value(asset.notes),
      archived: asset.archived ? 1 : 0,
      createdAt: asset.createdAt.millisecondsSinceEpoch,
      updatedAt: asset.updatedAt.millisecondsSinceEpoch,
    );
  }

  static AssetValuation toDomainValuation(AssetValuationsTableData row) {
    return AssetValuation(
      id: row.id,
      assetId: row.assetId,
      value: Money(row.valueMinorUnits, Currency.fromCode(row.currency)),
      valuedAt: DateTime.fromMillisecondsSinceEpoch(row.valuedAt),
      notes: row.notes,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt),
    );
  }

  static AssetValuationsTableCompanion toRowValuation(
    AssetValuation valuation,
  ) {
    return AssetValuationsTableCompanion.insert(
      id: valuation.id,
      assetId: valuation.assetId,
      valueMinorUnits: valuation.value.amount,
      currency: valuation.currency.code,
      valuedAt: valuation.valuedAt.millisecondsSinceEpoch,
      notes: Value(valuation.notes),
      createdAt: valuation.createdAt.millisecondsSinceEpoch,
      updatedAt: valuation.updatedAt.millisecondsSinceEpoch,
    );
  }

  static AssetContribution toDomainContribution(
    AssetContributionsTableData row,
  ) {
    return AssetContribution(
      id: row.id,
      assetId: row.assetId,
      amount: Money(row.amountMinorUnits, Currency.fromCode(row.currency)),
      contributedAt: DateTime.fromMillisecondsSinceEpoch(row.contributedAt),
      note: row.note,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
    );
  }

  static AssetContributionsTableCompanion toRowContribution(
    AssetContribution contribution,
  ) {
    return AssetContributionsTableCompanion.insert(
      id: contribution.id,
      assetId: contribution.assetId,
      amountMinorUnits: contribution.amount.amount,
      currency: contribution.amount.currency.code,
      contributedAt: contribution.contributedAt.millisecondsSinceEpoch,
      note: Value(contribution.note),
      createdAt: contribution.createdAt.millisecondsSinceEpoch,
      updatedAt: contribution.createdAt.millisecondsSinceEpoch,
    );
  }
}
