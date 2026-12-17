import 'dart:typed_data';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/app/providers.dart';
import 'package:qrsh/core/persistence/app_database.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/features/backup/domain/account_backup_service.dart';
import 'package:qrsh/features/backup/domain/backup_account.dart';
import 'package:qrsh/features/backup/domain/backup_destination.dart';
import 'package:qrsh/features/finance/finance_service.dart';
import 'package:qrsh/features/shell/presentation/app_shell.dart';

class _Account implements BackupAccount {
  @override
  Future<String?> currentEmail() async => 'him@example.com';
  @override
  Future<String> signIn() async => 'him@example.com';
  @override
  Future<void> signOut() async {}
  @override
  Future<Map<String, String>> authorizationHeaders() async => const {};
}

class _Destination implements BackupDestination {
  @override
  Future<RemoteCopy?> describe(String name) async => null;
  @override
  Future<Uint8List?> get(String name) async => null;
  @override
  Future<void> put(String name, Uint8List bytes) async {}
}

/// A service that records whether the automatic copy was attempted, and does
/// nothing else: the copy itself is covered by the service's own tests.
class _Recording extends AccountBackupService {
  _Recording()
    : super(
        database: AppDatabase(NativeDatabase.memory()),
        account: _Account(),
        destination: _Destination(),
        storage: InMemorySettingsStorage(),
        scratchDirectory: '/tmp',
        databasePath: '/tmp/live.db',
      );

  int dueCalls = 0;

  @override
  Future<BackupStatus> backupIfDue({
    Duration every = const Duration(hours: 12),
  }) async {
    dueCalls++;
    return const BackupStatus();
  }
}

void main() {
  testWidgets('the automatic backup mounts in the shell without throwing', (
    tester,
  ) async {
    final settings = AppSettingsController(
      storage: InMemorySettingsStorage({
        AppSettingsController.onboardingKey: 'true',
      }),
    );
    await settings.load();
    final finance = FinanceService(
      database: AppDatabase(NativeDatabase.memory()),
      settings: settings,
    );
    addTearDown(finance.close);
    final service = _Recording();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(
            (ref) => settings,
            disposeNotifier: false,
          ),
          financeProvider.overrideWith(
            (ref) => finance,
            disposeNotifier: false,
          ),
          backupServiceProvider.overrideWith((ref) async => service),
        ],
        child: const MaterialApp(home: AppShell()),
      ),
    );
    await tester.pumpAndSettle();

    // The defect this catches: mounting here used to throw from
    // didChangeDependencies, because the provider it read only exists under the
    // root widget's overrides.
    expect(tester.takeException(), isNull);
    expect(service.dueCalls, 1);
  });

  test('no widget in the backup feature reads a provider while mounting', () {
    final offenders = <String>[];

    for (final entity in Directory(
      'lib/features/backup',
    ).listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final lines = entity.readAsStringSync().split('\n');
      for (var i = 0; i < lines.length; i++) {
        if (!lines[i].contains('didChangeDependencies')) continue;
        // Reading a provider inside the mount callback is the shape of the bug:
        // the tree is not settled, and the scope above may not have its
        // overrides yet.
        final body = lines.skip(i).take(6).join('\n');
        if (body.contains('ref.read(') || body.contains('ref.watch(')) {
          offenders.add('${entity.path}:${i + 1}');
        }
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'these files read a provider during mount: ${offenders.join(', ')}',
    );
  });
}
