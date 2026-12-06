import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sotuv_daftari/data/db/database_file.dart';

/// TEMPORARY (Phase 1.5, removed in Phase 3): proves that the `sqlite3` 3.x
/// build hooks ship a working SQLite on this platform — opens a file database
/// in the real database directory on a background isolate, writes, reads,
/// then deletes it. Debug builds only; logs one `[db-smoke]` line.
Future<void> runDbSmokeCheck() async {
  final dir = await databaseDirectory();
  final file = File(p.join(dir.path, 'smoke_check.sqlite'));
  final db = _SmokeDatabase(NativeDatabase.createInBackground(file));
  try {
    await db.customStatement(
      'CREATE TABLE IF NOT EXISTS smoke (id INTEGER PRIMARY KEY, v TEXT NOT NULL)',
    );
    await db.customInsert(
      'INSERT INTO smoke (v) VALUES (?)',
      variables: [Variable.withString('ok')],
    );
    final row = await db
        .customSelect(
          'SELECT sqlite_version() AS version, '
          '(SELECT count(*) FROM smoke) AS rows',
        )
        .getSingle();
    debugPrint(
      '[db-smoke] OK sqlite=${row.read<String>('version')} '
      'rows=${row.read<int>('rows')} dir=${dir.path}',
    );
  } on Object catch (error, stack) {
    debugPrint('[db-smoke] FAILED $error\n$stack');
  } finally {
    await db.close();
    if (file.existsSync()) file.deleteSync();
  }
}

class _SmokeDatabase extends GeneratedDatabase {
  _SmokeDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  Iterable<TableInfo<Table, dynamic>> get allTables => const [];

  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => const [];
}
