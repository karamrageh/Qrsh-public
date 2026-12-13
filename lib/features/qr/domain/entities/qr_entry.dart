/// A minimal QR entry used to exercise the domain/data boundary in Sprint 0.
///
/// This is not a product feature: no widget consumes it yet. It exists so the
/// in-memory mock repository and its tests have a real contract to verify.
class QrEntry {
  const QrEntry({
    required this.id,
    required this.title,
    required this.payload,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String payload;
  final DateTime createdAt;

  QrEntry copyWith({
    String? id,
    String? title,
    String? payload,
    DateTime? createdAt,
  }) {
    return QrEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QrEntry &&
          id == other.id &&
          title == other.title &&
          payload == other.payload &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hash(id, title, payload, createdAt);
}
