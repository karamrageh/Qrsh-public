// ChangeNotifierProvider lives in the legacy entry point in Riverpod 3.
// The services are plain ChangeNotifiers; converting them to Notifier is a
// separate change and not one a provider graph needs.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../core/persistence/app_database.dart';
import '../core/persistence/app_database_factory.dart';
import '../core/settings/app_settings_controller.dart';
import '../core/settings/settings_storage.dart';
import '../features/backup/data/drive_destination.dart';
import '../features/backup/data/google_backup_account.dart';
import '../features/backup/data/google_identity.dart';
import '../features/backup/data/build_config.dart';
import '../features/backup/domain/account_backup_service.dart';
import '../features/finance/finance_service.dart';
import '../features/identity/domain/identity_service.dart';

/// The application's two long-lived services, reachable from any screen.
///
/// Screens used to take these by constructor and subscribe to them by hand,
/// which meant every screen held its own copy of the state and could decide
/// its own figure. They are provided once here, overridden by the root widget
/// with the instances it owns, and watched by the screens that need them.
final settingsProvider = ChangeNotifierProvider<AppSettingsController>(
  (ref) => throw UnimplementedError(
    'settingsProvider must be overridden by the root widget',
  ),
);

final financeProvider = ChangeNotifierProvider<FinanceService>(
  (ref) => throw UnimplementedError(
    'financeProvider must be overridden by the root widget',
  ),
);

/// The front door. Screens read it to lock the app; the root widget owns the
/// instance so the gate and the settings row see the same state.
final identityProvider = ChangeNotifierProvider<IdentityService>(
  (ref) => throw UnimplementedError(
    'identityProvider must be overridden by the root widget',
  ),
);

/// The backup service.
///
/// The default is null, not a throw and not a construction: this provider is
/// read by widgets that may mount in a scope the root widget has not overridden
/// (a preview route, a test, the shell before the app is ready), and a provider
/// that throws when it cannot build turns every one of those into a crash. The
/// root widget overrides it with the real service, built from the services it
/// owns.
///
/// It deliberately reads no other provider: a dependency that only exists under
/// an override must not be reachable from a widget that can mount without it.
final backupServiceProvider = FutureProvider<AccountBackupService?>(
  (ref) async => null,
);

/// Builds the real backup service. Called by the root widget, which is the only
/// place that owns the database, the settings and the documents directory.
Future<AccountBackupService?> buildBackupService({
  required AppDatabase? database,
  required SettingsStorage storage,
}) async {
  if (database == null) return null;
  final documents = await getApplicationDocumentsDirectory();
  // The configuration this build was packaged with, read from the bundle. A
  // build without both client IDs cannot sign in at all, and the service says
  // so in words instead of letting Google refuse on his account's behalf.
  final config = await BuildConfig.load();
  final identity = await GoogleIdentityPlugin.create(
    clientId: config.googleClientId,
    serverClientId: config.googleServerClientId,
  );
  final account = GoogleBackupAccount(identity: identity);
  return AccountBackupService(
    database: database,
    account: account,
    destination: DriveDestination(client: http.Client(), account: account),
    storage: storage,
    scratchDirectory: documents.path,
    databasePath: backupDatabasePath(documents.path),
    configured: config.isConfigured,
  );
}

/// Where drift_flutter keeps the ledger on this platform: the documents
/// directory and the database name from [FinanceDatabaseFactory], with the
/// extension drift uses. Restore replaces this file, so it has to be the same
/// path the app opened.
String backupDatabasePath(String documentsPath) =>
    '$documentsPath/${FinanceDatabaseFactory.databaseName}.sqlite';
