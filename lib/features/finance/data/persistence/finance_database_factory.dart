import 'package:drift_flutter/drift_flutter.dart';

import 'app_database.drift.dart';

/// Opens the durable financial database for the current platform.
///
/// On native (Android) this is a SQLite file in the application documents
/// directory. On the web it uses the drift WebAssembly backend. The database
/// name is fixed so the schema and data are stable across restarts.
abstract final class FinanceDatabaseFactory {
  static const String databaseName = 'qrsh_finance';

  /// Constructs the [AppDatabase] for the current platform.
  static AppDatabase create() {
    return AppDatabase(
      driftDatabase(
        name: databaseName,
        web: DriftWebOptions(
          sqlite3Wasm: Uri.parse('sqlite3.wasm'),
          driftWorker: Uri.parse('drift_worker.js'),
        ),
      ),
    );
  }
}
