// Simulator tour of Phase 10: the first launch (language → currency → first
// product), Settings (currency sheet, categories, about, licenses, privacy)
// and the empty states, in uz/ru, light/dark and 1.3× text. Run with
// tool/sim_tour.sh on a fresh install (uninstall the app first).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sotuv_daftari/app/app.dart';
import 'package:sotuv_daftari/app/dev/dev_appearance.dart';
import 'package:sotuv_daftari/app/di.dart';
import 'package:sotuv_daftari/app/onboarding/set_up_gate.dart';
import 'package:sotuv_daftari/app/routes.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/data/db/app_database.dart' show AppDatabase;
import 'package:sotuv_daftari/data/db/open_database.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('onboarding and settings tour', (tester) async {
    configureDependencies();
    await getIt<AppDatabase>().ensureOpen();
    final setUp = await resolveSetUp(settings: getIt(), books: getIt());
    expect(setUp, isFalse, reason: 'start from a fresh install');
    devAppearance.value = const DevAppearance(themeMode: ThemeMode.light);
    runApp(App(clock: getIt<Clock>(), setUp: setUp));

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

    Finder row(String label) => find.widgetWithText(AppListRow, label);
    Finder button(String label) => find.widgetWithText(AppButton, label);
    Finder inSheet(String text) =>
        find.descendant(of: find.byType(AppSheet), matching: find.text(text));
    void appearance(ThemeMode mode, [double? scale]) =>
        devAppearance.value = DevAppearance(themeMode: mode, textScale: scale);
    Future<void> back() async {
      await tap(find.byType(BackButton), frames: 14);
    }

    await settle(20);
    // First launch.
    await shot('01_welcome_uz_light');
    await tap(find.text('Русский'), frames: 14);
    await shot('02_welcome_ru_light');
    await tap(button('Продолжить'), frames: 14);
    await shot('03_currency_ru_light');
    await tap(find.text('Доллар США'));
    await shot('04_currency_usd_ru_light');
    await back();
    appearance(ThemeMode.dark);
    await shot('05_welcome_ru_dark');
    await tap(button('Продолжить'), frames: 14);
    await shot('06_currency_ru_dark');
    await tap(button('Продолжить'), frames: 14);
    await shot('07_product_ru_dark');
    appearance(ThemeMode.dark, 1.3);
    await tester.enterText(
      find.byType(TextField),
      'Футболка хлопковая оверсайз, размер XXL',
    );
    await shot('08_product_ru_dark_13');
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(6);
    await tap(button('Начать'), frames: 20);
    await shot('09_home_ru_dark_13');

    // The door is one-way.
    GoRouter.of(
      tester.element(find.byType(Scaffold).first),
    ).go(AppRoutes.welcome);
    await settle(14);
    expect(find.text('Выберите язык'), findsNothing);

    // Settings.
    appearance(ThemeMode.light);
    await tap(find.text('Ещё'));
    await tap(row('Настройки'), frames: 14);
    await shot('10_settings_ru_light');
    await tap(row('Язык'), frames: 14);
    await tap(inSheet('Oʻzbekcha'), frames: 16);
    await shot('11_settings_uz_light');
    await tap(row('Valyuta'), frames: 14);
    await shot('12_currency_sheet_uz_light');
    await tap(inSheet('Oʻzbek soʻmi'), frames: 16);
    await shot('13_settings_som_uz_light');
    await tap(row('Xarajat toifalari'), frames: 14);
    await shot('14_categories_uz_light');
    await back();
    await tap(row('Ilova haqida'), frames: 14);
    await shot('15_about_uz_light');
    await tap(row('Litsenziyalar'), frames: 20);
    await shot('16_licenses_uz_light');
    await back();
    await back();
    await tap(row('Maxfiylik siyosati'), frames: 14);
    await shot('17_privacy_uz_light');
    appearance(ThemeMode.dark, 1.3);
    await shot('18_privacy_uz_dark_13');
    await back();
    await shot('19_settings_uz_dark_13');
    await tap(row('Valyuta'), frames: 14);
    await shot('20_currency_sheet_uz_dark_13');
    Navigator.of(tester.element(find.byType(AppSheet).first)).pop();
    await settle(14);

    // Empty states (the book has one product and no records).
    for (final (label, name) in [
      ('Tarix', '21_history_empty'),
      ('Xarajatlar', '22_expenses_empty'),
      ('Nasiyalar', '23_owed_empty'),
      ('Excelga eksport', '24_export_empty'),
    ]) {
      await tap(find.text('Boshqa'));
      await tap(find.text('Boshqa'));
      await tap(row(label), frames: 14);
      await shot('${name}_uz_dark_13');
    }
    await tap(find.text('Arxiv'), frames: 14);
    await shot('25_archive_empty_uz_dark_13');
    await tap(find.text('Mahsulotlar'), frames: 14);
    await shot('26_products_uz_dark_13');
    await tap(find.text('Asosiy'), frames: 14);
    await shot('27_home_uz_dark_13');

    final settings = await getIt<SettingsRepository>().load();
    expect(settings.onboardingDone, isTrue);
    expect(settings.currencyCode, 'UZS');
    devAppearance.value = const DevAppearance();
    await settle(10);
  });
}
