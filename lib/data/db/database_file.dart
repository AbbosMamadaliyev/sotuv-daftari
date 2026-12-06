import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// File name of the app database.
const String databaseFileName = 'sotuv_daftari.sqlite';

/// Directory that holds the database: Application Support on iOS (included in
/// iCloud device backups) and the app's `files/` directory on Android
/// (included in Auto Backup) — spec §10.
Future<Directory> databaseDirectory() => getApplicationSupportDirectory();

Future<File> databaseFile() async =>
    File(p.join((await databaseDirectory()).path, databaseFileName));
