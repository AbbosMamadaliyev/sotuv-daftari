import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/app/di.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/book.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';
import 'package:sotuv_daftari/domain/repositories/book_repository.dart';
import 'package:sotuv_daftari/domain/repositories/expense_repository.dart';
import 'package:sotuv_daftari/domain/repositories/product_repository.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';

import '../app/app_test_utils.dart';
import '../data/db_test_utils.dart' show TestClock;

/// A month of records and the finders the Home and History flows share.
const String nb = ' ';
CalendarDate d(int y, int m, int day) => CalendarDate(y, m, day);
Money m(int major) => Money.major(major);

Future<Book> loadBook(WidgetTester tester) =>
    drive(tester, () => getIt<BookRepository>().loadBook());

/// Brings [finder] on screen; below the fold of a lazy list it isn't built
/// yet, so the page scrolls down until it is.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await reveal(tester, finder);
  await tester.tap(finder);
  await settleApp(tester);
}

/// Swipes a record row left (delete).
Future<void> swipeLeft(WidgetTester tester, Finder row) async {
  await reveal(tester, row);
  await tester.drag(row, const Offset(-600, 0));
  await settleApp(tester);
}

/// November (closed by 7 December): opening stock of "Daftar" and one sale.
/// December: a purchase, an owed sale with a payment and a return, a
/// damaged piece, an expense, and today a "Ruchka" sale that was never
/// bought (needs checking) and a "Daftar" sale.
Future<void> seedMonth() async {
  final clock = getIt<Clock>() as TestClock;
  final products = getIt<ProductRepository>();
  final purchases = getIt<PurchaseRepository>();
  final sales = getIt<SaleRepository>();

  clock.time = DateTime(2026, 11, 20, 9);
  final daftar = await products.create(const ProductDraft(name: 'Daftar'));
  final ruchka = await products.create(const ProductDraft(name: 'Ruchka'));
  await purchases.add(
    PurchaseDraft(
      productId: daftar.id,
      quantity: 10,
      unitPrice: m(10000),
      date: d(2026, 11, 20),
      isOpeningStock: true,
    ),
  );
  clock.time = DateTime(2026, 11, 25, 9);
  await sales.add(
    SaleDraft(
      productId: daftar.id,
      quantity: 2,
      unitPrice: m(15000),
      date: d(2026, 11, 25),
    ),
  );

  clock.time = DateTime(2026, 12, 7, 9);
  await purchases.add(
    PurchaseDraft(
      productId: daftar.id,
      quantity: 5,
      unitPrice: m(13000),
      date: d(2026, 12, 1),
    ),
  );
  final owed = await sales.add(
    SaleDraft(
      productId: daftar.id,
      quantity: 3,
      unitPrice: m(16000),
      date: d(2026, 12, 2),
      paymentStatus: PaymentStatus.owed,
      customerName: 'Ali',
    ),
    paidNow: m(20000),
  );
  final categories =
      (await getIt<BookRepository>().loadBook()).expenseCategories;
  await getIt<ExpenseRepository>().add(
    ExpenseDraft(
      amount: m(7000),
      categoryId: categories.first.id,
      date: d(2026, 12, 3),
    ),
  );
  await getIt<StockAdjustmentRepository>().add(
    StockAdjustmentDraft(
      productId: daftar.id,
      quantityDelta: -1,
      reason: AdjustmentReason.damaged,
      date: d(2026, 12, 4),
    ),
  );
  await getIt<SaleReturnRepository>().add(
    SaleReturnDraft(saleId: owed.id, quantity: 1, date: d(2026, 12, 5)),
  );
  await sales.add(
    SaleDraft(
      productId: ruchka.id,
      quantity: 1,
      unitPrice: m(5000),
      date: d(2026, 12, 7),
    ),
  );
  await sales.add(
    SaleDraft(
      productId: daftar.id,
      quantity: 1,
      unitPrice: m(15000),
      date: d(2026, 12, 7),
    ),
  );
}

/// An iPhone Pro Max–sized window, so the records are built.
void usePhone(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1290, 2796)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// Label → value of every stat tile on screen.
Map<String, String> statTiles(WidgetTester tester) => {
  for (final tile in tester.widgetList<StatTile>(find.byType(StatTile)))
    tile.label: tile.value,
};

/// The month arrow with this tooltip.
IconButton arrow(WidgetTester tester, String tooltip) => tester.widget(
  find.ancestor(of: find.byTooltip(tooltip), matching: find.byType(IconButton)),
);

List<String> recordTitles(WidgetTester tester) => [
  for (final row in tester.widgetList<RecordRow>(find.byType(RecordRow)))
    row.title,
];
