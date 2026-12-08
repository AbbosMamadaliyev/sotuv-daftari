import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/app/app.dart';
import 'package:sotuv_daftari/app/di.dart';
import 'package:sotuv_daftari/core/background.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';

import '../data/db_test_utils.dart';
import 'fake_device_files.dart';
import 'fake_reminder_scheduler.dart';

/// Today in app tests: 2026-12-07 10:00 (December open; November closed).
final DateTime appTestNow = DateTime(2026, 12, 7, 10);

/// Registers dependencies over a fresh in-memory database, stores the Settings
/// [language] (`null`: the default, Uzbek), marks the book [setUp] (`false`:
/// the app opens on the first-launch screens), runs [seed] (writes through
/// the registered repositories) and pumps the real app with
/// a clock that ticks 1 ms per read. Notifications go to [reminders] and
/// shared / picked files to [files] (fresh fakes by default); backups are
/// encoded inline. Everything is torn down after the test.
///
/// The database lives in the test's fake-async zone, so every database call
/// must be driven by pumps ([drive]); `runAsync` would deadlock on it.
Future<TestClock> pumpTestApp(
  WidgetTester tester, {
  String? language,
  bool setUp = true,
  List<Locale> deviceLocales = const [Locale('uz', 'UZ')],
  DateTime? now,
  Future<void> Function()? seed,
  FakeReminderScheduler? reminders,
  FakeDeviceFiles? files,
}) async {
  tester.platformDispatcher.localesTestValue = deviceLocales;
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  final clock = TestClock(now ?? appTestNow);
  configureDependencies(
    database: memoryDatabase(),
    clock: clock,
    reminders: reminders ?? FakeReminderScheduler(),
    files: files ?? FakeDeviceFiles(),
    work: const InlineWork(),
  );
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await drive(tester, () async => getIt.reset());
  });
  if (language != null) {
    await drive(
      tester,
      () => getIt<SettingsRepository>().setLanguage(language),
    );
  }
  if (setUp) {
    await drive(tester, () => getIt<SettingsRepository>().completeOnboarding());
  }
  if (seed != null) await drive(tester, seed);
  await tester.pumpWidget(
    App(clock: clock, languageCode: language, setUp: setUp),
  );
  await settleApp(tester);
  return clock;
}

/// Runs [body] (database work) while pumping frames until it completes.
Future<T> drive<T>(WidgetTester tester, Future<T> Function() body) async {
  late T result;
  Object? error;
  StackTrace? stack;
  var done = false;
  unawaited(
    body().then(
      (value) {
        result = value;
        done = true;
      },
      onError: (Object e, StackTrace s) {
        error = e;
        stack = s;
        done = true;
      },
    ),
  );
  for (var i = 0; i < 200 && !done; i++) {
    await tester.pump(const Duration(milliseconds: 10));
  }
  if (!done) fail('database work did not finish');
  if (error != null) Error.throwWithStackTrace(error!, stack!);
  return result;
}

/// Lets database work and the new snapshot reach the screen, then settles
/// animations.
Future<void> settleApp(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
  await tester.pumpAndSettle();
}
