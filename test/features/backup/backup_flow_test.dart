import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/app/di.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/data/backup/backup_format.dart';
import 'package:sotuv_daftari/data/platform/device_files.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/app_settings.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';
import 'package:sotuv_daftari/features/backup/presentation/backup_screen.dart';
import 'package:sotuv_daftari/features/backup/presentation/restore_preview_sheet.dart';
import 'package:sotuv_daftari/features/dashboard/presentation/home_screen.dart';
import 'package:sotuv_daftari/features/quick_add/presentation/quick_add_sheet.dart';

import '../../app/app_test_utils.dart';
import '../../app/fake_device_files.dart';
import '../../data/backup/backup_format_test.dart'
    show expectSameBook, sampleBook;
import '../../data/db_test_utils.dart' show TestClock;
import '../record_flow_utils.dart';

Future<void> openBackup(WidgetTester tester) async {
  await tap(tester, find.text('Boshqa'));
  await tap(tester, find.widgetWithText(AppListRow, 'Sozlamalar'));
  await tap(tester, find.widgetWithText(AppListRow, 'Zaxira nusxa'));
  expect(find.byType(BackupScreen), findsOneWidget);
}

/// The value of the "label — value" row.
String? rowValue(WidgetTester tester, String label) =>
    tester.widget<AppListRow>(find.widgetWithText(AppListRow, label)).value;

Finder inPreview(Finder finder) =>
    find.descendant(of: find.byType(RestorePreviewSheet), matching: finder);

Finder button(String label) => find.widgetWithText(AppButton, label);

/// Another phone's backup (Uzbek, in dollars), saved on 5 December at
/// 15:00 in this phone's time zone.
Backup otherPhone() => Backup(
  kind: BackupKind.backup,
  appVersion: '1.0.0+1',
  exportedAt: DateTime(2026, 12, 5, 15).toUtc(),
  settings: const AppSettings(
    currencyCode: 'USD',
    currencySymbol: r'$',
    languageCode: 'uz',
    onboardingDone: true,
  ),
  book: sampleBook(),
);

PickedFile fileOf(Backup backup) => PickedFile(
  name: 'sotuv-daftari-backup-2026-12-05.json',
  bytes: encodeBackup(backup),
);

Future<AppSettings> settingsOf(WidgetTester tester) =>
    drive(tester, () => getIt<SettingsRepository>().load());

/// Same instant to the second (the test clock ticks 1 ms per read).
Matcher sameSecond(DateTime expected) => predicate<DateTime?>(
  (actual) =>
      actual != null &&
      actual.isUtc &&
      actual.difference(expected).inMilliseconds.abs() < 1000,
  'within a second of $expected (UTC)',
);

