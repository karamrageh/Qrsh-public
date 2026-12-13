import 'package:flutter_test/flutter_test.dart';
import 'package:qrsh/features/qr/data/repositories/in_memory_qr_repository.dart';
import 'package:qrsh/features/qr/domain/entities/qr_entry.dart';
import 'package:qrsh/features/qr/domain/repositories/qr_repository.dart';
import 'package:qrsh/features/qr/domain/usecases/list_qr_entries.dart';

void main() {
  QrEntry entry(String id, {int day = 1}) => QrEntry(
    id: id,
    title: 'Entry $id',
    payload: 'https://example.invalid/$id',
    createdAt: DateTime.utc(2026, 11, day),
  );

  test(
    'in-memory repository saves, reads, finds and deletes entries',
    () async {
      final QrRepository repository = InMemoryQrRepository();

      await repository.save(entry('a', day: 1));
      await repository.save(entry('b', day: 2));

      final entries = await repository.readAll();
      expect(entries, hasLength(2));
      expect(entries.map((e) => e.id), [
        'b',
        'a',
      ], reason: 'newest entries are listed first');
      expect(await repository.findById('a'), entry('a', day: 1));

      await repository.delete('a');
      expect(await repository.readAll(), hasLength(1));
      expect(await repository.findById('a'), isNull);
    },
  );

  test('use case depends only on the repository contract', () async {
    final QrRepository repository = InMemoryQrRepository(
      seed: [entry('seeded', day: 3)],
    );
    final useCase = ListQrEntries(repository);

    expect((await useCase()).single.id, 'seeded');
  });

  test('rejects entries with an empty id', () async {
    final repository = InMemoryQrRepository();

    await expectLater(repository.save(entry(' ')), throwsArgumentError);
  });
}
