/// Transaction categories and their type.
library;

/// The kind of transaction a category belongs to.
enum CategoryType { income, expense, transfer, fee, borrowing, repayment }

CategoryType categoryTypeFromString(String value) => switch (value) {
  'income' => CategoryType.income,
  'expense' => CategoryType.expense,
  'transfer' => CategoryType.transfer,
  'fee' => CategoryType.fee,
  'borrowing' => CategoryType.borrowing,
  'repayment' => CategoryType.repayment,
  _ => throw ArgumentError('Unknown category type: $value'),
};

/// A user-defined transaction category.
class Category {
  const Category({
    required this.id,
    required this.name,
    required this.type,
    this.icon = '',
    required this.createdAt,
  });

  final String id;
  final String name;
  final CategoryType type;
  final String icon;
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category &&
          other.id == id &&
          other.name == name &&
          other.type == type &&
          other.icon == icon &&
          other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(id, name, type, icon, createdAt);
}