void main() {
  testWidgets('save a backup: the share sheet gets the whole book; "last '
      'backup" moves on only when it was sent', (tester) async {
    usePhone(tester);
    final files = FakeDeviceFiles();
    final clock = await pumpTestApp(tester, seed: seedMonth, files: files);
    await tap(tester, find.text('Boshqa'));
    await tap(tester, find.widgetWithText(AppListRow, 'Sozlamalar'));
    expect(rowValue(tester, 'Zaxira nusxa'), 'Hech qachon');
    await tap(tester, find.widgetWithText(AppListRow, 'Zaxira nusxa'));
    expect(rowValue(tester, 'Oxirgi zaxira nusxa'), 'Hech qachon');

    // Dismissed: nothing is marked.
    files.shareAccepted = false;
    await tap(tester, button('Zaxira nusxa olish'));
    expect(files.shared, hasLength(1));
    expect((await settingsOf(tester)).lastBackupAt, isNull);
    expect(find.text('Zaxira nusxa saqlandi'), findsNothing);

    files.shareAccepted = true;
    clock.time = DateTime(2026, 12, 7, 18, 45);
    await tap(tester, button('Zaxira nusxa olish'));
    final file = files.shared.last;
    expect(file.fileName, 'sotuv-daftari-backup-2026-12-07.json');
    expect(file.mimeType, 'application/json');
    expect(file.title, 'Sotuv daftari zaxira nusxasi');
    final backup = decodeBackup(file.bytes);
    expect(backup.kind, BackupKind.backup);
    expectSameBook(backup.book, await loadBook(tester));
    final savedAt = DateTime(2026, 12, 7, 18, 45).toUtc();
    expect(backup.exportedAt, sameSecond(savedAt));
    expect(backup.settings.currencySymbol, 'soʻm');
    expect(backup.settings.lastBackupAt, isNull);

    expect(find.text('Zaxira nusxa saqlandi'), findsOneWidget);
    expect((await settingsOf(tester)).lastBackupAt, sameSecond(savedAt));
    expect(rowValue(tester, 'Oxirgi zaxira nusxa'), 'Bugun');
    await tester.tap(find.byType(BackButton));
    await settleApp(tester);
    expect(rowValue(tester, 'Zaxira nusxa'), 'Bugun');
  });

  testWidgets('restore a backup: preview, replace, Home starts over; Undo '
      'puts the earlier book back', (tester) async {
    usePhone(tester);
    final files = FakeDeviceFiles();
    await pumpTestApp(tester, seed: seedMonth, files: files);
    final before = await loadBook(tester);
    final settingsBefore = await settingsOf(tester);
    files.nextPick = fileOf(otherPhone());

    await openBackup(tester);
    await tap(tester, button('Fayldan tiklash'));
    expect(find.text('Shu zaxira nusxa tiklansinmi?'), findsOneWidget);
    expect(rowValue(tester, 'Saqlangan'), '5 dekabr, 15:00');
    expect(rowValue(tester, 'Mahsulotlar'), '2');
    expect(rowValue(tester, 'Yozuvlar'), '10');
    expect(rowValue(tester, 'Sanalar'), '1 noyabr – 10 noyabr');
    expect(rowValue(tester, 'Valyuta'), r'$ (USD)');
    expect(
      find.textContaining('Bu telefondagi mahsulotlar va yozuvlar'),
      findsOneWidget,
    );

    await tap(tester, inPreview(button('Tiklash')));
    // Everything starts over on Home.
    expect(find.byType(RestorePreviewSheet), findsNothing);
    expect(find.byType(BackupScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Zaxira nusxa tiklandi'), findsOneWidget);
    expectSameBook(await loadBook(tester), sampleBook());
    final settings = await settingsOf(tester);
    expect((settings.currencyCode, settings.currencySymbol), ('USD', r'$'));
    // The file itself is the latest backup now.
    expect(settings.lastBackupAt, DateTime(2026, 12, 5, 15).toUtc());
    // The replaced book was kept first.
    final copy = decodeBackup(files.safetyCopy!);
    expect(copy.kind, BackupKind.safetyCopy);
    expectSameBook(copy.book, before);

    await tap(tester, find.text('Bekor qilish'));
    expect(find.text('Oldingi maʼlumotlar qaytarildi'), findsOneWidget);
    // No Undo of the Undo; the restored file's book is kept as the copy.
    expect(find.text('Bekor qilish'), findsNothing);
    expectSameBook(decodeBackup(files.safetyCopy!).book, sampleBook());
    expectSameBook(await loadBook(tester), before);
    // A restored phone counts as set up, whatever the copy says.
    expect(
      await settingsOf(tester),
      AppSettings(
        currencyCode: settingsBefore.currencyCode,
        currencySymbol: settingsBefore.currencySymbol,
        languageCode: settingsBefore.languageCode,
        lastBackupAt: settingsBefore.lastBackupAt,
        reopenedMonth: settingsBefore.reopenedMonth,
        remindersEnabled: settingsBefore.remindersEnabled,
        onboardingDone: true,
      ),
    );
  });

  testWidgets('the data from before the last restore can be put back '
      'later', (tester) async {
    usePhone(tester);
    final files = FakeDeviceFiles()
      ..safetyCopyClock = DateTime(2026, 12, 7, 9, 30).toUtc();
    await pumpTestApp(tester, seed: seedMonth, files: files);
    final before = await loadBook(tester);
    files.nextPick = fileOf(otherPhone());
    await openBackup(tester);
    const copyRow = 'Oxirgi tiklashdan oldingi maʼlumotlar';
    expect(find.text(copyRow), findsNothing);
    await tap(tester, button('Fayldan tiklash'));
    await tap(tester, inPreview(button('Tiklash')));
    // The snackbar goes away; the copy stays reachable from Backup.
    await tester.pump(const Duration(seconds: 10));
    await settleApp(tester);
    expect(find.text('Bekor qilish'), findsNothing);

    await openBackup(tester);
    final row = find.widgetWithText(AppListRow, copyRow);
    expect(
      find.descendant(of: row, matching: find.text('Bugun, 09:30')),
      findsOneWidget,
    );
    await tap(tester, row);
    expect(find.text('Oldingi maʼlumotlar qaytarilsinmi?'), findsOneWidget);
    expect(rowValue(tester, 'Mahsulotlar'), '2');
    await tap(tester, inPreview(button('Tiklash')));
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Oldingi maʼlumotlar qaytarildi'), findsOneWidget);
    expectSameBook(await loadBook(tester), before);
  });

  testWidgets('restoring onto an empty phone: no warning, no copy, no '
      'Undo', (tester) async {
    usePhone(tester);
    final files = FakeDeviceFiles()..nextPick = fileOf(otherPhone());
    await pumpTestApp(tester, files: files);
    await openBackup(tester);
    await tap(tester, button('Fayldan tiklash'));
    expect(
      find.textContaining('Bu telefondagi mahsulotlar va yozuvlar'),
      findsNothing,
    );
    await tap(tester, inPreview(button('Tiklash')));
    expect(find.text('Zaxira nusxa tiklandi'), findsOneWidget);
    expect(find.text('Bekor qilish'), findsNothing);
    expect(files.safetyCopy, isNull);
    expectSameBook(await loadBook(tester), sampleBook());
  });

  testWidgets('Cancel in the preview changes nothing', (tester) async {
    usePhone(tester);
    final files = FakeDeviceFiles()..nextPick = fileOf(otherPhone());
    await pumpTestApp(tester, seed: seedMonth, files: files);
    final before = await loadBook(tester);
    await openBackup(tester);
    await tap(tester, button('Fayldan tiklash'));
    await tap(tester, inPreview(button('Bekor qilish')));
    expect(find.byType(RestorePreviewSheet), findsNothing);
    expect(find.byType(BackupScreen), findsOneWidget);
    expectSameBook(await loadBook(tester), before);
    expect(files.safetyCopy, isNull);
  });

  testWidgets("files that can't be restored change nothing and say why", (
    tester,
  ) async {
    usePhone(tester);
    final files = FakeDeviceFiles();
    await pumpTestApp(tester, seed: seedMonth, files: files);
    final before = await loadBook(tester);
    await openBackup(tester);

    Future<void> pick(PickedFile? file, String message) async {
      files.nextPick = file;
      await tap(tester, button('Fayldan tiklash'));
      expect(find.byType(RestorePreviewSheet), findsNothing);
      expect(find.widgetWithText(AppBanner, message), findsOneWidget);
    }

    const notBackup =
        'Bu fayl Sotuv daftari zaxira nusxasi emas. '
        '«sotuv-daftari-backup-…» nomli faylni tanlang. Hech narsa oʻzgarmadi.';
    final bytes = encodeBackup(otherPhone());
    final json = jsonDecode(utf8.decode(bytes)) as Map<String, Object?>;
    await pick(
      PickedFile(name: 'photo.jpg', bytes: Uint8List.fromList([0xff, 0xd8])),
      notBackup,
    );
    await pick(
      PickedFile(
        name: 'new.json',
        bytes: utf8.encode(jsonEncode({...json, 'schemaVersion': 99})),
      ),
      'Bu zaxira nusxa ilovaning yangiroq versiyasida olingan. Ilovani '
      'yangilab, qaytadan urinib koʻring. Hech narsa oʻzgarmadi.',
    );
    await pick(
      PickedFile(name: 'cut.json', bytes: bytes.sublist(0, bytes.length - 40)),
      'Bu zaxira fayl buzilgan, uni tiklab boʻlmaydi. Hech narsa oʻzgarmadi.',
    );
    files.pickTooLarge = true;
    await pick(null, notBackup);

    // Cancelling the picker clears the message.
    files
      ..pickTooLarge = false
      ..nextPick = null;
    await tap(tester, button('Fayldan tiklash'));
    expect(find.byType(AppBanner), findsNothing);
    expectSameBook(await loadBook(tester), before);
    expect(files.safetyCopy, isNull);
  });

  testWidgets('no copy of the current data, no restore', (tester) async {
    usePhone(tester);
    final files = FakeDeviceFiles()
      ..nextPick = fileOf(otherPhone())
      ..failSafetyCopy = true;
    await pumpTestApp(tester, seed: seedMonth, files: files);
    final before = await loadBook(tester);
    await openBackup(tester);
    await tap(tester, button('Fayldan tiklash'));
    await tap(tester, inPreview(button('Tiklash')));
    expect(find.byType(RestorePreviewSheet), findsNothing);
    expect(find.byType(BackupScreen), findsOneWidget);
    expect(
      find.textContaining('Hozirgi maʼlumotlarning nusxasini saqlab'),
      findsOneWidget,
    );
    expectSameBook(await loadBook(tester), before);
  });

  testWidgets('after a restore the quick-add draft is gone (its product id '
      'means another product now)', (tester) async {
    usePhone(tester);
    final files = FakeDeviceFiles()..nextPick = fileOf(otherPhone());
    await pumpTestApp(tester, seed: seedMonth, files: files);
    final addButton = find.descendant(
      of: find.byType(AppBottomBar),
      matching: find.bySemanticsLabel('Yozuv qoʻshish'),
    );
    await tap(tester, addButton);
    await tap(tester, find.widgetWithText(AppChip, 'Daftar'));
    expect(find.byType(PickedProductField), findsOneWidget);
    await tester.tapAt(const Offset(20, 20)); // outside the sheet
    await settleApp(tester);
    expect(find.byType(QuickAddSheet), findsNothing);

    await openBackup(tester);
    await tap(tester, button('Fayldan tiklash'));
    await tap(tester, inPreview(button('Tiklash')));
    await tap(tester, addButton);
    expect(find.byType(QuickAddSheet), findsOneWidget);
    expect(find.byType(PickedProductField), findsNothing);
  });

  testWidgets('Home nudges 30 days after the first entry without a backup; '
      'one tap saves one', (tester) async {
    usePhone(tester);
    final files = FakeDeviceFiles();
    await pumpTestApp(
      tester,
      files: files,
      seed: () async {
        // The first product is from 20 November.
        await seedMonth();
        (getIt<Clock>() as TestClock).time = DateTime(2026, 12, 20, 10);
      },
    );
    final banner = find.widgetWithText(
      AppBanner,
      'Hali zaxira nusxa yoʻq: yozuvlaringiz faqat shu telefonda',
    );
    expect(banner, findsOneWidget);
    await tap(
      tester,
      find.descendant(of: banner, matching: find.text('Zaxira nusxa olish')),
    );
    expect(
      files.shared.single.fileName,
      'sotuv-daftari-backup-2026-12-20.json',
    );
    expect(find.text('Zaxira nusxa saqlandi'), findsOneWidget);
    expect(banner, findsNothing);
  });

  testWidgets('no nudge in the first 30 days', (tester) async {
    usePhone(tester);
    await pumpTestApp(
      tester,
      seed: () async {
        await seedMonth();
        (getIt<Clock>() as TestClock).time = DateTime(2026, 12, 19, 10);
      },
    );
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.textContaining('zaxira nusxa'), findsNothing);
  });

  testWidgets('the nudge counts days since the last backup (ru)', (
    tester,
  ) async {
    usePhone(tester);
    await pumpTestApp(
      tester,
      deviceLocales: const [Locale('ru')],
      seed: () async {
        await getIt<SettingsRepository>().markBackedUp(
          DateTime(2026, 11, 19, 20).toUtc(),
        );
        await seedMonth();
        (getIt<Clock>() as TestClock).time = DateTime(2026, 12, 21, 10);
      },
    );
    expect(find.text('Последняя копия: 32 дня назад'), findsOneWidget);
    expect(find.text('Сохранить копию'), findsOneWidget);
  });
}
