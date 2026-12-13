import '../../domain/entities/qr_entry.dart';
import '../../domain/repositories/qr_repository.dart';

/// In-memory mock repository for initial development and automated tests.
///
/// No user data survives a process restart and no cloud resource is touched.
/// A future Supabase implementation must satisfy the same [QrRepository]
/// contract.
class InMemoryQrRepository implements QrRepository {
  InMemoryQrRepository({List<QrEntry> seed = const []})
    : _entries = {for (final entry in seed) entry.id: entry};

  final Map<String, QrEntry> _entries;

  @override
  Future<List<QrEntry>> readAll() async {
    final entries = _entries.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(entries);
  }

  @override
  Future<QrEntry?> findById(String id) async => _entries[id];

  @override
  Future<void> save(QrEntry entry) async {
    if (entry.id.trim().isEmpty) {
      throw ArgumentError.value(entry.id, 'entry.id', 'must not be empty');
    }
    _entries[entry.id] = entry;
  }

  @override
  Future<void> delete(String id) async {
    _entries.remove(id);
  }
}
