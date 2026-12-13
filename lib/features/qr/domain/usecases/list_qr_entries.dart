import '../entities/qr_entry.dart';
import '../repositories/qr_repository.dart';

/// Minimal use case proving the dependency rule: domain → repository contract.
class ListQrEntries {
  const ListQrEntries(this._repository);

  final QrRepository _repository;

  Future<List<QrEntry>> call() => _repository.readAll();
}
