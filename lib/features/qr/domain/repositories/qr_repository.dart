import '../entities/qr_entry.dart';

/// Contract for QR persistence. The data layer implements this; domain code
/// never depends on Flutter, Supabase, or any concrete storage technology.
abstract interface class QrRepository {
  Future<List<QrEntry>> readAll();

  Future<QrEntry?> findById(String id);

  Future<void> save(QrEntry entry);

  Future<void> delete(String id);
}
