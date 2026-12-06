import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:sotuv_daftari/app/app.dart';
import 'package:sotuv_daftari/app/di.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/data/db/db_smoke_check.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.portraitUp,
  ]);
  configureDependencies();
  if (kDebugMode) unawaited(runDbSmokeCheck());
  runApp(App(clock: getIt<Clock>()));
}
