import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sotuv_daftari/data/db/app_database.dart';
import 'package:sotuv_daftari/data/db/database_file.dart';

/// The app database file, opened lazily on a background isolate (SQL never
/// blocks the UI thread). Default rollback journal, no WAL: the database is
/// always one self-contained file, which keeps platform backups and the
/// restore safety copy simple (PLAN.md §9).
AppDatabase openAppDatabase() => AppDatabase(
  LazyDatabase(() async {
    await (await databaseDirectory()).create(recursive: true);
    return NativeDatabase.createInBackground(await databaseFile());
  }),
);

extension AppDatabaseOpening on AppDatabase {
  /// Opens the file and runs migrations now, so startup fails loudly
  /// (e.g. [DatabaseTooNewException]) instead of on the first screen.
  Future<void> ensureOpen() => customSelect('SELECT 1').get();
}

/// Whether [error] (as thrown by [AppDatabaseOpening.ensureOpen]) means the
/// file comes from a newer app version. Errors from the background isolate
/// arrive wrapped (drift's remote exception), which keeps the cause's text.
bool isDatabaseTooNew(Object error) =>
    error is DatabaseTooNewException ||
    '$error'.startsWith('DatabaseTooNewException:');
