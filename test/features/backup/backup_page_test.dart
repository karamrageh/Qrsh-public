import 'dart:async';
import 'dart:typed_data';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as fl;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qrsh/core/localization/app_localizations.dart';
import 'package:qrsh/app/providers.dart';
import 'package:qrsh/core/persistence/app_database.dart';
import 'package:qrsh/core/settings/settings_storage.dart';
import 'package:qrsh/features/backup/domain/account_backup_service.dart';
import 'package:qrsh/features/backup/domain/backup_account.dart';
import 'package:qrsh/features/backup/domain/backup_destination.dart';
import 'package:qrsh/features/backup/presentation/backup_page.dart';
import 'package:qrsh/shared/widgets/qrsh_widgets.dart';

class _Account implements BackupAccount {
  String? email;

  @override
  Future<String?> currentEmail() async => email;

  @override
  Future<String> signIn() async => email = 'him@example.com';

  @override
  Future<void> signOut() async => email = null;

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

/// The service the screen talks to, with the answers a test sets and the calls
/// it records. The real one is covered by its own tests; this one exists so the
/// screen can be driven into every state without a network or a file.
class _Service extends AccountBackupService {
  _Service(this.answers)
    : super(
        database: AppDatabase(NativeDatabase.memory()),
        account: _Account(),
        destination: _Destination(),
        storage: InMemorySettingsStorage(),
        scratchDirectory: '/tmp',
        databasePath: '/tmp/live.db',
      );

  final Map<String, BackupStatus> answers;
  final List<String> calls = [];

  @override
  Future<BackupStatus> load() async => answers['load']!;

  @override
  Future<BackupStatus> signIn() async {
    calls.add('signIn');
    return answers['signIn'] ?? answers['load']!;
  }

  @override
  Future<BackupStatus> signOut() async {
    calls.add('signOut');
    return answers['signOut'] ?? answers['load']!;
  }

  @override
  Future<BackupStatus> backupNow() async {
    calls.add('backupNow');
    return answers['backupNow'] ?? answers['load']!;
  }
}

/// A service that is built but never answers: the state his screenshot showed.
class _HangingService extends _Service {
  _HangingService() : super({'load': const BackupStatus()});

