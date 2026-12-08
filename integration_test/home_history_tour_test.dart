// Simulator tour of Home, History, edit and delete (PLAN.md Phase 6
// verification). Run with tool/sim_tour.sh on a fresh install, which takes a
// simulator screenshot at every `SHOT:` line and records the whole run.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sotuv_daftari/app/app.dart';
import 'package:sotuv_daftari/app/dev/dev_appearance.dart';
import 'package:sotuv_daftari/app/di.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/format/month_title.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/data/db/app_database.dart' show AppDatabase;
import 'package:sotuv_daftari/data/db/open_database.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';
import 'package:sotuv_daftari/domain/repositories/book_repository.dart';
import 'package:sotuv_daftari/domain/repositories/expense_repository.dart';
import 'package:sotuv_daftari/domain/repositories/product_repository.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';
import 'package:sotuv_daftari/features/quick_add/presentation/quick_add_sheet.dart';

/// The real time, or a moment in the past while last month is seeded (its
/// records could not be written once it closed).
final class _TourClock implements Clock {
  DateTime? fixed;

  @override
  DateTime now() => fixed ?? DateTime.now();
}

const longName = 'Daftar A5, 96 varaq, katak, qattiq muqovali';

/// Last month: opening stock and two sales. This month: a purchase, an owed
/// sale with a payment and a return, an expense, a damaged piece, and today
/// three sales — one of a product never bought (needs checking).
Future<void> _seed(_TourClock clock) async {
  final today = CalendarDate.fromDateTime(DateTime.now());
  final month = today.yearMonth;
  final last = month.previous;
  CalendarDate day(YearMonth m, int d) => CalendarDate(m.year, m.month, d);
  CalendarDate thisMonth(int d) => day(month, d < today.day ? d : today.day);
  Money som(int major) => Money.major(major);

  final products = getIt<ProductRepository>();
  final purchases = getIt<PurchaseRepository>();
  final sales = getIt<SaleRepository>();

  clock.fixed = DateTime(last.year, last.month, 25, 12);
  final daftar = await products.create(const ProductDraft(name: longName));
  final ruchka = await products.create(const ProductDraft(name: 'Ruchka koʻk'));
  final stiker = await products.create(
    const ProductDraft(name: 'Stiker toʻplami'),
  );
  await purchases.add(
    PurchaseDraft(
      productId: daftar.id,
      quantity: 20,
      unitPrice: som(12000),
      date: day(last, 10),
      isOpeningStock: true,
    ),
  );
  await purchases.add(
    PurchaseDraft(
      productId: ruchka.id,
      quantity: 50,
      unitPrice: som(2000),
      date: day(last, 12),
      supplier: 'Abu Saxiy',
    ),
  );
  await sales.add(
    SaleDraft(
      productId: daftar.id,
      quantity: 3,
      unitPrice: som(18000),
      date: day(last, 18),
    ),
  );
  await sales.add(
    SaleDraft(
      productId: ruchka.id,
      quantity: 10,
      unitPrice: som(3500),
      date: day(last, 25),
    ),
  );

  clock.fixed = null;
  await purchases.add(
    PurchaseDraft(
      productId: daftar.id,
      quantity: 10,
      unitPrice: som(12500),
      date: thisMonth(1),
    ),
  );
  final owed = await sales.add(
    SaleDraft(
      productId: daftar.id,
      quantity: 4,
      unitPrice: som(18000),
      date: thisMonth(2),
      paymentStatus: PaymentStatus.owed,
      customerName: 'Ali aka',
      dueDate: thisMonth(2).addDays(14),
    ),
    paidNow: som(30000),
  );
  final categories =
      (await getIt<BookRepository>().loadBook()).expenseCategories;
  await getIt<ExpenseRepository>().add(
    ExpenseDraft(
      amount: som(15000),
      categoryId: categories.first.id,
      date: thisMonth(3),
      note: 'Taksi, bozorga',
    ),
  );
  await getIt<StockAdjustmentRepository>().add(
    StockAdjustmentDraft(
      productId: daftar.id,
      quantityDelta: -1,
      reason: AdjustmentReason.damaged,
      date: thisMonth(4),
    ),
  );
  await getIt<SaleReturnRepository>().add(
    SaleReturnDraft(saleId: owed.id, quantity: 1, date: thisMonth(5)),
  );
  for (final (id, qty, price) in [
    (ruchka.id, 5, 3500),
    (stiker.id, 2, 10000),
    (daftar.id, 2, 18000),
  ]) {
    await sales.add(
      SaleDraft(
        productId: id,
        quantity: qty,
        unitPrice: som(price),
        date: today,
      ),
    );
  }
}

