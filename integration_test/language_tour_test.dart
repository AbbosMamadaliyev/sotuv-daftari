// Simulator tour of the language switch in Settings (decision #40): the row,
// its sheet, the switch both ways, in light, dark and 1.3× text. Run with
// tool/sim_tour.sh. Leaves the language at the default (Uzbek).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sotuv_daftari/app/app.dart';
import 'package:sotuv_daftari/app/dev/dev_appearance.dart';
import 'package:sotuv_daftari/app/di.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/data/db/app_database.dart' show AppDatabase;
import 'package:sotuv_daftari/data/db/open_database.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('language tour', (tester) async {
    configureDependencies();
    await getIt<AppDatabase>().ensureOpen();
    final settings = getIt<SettingsRepository>();
    await settings.setLanguage(null);
    devAppearance.value = const DevAppearance(themeMode: ThemeMode.light);
    runApp(App(clock: getIt<Clock>(), setUp: true));

    Future<void> settle([int frames = 8]) async {
      await Future<void>.delayed(Duration(milliseconds: 60 * frames));
      await tester.pump();
    }

    Future<void> shot(String name) async {
      await settle(10);
      debugPrint('SHOT:$name');
      await Future<void>.delayed(const Duration(milliseconds: 1400));
    }

    Future<void> tap(Finder finder, {int frames = 12}) async {
      await tester.ensureVisible(finder.first);
      await settle(3);
      await tester.tap(finder.first);
      await settle(frames);
    }

    Finder inSheet(String text) =>
        find.descendant(of: find.byType(AppSheet), matching: find.text(text));

    await settle(20);
    await tap(find.text('Boshqa'));
    await tap(find.widgetWithText(AppListRow, 'Sozlamalar'), frames: 14);
    await shot('01_settings_uz_light');
    await tap(find.widgetWithText(AppListRow, 'Til'), frames: 14);
    await shot('02_sheet_uz_light');
    await tap(inSheet('Русский'), frames: 16);
    await shot('03_settings_ru_light');
    await tap(find.widgetWithText(AppListRow, 'Язык'), frames: 14);
    await shot('04_sheet_ru_light');

    devAppearance.value = const DevAppearance(themeMode: ThemeMode.dark);
    await shot('05_sheet_ru_dark');
    Navigator.of(tester.element(find.byType(AppSheet).first)).pop();
    await settle(14);
    devAppearance.value = const DevAppearance(
      themeMode: ThemeMode.dark,
      textScale: 1.3,
    );
    await shot('06_settings_ru_dark_13');
    await tap(find.widgetWithText(AppListRow, 'Язык'), frames: 14);
    await shot('07_sheet_ru_dark_13');
    await tap(inSheet('Oʻzbekcha'), frames: 16);
    await shot('08_settings_uz_dark_13');
    await tap(find.text('Asosiy'), frames: 14);
    await shot('09_home_uz_dark_13');

    expect((await settings.load()).languageCode, 'uz');
    await settings.setLanguage(null);
    devAppearance.value = const DevAppearance();
    await settle(10);
  });
}
