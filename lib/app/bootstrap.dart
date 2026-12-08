import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:sotuv_daftari/app/app.dart';
import 'package:sotuv_daftari/app/dev/book_benchmark.dart';
import 'package:sotuv_daftari/app/di.dart';
import 'package:sotuv_daftari/app/onboarding/set_up_gate.dart';
import 'package:sotuv_daftari/app/startup_error_app.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/data/db/app_database.dart';
import 'package:sotuv_daftari/data/db/open_database.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  _registerFontLicenses();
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
  const benchmark = !kReleaseMode && benchmarkRecords > 0;
  if (benchmark) unawaited(runBookBenchmark(records: benchmarkRecords));
  final languageCode = await _storedLanguage();
  runApp(
    App(
      clock: getIt<Clock>(),
      languageCode: languageCode,
      // The benchmark measures Home over its generated book.
      setUp: benchmark || await _isSetUp(),
    ),
  );
}

/// Whether the first-launch screens are done. A failed read never puts them
/// over data that may be there: the app opens on Home.
Future<bool> _isSetUp() async {
  try {
    return await resolveSetUp(settings: getIt(), books: getIt());
  } on Object catch (error) {
    debugPrint('[settings] set-up read failed: $error');
    return true;
  }
}

/// The language chosen in Settings, so the first frame is already in it.
/// A failed read only costs the default language until the book loads.
Future<String?> _storedLanguage() async {
  try {
    return (await getIt<SettingsRepository>().load()).languageCode;
  } on Object catch (error) {
    debugPrint('[settings] language read failed: $error');
    return null;
  }
}

/// Bundled fonts ship with their licenses (OFL for Onest, MIT for Phosphor);
/// they appear on the licenses page.
void _registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    final onest = await rootBundle.loadString('assets/fonts/onest/OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['Onest'], onest);
    final phosphor = await rootBundle.loadString(
      'assets/fonts/phosphor/LICENSE',
    );
    yield LicenseEntryWithLineBreaks(const ['Phosphor Icons'], phosphor);
  });
}