  @override
  Future<BackupStatus> load() => Completer<BackupStatus>().future;
}

void main() {
  Future<void> pump(WidgetTester tester, _Service service) async {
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

  testWidgets(
    'with nobody signed in it asks for the account and nothing else',
    (tester) async {
      final service = _Service({'load': const BackupStatus()});
      await pump(tester, service);

      expect(find.byKey(const ValueKey('backup-sign-in')), findsOneWidget);
      expect(find.byKey(const ValueKey('backup-now')), findsNothing);
      expect(find.byKey(const ValueKey('backup-restore')), findsNothing);
      expect(find.byKey(const ValueKey('backup-encryption')), findsOneWidget);
    },
  );

  testWidgets(
    'signing in shows the account and the copy that is not there yet',
    (tester) async {
      final service = _Service({
        'load': const BackupStatus(),
        'signIn': const BackupStatus(signedInAs: 'him@example.com'),
      });
      await pump(tester, service);

      await tester.tap(find.byKey(const ValueKey('backup-sign-in')));
      await tester.pumpAndSettle();

      expect(service.calls, ['signIn']);
      expect(find.byKey(const ValueKey('backup-account')), findsOneWidget);
      expect(find.byKey(const ValueKey('backup-never')), findsOneWidget);
      expect(find.byKey(const ValueKey('backup-now')), findsOneWidget);
      expect(find.byKey(const ValueKey('backup-restore')), findsNothing);
    },
  );

  testWidgets('a copy already in the account is named with its time', (
    tester,
  ) async {
    final service = _Service({
      'load': BackupStatus(
        signedInAs: 'him@example.com',
        lastWrittenAt: DateTime(2026, 12, 17, 9, 30),
        lastSizeBytes: 20480,
      ),
    });
    await pump(tester, service);

    expect(find.byKey(const ValueKey('backup-last')), findsOneWidget);
    expect(find.textContaining('20 KB'), findsOneWidget);
    expect(find.byKey(const ValueKey('backup-restore')), findsOneWidget);
  });

  testWidgets('backing up asks the service once and says it landed', (
    tester,
  ) async {
    final service = _Service({
      'load': const BackupStatus(signedInAs: 'him@example.com'),
      'backupNow': BackupStatus(
        signedInAs: 'him@example.com',
        lastWrittenAt: DateTime(2026, 12, 17, 9, 30),
        lastSizeBytes: 20480,
      ),
    });
    await pump(tester, service);

    await tester.tap(find.byKey(const ValueKey('backup-now')));
    await tester.pumpAndSettle();

    expect(service.calls, ['backupNow']);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.byKey(const ValueKey('backup-last')), findsOneWidget);
  });

  testWidgets('a failure says which failure it is, in words', (tester) async {
    final service = _Service({
      'load': const BackupStatus(
        signedInAs: 'him@example.com',
        failure: BackupFailure.unreachable,
      ),
    });
    await pump(tester, service);

    expect(find.byKey(const ValueKey('backup-failure')), findsOneWidget);
    expect(find.textContaining('connection'), findsOneWidget);
  });

  testWidgets('a failure shows the step and the raw line behind details', (
    tester,
  ) async {
    final service = _Service({
      'load': const BackupStatus(
        signedInAs: 'him@example.com',
        failure: BackupFailure.unreachable,
        failedStep: BackupStep.write,
        details: 'BackupDestinationUnavailable: could not look for copy: 403',
      ),
    });
    await pump(tester, service);

    expect(
      find.byKey(const ValueKey('backup-failure-message')),
      findsOneWidget,
    );
    expect(find.textContaining('writing the copy'), findsOneWidget);
    // Closed until he asks for it.
    expect(find.byKey(const ValueKey('backup-details')), findsNothing);

    await tester.ensureVisible(
      find.byKey(const ValueKey('backup-details-toggle')),
    );
    await tester.tap(find.byKey(const ValueKey('backup-details-toggle')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('backup-details')), findsOneWidget);
    expect(find.textContaining('403'), findsOneWidget);
  });

  testWidgets('retry repeats the step that failed, not the whole screen', (
    tester,
  ) async {
    final service = _Service({
      'load': const BackupStatus(
        signedInAs: 'him@example.com',
        failure: BackupFailure.unreachable,
        failedStep: BackupStep.write,
        details: 'offline',
      ),
    });
    await pump(tester, service);

    await tester.ensureVisible(find.byKey(const ValueKey('backup-retry')));
    await tester.tap(find.byKey(const ValueKey('backup-retry')));
    await tester.pumpAndSettle();

    // A failed write retried is a write, not a reload of the status.
    expect(service.calls, ['backupNow']);
  });

  testWidgets('a load that never answers still draws a card and a retry', (
    tester,
  ) async {
    final service = _HangingService();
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
          home: BackupPage(
            service: service,
            readyDeadline: const Duration(milliseconds: 50),
          ),
        ),
      ),
    );
    await tester.pump();
    // Still waiting, and that is allowed to be a spinner only for this long.
    expect(find.byType(QrshLoadingState), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    // The deadline passed: the screen is a card and a button, never a spinner.
    expect(find.byType(QrshLoadingState), findsNothing);
    expect(find.byKey(const ValueKey('backup-failure')), findsOneWidget);
    expect(find.byKey(const ValueKey('backup-retry')), findsOneWidget);
  });

  testWidgets('a service that never comes up is a card, not a spinner', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // The exact defect he hit: the service is never built.
          backupServiceProvider.overrideWith(
            (ref) => Completer<AccountBackupService?>().future,
          ),
        ],
        child: MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            fl.GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            AppLocalizations(),
          ],
          home: const BackupPage(readyDeadline: Duration(milliseconds: 50)),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    expect(find.byType(QrshLoadingState), findsNothing);
    expect(find.byKey(const ValueKey('backup-failure')), findsOneWidget);
    expect(find.byKey(const ValueKey('backup-retry')), findsOneWidget);
  });

  testWidgets('at a larger text scale nothing overflows', (tester) async {
    final service = _Service({
      'load': BackupStatus(
        signedInAs: 'a-long-account-name@example.com',
        lastWrittenAt: DateTime(2026, 12, 17, 9, 30),
        lastSizeBytes: 1048576,
        failure: BackupFailure.unreachable,
      ),
    });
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
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: BackupPage(service: service),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('backup-now')), findsOneWidget);
  });
}
