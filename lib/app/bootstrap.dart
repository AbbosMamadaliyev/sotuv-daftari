import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:sotuv_daftari/app/app.dart';
import 'package:sotuv_daftari/app/dev/book_benchmark.dart';
import 'package:sotuv_daftari/app/di.dart';
import 'package:sotuv_daftari/app/startup_error_app.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/data/db/app_database.dart';
import 'package:sotuv_daftari/data/db/open_database.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.portraitUp,
  ]);
  configureDependencies();
  try {
    await getIt<AppDatabase>().ensureOpen();
  } on Object catch (error, stack) {
    // Never delete or recreate the file here: show what happened instead.
    // The screen goes up first so nothing (e.g. logging) can prevent it.
    runApp(StartupErrorApp(databaseTooNew: isDatabaseTooNew(error)));
    debugPrint('[database] open failed: $error\n$stack');
    return;
  }
  if (!kReleaseMode && benchmarkRecords > 0) {
    unawaited(runBookBenchmark(records: benchmarkRecords));
  }
  runApp(App(clock: getIt<Clock>()));
}