void main() {
  // Fully live: real frames, real keyboard, real animations in the recording.
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('home and history tour', (tester) async {
    final clock = _TourClock();
    configureDependencies(clock: clock);
    await getIt<AppDatabase>().ensureOpen();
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

    Finder page() => find
        .byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        )
        .last;
    Future<void> scroll(double dy) async {
      await tester.drag(page(), Offset(0, dy));
      await settle(10);
    }

    Finder inSheet(Finder f) =>
        find.descendant(of: find.byType(AppSheet), matching: f);
    Finder chip(String label) => find.widgetWithText(AppChip, label);
    Finder row(String title) => find.widgetWithText(RecordRow, title);
    Future<void> back() async {
      await tester.tap(find.byType(BackButton).last);
      await settle(12);
    }

    final today = CalendarDate.fromDateTime(DateTime.now());

    // Empty notebook.
    await settle(30);
    // The app has loaded the date formats by now.
    final lastMonth = formatMonthTitle(today.yearMonth.previous, 'uz');
    await shot('01-home-empty');
    await tap(find.text('Boshqa'));
    await shot('02-more');
    await tap(find.widgetWithText(AppListRow, 'Tarix'));
    await shot('03-history-empty');
    await back();
    await tap(find.text('Asosiy'));

    await _seed(clock);
    await settle(20);
    await shot('04-home');
    await scroll(-600);
    await shot('05-home-today');

    // Half a swipe shows what it does; a full one deletes with Undo.
    final gesture = await tester.startGesture(
      tester.getCenter(row('Ruchka koʻk')),
    );
    for (var i = 0; i < 6; i++) {
      await gesture.moveBy(const Offset(-25, 0));
      await settle(1);
    }
    await shot('06-swipe-half');
    await gesture.up();
    await settle(14);
    await tester.drag(row('Ruchka koʻk'), const Offset(-500, 0));
    await settle(20);
    await shot('07-deleted-snackbar');
    await tap(find.text('Bekor qilish'), frames: 16);
    await shot('08-undone');

    // Tap → the quick-add sheet, prefilled, for this record.
    await tap(row(longName), frames: 16);
    FocusManager.instance.primaryFocus?.unfocus();
    await shot('09-edit-sheet');
    await tap(find.byTooltip('Koʻpaytirish'));
    await tap(
      find.descendant(
        of: find.byType(QuickAddSheet),
        matching: find.widgetWithText(AppButton, 'Saqlash'),
      ),
      frames: 16,
    );
    await shot('10-changes-saved');

    // Last month: closed, its records with dates; they explain why they
    // can't change.
    await scroll(1200);
    await tap(find.byTooltip('Oldingi oy'), frames: 14);
    await shot('11-last-month');
    await scroll(-600);
    await shot('12-last-month-records');
    await tap(find.byType(RecordRow).first, frames: 14);
    await shot('13-locked-snackbar');
    await scroll(1200);
    await tap(find.byTooltip('Keyingi oy'), frames: 14);

    // The banner → History filtered to the sales that need checking.
    await tap(find.textContaining('tekshirish kerak'), frames: 16);
    await shot('14-history-needs-review');
    await tap(chip('Tekshirish kerak'));
    await shot('15-history-all');
    await scroll(-900);
    await shot('16-history-all-bottom');
    await scroll(1800);
    await tap(find.byType(AppSearchField));
    await tester.enterText(find.byType(TextField).first, 'ali');
    await settle(10);
    await shot('17-history-search');
    await tester.enterText(find.byType(TextField).first, '');
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(10);
    await tap(chip('Barcha turlar'), frames: 14);
    await shot('18-type-sheet');
    await tap(inSheet(find.text('Olindi')), frames: 14);
    await shot('19-history-bought');
    await tap(chip('Tozalash'));
    await tap(chip('Barcha mahsulotlar'), frames: 14);
    await shot('20-product-sheet');
    await tap(inSheet(find.text('Ruchka koʻk')), frames: 14);
    await tap(chip('Butun davr'), frames: 14);
    await shot('21-month-sheet');
    await tap(inSheet(find.text(lastMonth)), frames: 14);
    await shot('22-history-filtered');
    await tap(chip('Tozalash'));
    await back();

    // Product detail reuses the same list.
    await tap(find.text('Mahsulotlar'));
    await tap(find.widgetWithText(ProductRow, longName), frames: 14);
    await scroll(-500);
    await shot('23-product-history');
    await back();
    await tap(find.text('Asosiy'));

    Future<void> variant(String prefix, DevAppearance appearance) async {
      devAppearance.value = appearance;
      await settle(14);
      final ru = appearance.locale?.languageCode == 'ru';
      await scroll(1200);
      await shot('$prefix-home');
      await scroll(-700);
      await shot('$prefix-home-bottom');
      await tap(find.text(ru ? 'Все' : 'Hammasi'), frames: 16);
      await shot('$prefix-history');
      await tap(row(longName), frames: 16);
      FocusManager.instance.primaryFocus?.unfocus();
      await shot('$prefix-edit');
      Navigator.of(tester.element(find.byType(AppSheet).first)).pop();
      await settle(14);
      await back();
    }

    await variant(
      'uz-dark',
      const DevAppearance(themeMode: ThemeMode.dark, locale: Locale('uz')),
    );
    await variant(
      'ru-dark-13',
      const DevAppearance(
        themeMode: ThemeMode.dark,
        locale: Locale('ru'),
        textScale: 1.3,
      ),
    );
    await variant(
      'ru-light-13',
      const DevAppearance(
        themeMode: ThemeMode.light,
        locale: Locale('ru'),
        textScale: 1.3,
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
