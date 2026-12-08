// Simulator tour of backup, restore, the Home nudge and the CSV export
// (PLAN.md Phase 9 verification), with the phone's real share sheet, Files
// and file picker. Run with tool/sim_tour.sh: the script taps the system UI
// at `TAP_AT:` lines (device points measured on the iPhone 17 Pro Max,
// iOS 26.5). Start with no `sotuv-daftari-backup-<today>.json` in Files → On
// My iPhone, or "Save" asks to replace it.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sotuv_daftari/app/app.dart';
import 'package:sotuv_daftari/app/dev/dev_appearance.dart';
import 'package:sotuv_daftari/app/di.dart';
import 'package:sotuv_daftari/app/routes.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/data/db/app_database.dart' show AppDatabase;
import 'package:sotuv_daftari/data/db/open_database.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/repositories/book_repository.dart';
import 'package:sotuv_daftari/domain/repositories/expense_repository.dart';
import 'package:sotuv_daftari/domain/repositories/product_repository.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';
import 'package:sotuv_daftari/features/backup/presentation/restore_preview_sheet.dart';

/// The real time, or a moment in the past while the book is seeded.
final class _TourClock implements Clock {
  DateTime? fixed;

  @override
  DateTime now() => fixed ?? DateTime.now();
}

// The system UI, in device points (440 × 956).
const String _outside = '220,300'; // above the share sheet: dismiss
const String _copy = '74,855'; // share sheet → Copy (counts as sent)
const String _saveToFiles = '171,855'; // share sheet → Save to Files
const String _filesSave = '385,114'; // Files → Save
const String _firstFile = '77,262'; // picker → Recents → newest file
const String _pickerClose = '343,114'; // picker → ✕

/// A notebook started 40 days ago (never backed up), sales this month.
Future<int> _seed(_TourClock clock) async {
  final now = DateTime.now();
  final today = CalendarDate.fromDateTime(now);
  final month = today.yearMonth;
  CalendarDate thisMonth(int d) =>
      CalendarDate(month.year, month.month, d < today.day ? d : today.day);
  Money som(int major) => Money.major(major);
  final products = getIt<ProductRepository>();
  final purchases = getIt<PurchaseRepository>();
  final sales = getIt<SaleRepository>();

  final started = now.subtract(const Duration(days: 40));
  clock.fixed = DateTime(started.year, started.month, started.day, 12);
  final daftar = await products.create(
    const ProductDraft(name: 'Daftar A5, 96 varaq', sku: 'D-96'),
  );
  final ruchka = await products.create(const ProductDraft(name: 'Ruchka koʻk'));
  await purchases.add(
    PurchaseDraft(
      productId: daftar.id,
      quantity: 40,
      unitPrice: som(12000),
      date: CalendarDate.fromDateTime(started),
      isOpeningStock: true,
    ),
  );
  await purchases.add(
    PurchaseDraft(
      productId: ruchka.id,
      quantity: 60,
      unitPrice: const Money(183333), // 1 833,33 — tiyins in the CSV
      date: CalendarDate.fromDateTime(started),
      supplier: 'Chorsu',
    ),
  );
  clock.fixed = null;
  await sales.add(
    SaleDraft(
      productId: daftar.id,
      quantity: 3,
      unitPrice: som(18000),
      date: thisMonth(1),
      paymentStatus: PaymentStatus.owed,
      customerName: 'Ali aka',
      dueDate: today.addDays(10),
    ),
    paidNow: som(10000),
  );
  await sales.add(
    SaleDraft(
      productId: ruchka.id,
      quantity: 10,
      unitPrice: som(3500),
      date: thisMonth(3),
      channel: 'Instagram',
      note: 'Narx "chegirma"; 2 qator',
    ),
  );
  final categories =
      (await getIt<BookRepository>().loadBook()).expenseCategories;
  await getIt<ExpenseRepository>().add(
    ExpenseDraft(
      amount: som(15000),
      categoryId: categories.first.id,
      date: thisMonth(2),
      note: 'Taksi',
    ),
  );
  return ruchka.id;
}

