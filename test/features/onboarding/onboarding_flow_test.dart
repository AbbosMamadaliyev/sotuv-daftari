import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sotuv_daftari/data/platform/device_files.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/features/backup/presentation/restore_preview_sheet.dart';
import 'package:sotuv_daftari/features/dashboard/presentation/home_screen.dart';
import 'package:sotuv_daftari/features/onboarding/presentation/currency_step_screen.dart';
import 'package:sotuv_daftari/features/onboarding/presentation/first_product_screen.dart';
import 'package:sotuv_daftari/features/onboarding/presentation/welcome_screen.dart';

import '../../app/app_test_utils.dart';
import '../../app/fake_device_files.dart';
import '../../data/backup/backup_format_test.dart'
    show expectSameBook, sampleBook;
import '../backup/backup_flow_test.dart'
    show button, fileOf, otherPhone, settingsOf;
import '../record_flow_utils.dart';

/// The choice rows on screen: (label, value, selected).
List<(String, String?, bool)> choices(WidgetTester tester) => [
  for (final row in tester.widgetList<AppChoiceRow>(find.byType(AppChoiceRow)))
    (row.label, row.value, row.selected),
];

void main() {
  testWidgets('a new phone: language → currency → first product → Home, '
      'each step saved as it is tapped', (tester) async {
    usePhone(tester);
    await pumpTestApp(tester, setUp: false);
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.byType(AppBottomBar), findsNothing);
    expect(find.text('Tilni tanlang'), findsOneWidget);
    expect(choices(tester), [
      ('Oʻzbekcha', null, true),
      ('Русский', null, false),
    ]);

    // The app switches language as soon as one is tapped.
    await tap(tester, find.text('Русский'));
    expect(find.text('Выберите язык'), findsOneWidget);
    expect((await settingsOf(tester)).languageCode, 'ru');

    await tap(tester, button('Продолжить'));
    expect(find.byType(CurrencyStepScreen), findsOneWidget);
    // So'm by default, its sign in the app language.
    expect(choices(tester).first, ('Узбекский сум', 'сум', true));
    expect(choices(tester), hasLength(8));
    await tap(tester, find.text('Доллар США'));
    var settings = await settingsOf(tester);
    expect((settings.currencyCode, settings.currencySymbol), ('USD', r'$'));
    expect(choices(tester)[1], ('Доллар США', r'$', true));

    // Back steps through the screens; the choices stay.
    await tap(tester, find.byType(BackButton));
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(choices(tester)[1], ('Русский', null, true));
    await tap(tester, button('Продолжить'));
    expect(choices(tester)[1].$3, isTrue);
    await tap(tester, button('Продолжить'));

    expect(find.byType(FirstProductScreen), findsOneWidget);
    expect(find.textContaining('«Начальный остаток»'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '  Тетрадь  А5 ');
    await tap(tester, button('Начать'));

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(AppBottomBar), findsOneWidget);
    expect(find.text('Декабрь 2026'), findsOneWidget);
    final book = await loadBook(tester);
    expect(book.products.map((p) => p.name), ['Тетрадь А5']);
    expect(book.recordCount, 0);
    settings = await settingsOf(tester);
    expect(settings.onboardingDone, isTrue);
    expect(settings.languageCode, 'ru');

    // A one-way door: the first-launch screens can't be reached again.
    final router = GoRouter.of(tester.element(find.byType(HomeScreen)));
    router.go('/welcome/currency');
    await settleApp(tester);
    expect(find.byType(CurrencyStepScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('the product is optional: Start with no name goes to an empty '
      'Home in so\'m', (tester) async {
    usePhone(tester);
    await pumpTestApp(tester, setUp: false);
    await tap(tester, button('Davom etish'));
    expect(find.text('Qaysi valyutada savdo qilasiz?'), findsOneWidget);
    await tap(tester, button('Davom etish'));
    await tester.enterText(find.byType(TextField), '   ');
    await tap(tester, button('Boshlash'));

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Daftaringiz boʻsh'), findsOneWidget);
    expect((await loadBook(tester)).isEmpty, isTrue);
    final settings = await settingsOf(tester);
    expect(settings.onboardingDone, isTrue);
    expect((settings.currencyCode, settings.currencySymbol), ('UZS', 'soʻm'));
    expect(settings.languageCode, isNull);
  });

  testWidgets('a new phone can restore a backup instead: straight to Home, '
      'no Undo (nothing was replaced)', (tester) async {
    usePhone(tester);
    final files = FakeDeviceFiles()..nextPick = fileOf(otherPhone());
    await pumpTestApp(tester, setUp: false, files: files);

    await tap(tester, button('Zaxira nusxadan tiklash'));
    expect(find.byType(RestorePreviewSheet), findsOneWidget);
    // The phone is empty: no "will be replaced" warning.
    expect(
      find.textContaining('Bu telefondagi mahsulotlar va yozuvlar'),
      findsNothing,
    );
    await tap(
      tester,
      find.descendant(
        of: find.byType(RestorePreviewSheet),
        matching: button('Tiklash'),
      ),
    );

    expect(find.byType(WelcomeScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Zaxira nusxa tiklandi'), findsOneWidget);
    expect(find.text('Bekor qilish'), findsNothing);
    expect(files.safetyCopy, isNull);
    expectSameBook(await loadBook(tester), sampleBook());
    final settings = await settingsOf(tester);
    expect(settings.onboardingDone, isTrue);
    expect(settings.currencyCode, 'USD');
  });

  testWidgets("a file that isn't a backup is explained on the first screen", (
    tester,
  ) async {
    usePhone(tester);
    final files = FakeDeviceFiles()
      ..nextPick = PickedFile(
        name: 'photo.jpg',
        bytes: Uint8List.fromList([0xff, 0xd8]),
      );
    await pumpTestApp(tester, setUp: false, files: files);
    await tap(tester, button('Zaxira nusxadan tiklash'));
    expect(find.byType(RestorePreviewSheet), findsNothing);
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(
      find.widgetWithText(
        AppBanner,
        'Bu fayl Sotuv daftari zaxira nusxasi emas. '
        '«sotuv-daftari-backup-…» nomli faylni tanlang. Hech narsa oʻzgarmadi.',
      ),
      findsOneWidget,
    );
    expect((await settingsOf(tester)).onboardingDone, isFalse);
  });

  testWidgets('settings stored by an earlier run are shown checked', (
    tester,
  ) async {
    usePhone(tester);
    await pumpTestApp(tester, setUp: false, language: 'ru');
    expect(find.text('Выберите язык'), findsOneWidget);
    expect(choices(tester)[1], ('Русский', null, true));
  });
}
