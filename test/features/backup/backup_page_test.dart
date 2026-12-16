import 'dart:typed_data';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as fl;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_localizations.dart';
import 'package:qrsh/core/persistence/app_database.dart';
import 'package:qrsh/core/settings/app_settings_controller.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/features/backup/domain/backup_folder.dart';
import 'package:qrsh/features/backup/domain/backup_service.dart';
import 'package:qrsh/features/backup/domain/device_key.dart';
import 'package:qrsh/features/backup/presentation/backup_page.dart';
import 'package:qrsh/features/finance/domain/entities/account.dart';
import 'package:qrsh/features/finance/finance_service.dart';

class _Folder implements BackupFolder {
  _Folder();
  bool granted = true;
  final Map<String, Uint8List> files = {};

  @override
  Future<bool> isGranted() async => granted;
  @override
  Future<bool> choose() async {
    granted = true;
    return true;
  }

  @override
  Future<void> write(String name, Uint8List bytes) async => files[name] = bytes;
  @override
  Future<Uint8List?> read(String name) async => files[name];
  @override
  Future<List<String>> list() async => files.keys.toList();
}

class _DeviceKey implements DeviceKey {
  _DeviceKey();
  bool available = true;

  @override
  Future<bool> isAvailable() async => available;
  @override
  Future<Uint8List> wrap(List<int> key) async =>
      Uint8List.fromList(key.reversed.toList());
  @override
  Future<Uint8List> unwrap(List<int> wrapped) async =>
      Uint8List.fromList(wrapped.reversed.toList());
  @override
  Future<void> reset() async {}
}

/// Watches the request the screen makes. The write itself is real file I/O and
/// is covered by the service tests, where it can be awaited directly.
class _RecordingService extends BackupService {
  _RecordingService({
    required super.database,
    required super.folder,
    required super.deviceKey,
    required super.storage,
    required super.scratchDirectory,
    required super.databasePath,
  });

  final List<(String, String)> written = [];

  @override
  Future<BackupStatus> backupNow({
    required String passphrase,
    required String recoveryCode,
  }) async {
    written.add((passphrase, recoveryCode));
    return BackupStatus(
      lastWrittenAt: DateTime(2026, 1, 2, 9, 30),
      lastSizeBytes: 2048,
      folderGranted: true,
    );
  }
}

void main() {
  late Directory scratch;
  late AppDatabase database;
  late FinanceService finance;
  late _Folder folder;
  late BackupService service;

  setUp(() async {
    scratch = Directory.systemTemp.createTempSync('qrsh_backup_page_');
    database = AppDatabase(NativeDatabase(File('${scratch.path}/live.db')));
    final settings = AppSettingsController(storage: InMemorySettingsStorage());
    await settings.load();
    finance = FinanceService(database: database, settings: settings);
    await finance.initialize();
    final account = await finance.createAccount(
      name: 'Cash',
      type: AccountType.cash,
    );
    await finance.addIncome(
      accountId: account.id,
      categoryId: 'cat-income',
      amountMinorUnits: 100000,
    );
    folder = _Folder();
    service = BackupService(
      database: database,
      folder: folder,
      deviceKey: _DeviceKey(),
      storage: InMemorySettingsStorage(),
      scratchDirectory: scratch.path,
      databasePath: '${scratch.path}/live.db',
    );
  });

  tearDown(() async {
    await finance.close();
    if (scratch.existsSync()) scratch.deleteSync(recursive: true);
  });

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            fl.GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            AppLocalizations(),
          ],
          home: BackupPage(service: service),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('with no backup it says so, and never shows a zero', (
    tester,
  ) async {
    await pump(tester);

    expect(find.byKey(const ValueKey('backup-never')), findsOneWidget);
    expect(find.text('No backup yet'), findsOneWidget);
    expect(find.byKey(const ValueKey('backup-status')), findsNothing);
    expect(find.textContaining('0 B'), findsNothing);
  });

  testWidgets('a lost folder says backups have stopped and offers the picker', (
    tester,
  ) async {
    folder.granted = false;
    await pump(tester);

    expect(find.byKey(const ValueKey('backup-stopped')), findsOneWidget);
    expect(find.byKey(const ValueKey('backup-choose-folder')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('backup-choose-folder')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('backup-folder')), findsOneWidget);
    expect(folder.granted, isTrue);
  });

  testWidgets(
    'backing up asks for a passphrase and shows the recovery code once',
    (tester) async {
      final recorder = _RecordingService(
        database: database,
        folder: folder,
        deviceKey: _DeviceKey(),
        storage: InMemorySettingsStorage(),
        scratchDirectory: scratch.path,
        databasePath: '${scratch.path}/live.db',
      );
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              fl.GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              AppLocalizations(),
            ],
            home: BackupPage(service: recorder),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('backup-now')));
      await tester.pumpAndSettle();

      final code = find.byKey(const ValueKey('backup-recovery-code'));
      expect(code, findsOneWidget);
      final shown = (tester.widget<SelectableText>(code)).data!;
      expect(shown.split('-').length, 8);

      // The save button stays disabled until he has saved the code and typed a
      // passphrase: a code nobody wrote down is a backup nobody can open.
      final save = find.widgetWithText(FilledButton, 'Save');
      expect(tester.widget<FilledButton>(save).onPressed, isNull);

      await tester.enterText(find.byType(TextField).first, 'a passphrase');
      await tester.tap(find.byKey(const ValueKey('backup-recovery-saved')));
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(save).onPressed, isNotNull);

      await tester.tap(save);
      await tester.pumpAndSettle();

      // Exactly one request, carrying the passphrase he typed and the code he
      // was shown, and the dialog closes behind it.
      expect(recorder.written.length, 1);
      expect(recorder.written.single.$1, 'a passphrase');
      expect(recorder.written.single.$2, shown);
      expect(find.byKey(const ValueKey('backup-recovery-code')), findsNothing);
      expect(find.byKey(const ValueKey('backup-status')), findsOneWidget);
    },
  );

  testWidgets('the screen states what is in the backup and what is not', (
    tester,
  ) async {
    await pump(tester);

    expect(find.byKey(const ValueKey('backup-what-is-out')), findsOneWidget);
    expect(find.textContaining('demonstration data'), findsOneWidget);
    expect(find.textContaining('only your passphrase'), findsOneWidget);
  });

  testWidgets('restore with no backups says so instead of opening a picker', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.byKey(const ValueKey('backup-restore')));
    await tester.pumpAndSettle();

    expect(find.text('No backups in that folder'), findsOneWidget);
  });
  testWidgets(
    'at a larger text scale nothing overflows and every row is whole',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
            child: MaterialApp(
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                fl.GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
                AppLocalizations(),
              ],
              home: BackupPage(service: service),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('backup-never')), findsOneWidget);
    },
  );
}