void main() {
  // Fully live: real frames, real animations in the recording.
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('backup, restore and export tour', (tester) async {
    final clock = _TourClock();
    configureDependencies(clock: clock);
    await getIt<AppDatabase>().ensureOpen();
    final ruchka = await _seed(clock);
    runApp(App(clock: clock, setUp: true));

    Future<void> settle([int frames = 8]) async {
      await Future<void>.delayed(Duration(milliseconds: 60 * frames));
      await tester.pump();
    }

    Future<void> shot(String name) async {
      await settle(10);
      debugPrint('SHOT:$name');
      await Future<void>.delayed(const Duration(milliseconds: 1400));
    }

    Future<void> tap(Finder finder, {int frames = 10}) async {
      await tester.ensureVisible(finder.first);
      await settle(3);
      await tester.tap(finder.first);
      await settle(frames);
    }

    /// Taps system UI through the script, then waits for [until].
    Future<void> tapSystem(
      String point, {
      String? shotBefore,
      bool Function()? until,
      int seconds = 6,
    }) async {
      debugPrint('TAP_AT:$point${shotBefore == null ? '' : ',$shotBefore'}');
      for (var i = 0; i < seconds * 4; i++) {
        await settle(4);
        if (i >= 12 && (until?.call() ?? false)) break;
      }
      await settle();
    }

    bool shown(String text) => find.text(text).evaluate().isNotEmpty;

    /// A wall-clock mark, to find the moment in the recording.
    void mark(String name) =>
        debugPrint('MARK:$name ${DateTime.now().millisecondsSinceEpoch}');
    Future<void> back() async {
      await tester.tap(find.byType(BackButton).last);
      await settle(12);
    }

    Future<void> closeSheet() async {
      Navigator.of(tester.element(find.byType(AppSheet).first)).pop();
      await settle(14);
    }

    Future<void> home() async {
      while (find.byType(AppSheet).evaluate().isNotEmpty) {
        await closeSheet();
      }
      GoRouter.of(
        tester.element(find.byType(Scaffold).first),
      ).go(AppRoutes.home);
      await settle(14);
    }

    Future<int> salesCount() async =>
        (await getIt<BookRepository>().loadBook()).sales.length;

    Future<void> openBackup({bool ru = false}) async {
      await tap(find.text(ru ? 'Ещё' : 'Boshqa'));
      await tap(
        find.widgetWithText(AppListRow, ru ? 'Настройки' : 'Sozlamalar'),
        frames: 14,
      );
      await tap(
        find.widgetWithText(
          AppListRow,
          ru ? 'Резервная копия' : 'Zaxira nusxa',
        ),
        frames: 14,
      );
    }

    await settle(30);

    // The nudge on Home in every look.
    await shot('01-home-nudge');
    for (final (name, look) in [
      (
        'uz-dark',
        const DevAppearance(themeMode: ThemeMode.dark, locale: Locale('uz')),
      ),
      (
        'ru-light-13',
        const DevAppearance(
          themeMode: ThemeMode.light,
          locale: Locale('ru'),
          textScale: 1.3,
        ),
      ),
      (
        'ru-dark-13',
        const DevAppearance(
          themeMode: ThemeMode.dark,
          locale: Locale('ru'),
          textScale: 1.3,
        ),
      ),
    ]) {
      devAppearance.value = look;
      await settle(14);
      await shot('$name-home-nudge');
    }
    devAppearance.value = const DevAppearance(locale: Locale('uz'));
    await settle(14);

    // The nudge's button opens the share sheet; dismissing it saves nothing.
    await tap(find.text('Zaxira nusxa olish'), frames: 20);
    await tapSystem(_outside, shotBefore: '02-share-sheet');
    await shot('03-share-dismissed');
    debugPrint(
      'AFTER_DISMISS lastBackupAt='
      '${(await getIt<SettingsRepository>().load()).lastBackupAt}',
    );

    // More → Settings → Backup.
    await tap(find.text('Boshqa'));
    await shot('04-more');
    await tap(find.widgetWithText(AppListRow, 'Sozlamalar'), frames: 14);
    await shot('05-settings');
    await tap(find.widgetWithText(AppListRow, 'Zaxira nusxa'), frames: 14);
    await shot('06-backup');

    // Save → Save to Files → Save: a real file on the phone.
    await tap(find.widgetWithText(AppButton, 'Zaxira nusxa olish'), frames: 20);
    await tapSystem(_saveToFiles, shotBefore: '07-share-sheet');
    await tapSystem(
      _filesSave,
      shotBefore: '08-files-save',
      until: () => shown('Zaxira nusxa saqlandi'),
      seconds: 15,
    );
    await shot('09-backup-saved');
    final share = Directory(
      p.join((await getTemporaryDirectory()).path, 'share'),
    );
    for (final file in share.listSync().whereType<File>()) {
      debugPrint('SHARED_FILE:${p.basename(file.path)} ${file.lengthSync()} B');
    }

    // A sale after the backup: the restore takes it away, Undo brings it
    // back.
    await getIt<SaleRepository>().add(
      SaleDraft(
        productId: ruchka,
        quantity: 2,
        unitPrice: const Money.major(3500),
        date: CalendarDate.fromDateTime(DateTime.now()),
      ),
    );
    await settle(10);
    final withExtra = await salesCount();

    await tap(find.widgetWithText(AppButton, 'Fayldan tiklash'), frames: 20);
    await tapSystem(
      _firstFile,
      shotBefore: '10-picker',
      until: () => find.byType(RestorePreviewSheet).evaluate().isNotEmpty,
      seconds: 15,
    );
    await shot('11-preview');
    mark('restore');
    await tap(
      find.descendant(
        of: find.byType(RestorePreviewSheet),
        matching: find.widgetWithText(AppButton, 'Tiklash'),
      ),
      frames: 6,
    );
    for (var i = 0; i < 40 && !shown('Zaxira nusxa tiklandi'); i++) {
      await settle(3);
    }
    await shot('12-restored');
    final restored = await salesCount();
    mark('undo');
    await tap(find.text('Bekor qilish'), frames: 6);
    for (var i = 0; i < 40 && !shown('Oldingi maʼlumotlar qaytarildi'); i++) {
      await settle(3);
    }
    await shot('13-undone');
    debugPrint('UNDO_OFFERED_AGAIN:${shown('Bekor qilish')}');
    debugPrint(
      'SALES with extra=$withExtra restored=$restored '
      'undone=${await salesCount()}',
    );

    // The copy from before the restore, and the picker's ✕.
    await openBackup();
    await shot('14-backup-with-copy');
    await tap(
      find.widgetWithText(AppListRow, 'Oxirgi tiklashdan oldingi maʼlumotlar'),
      frames: 16,
    );
    await shot('15-put-back-preview');
    await tap(find.widgetWithText(AppButton, 'Bekor qilish'), frames: 14);
    await tap(find.widgetWithText(AppButton, 'Fayldan tiklash'), frames: 20);
    await tapSystem(_pickerClose, shotBefore: '16-picker-again');
    await shot('17-picker-closed');
    await back();
    await back();

    // Export: this month as a CSV through the share sheet.
    await tap(find.widgetWithText(AppListRow, 'Excelga eksport'), frames: 14);
    await shot('18-export');
    await tap(find.byType(AppListRow).first, frames: 20);
    await tapSystem(_copy, shotBefore: '19-csv-share');
    await shot('20-csv-shared');
    for (final file in share.listSync().whereType<File>()) {
      if (!file.path.endsWith('.csv')) continue;
      final lines = file.readAsLinesSync();
      debugPrint('CSV:${p.basename(file.path)} ${lines.length} lines');
      for (final line in lines) {
        debugPrint('CSV| $line');
      }
    }
    await back(); // the More tab keeps its stack: leave it at its list

    // Backup, preview and export in the other looks.
    Future<void> variant(String prefix, DevAppearance look) async {
      await home();
      devAppearance.value = look;
      await settle(14);
      final ru = look.locale?.languageCode == 'ru';
      await openBackup(ru: ru);
      await shot('$prefix-backup');
      await tap(
        find.widgetWithText(
          AppListRow,
          ru
              ? 'Данные до последнего восстановления'
              : 'Oxirgi tiklashdan oldingi maʼlumotlar',
        ),
        frames: 16,
      );
      await shot('$prefix-preview');
      await closeSheet();
      await back();
      await back();
      await tap(
        find.widgetWithText(
          AppListRow,
          ru ? 'Экспорт в Excel' : 'Excelga eksport',
        ),
        frames: 14,
      );
      await shot('$prefix-export');
      await back();
    }

    await variant(
      'uz-dark',
      const DevAppearance(themeMode: ThemeMode.dark, locale: Locale('uz')),
    );
    await variant(
      'ru-light-13',
      const DevAppearance(
        themeMode: ThemeMode.light,
        locale: Locale('ru'),
        textScale: 1.3,
      ),
    );
    await variant(
      'ru-dark-13',
      const DevAppearance(
        themeMode: ThemeMode.dark,
        locale: Locale('ru'),
        textScale: 1.3,
      ),
    );
    await home();
    devAppearance.value = const DevAppearance();
    await settle(14);
    expect(tester.takeException(), isNull);
  });
}
