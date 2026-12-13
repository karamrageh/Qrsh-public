import 'money.dart';

/// Money the user put into an asset, recorded as a fact with its date.
///
/// A contribution is not a valuation. What was paid in and what the thing is
/// worth are two different facts: the second moves without the first, and a
/// growth indicator that cannot tell them apart can only report a gap, never
/// what caused it.
class AssetContribution {
  const AssetContribution({
    required this.id,
    required this.assetId,
    required this.amount,
    required this.contributedAt,
    this.note,
    required this.createdAt,
  });

  final String id;
  final String assetId;
  final Money amount;
  final DateTime contributedAt;
  final String? note;
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AssetContribution &&
          other.id == id &&
          other.assetId == assetId &&
          other.amount == amount &&
          other.contributedAt == contributedAt &&
          other.note == note &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      Object.hash(id, assetId, amount, contributedAt, note, createdAt);
}
