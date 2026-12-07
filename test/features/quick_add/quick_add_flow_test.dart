import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/app/di.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/book.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/repositories/book_repository.dart';
import 'package:sotuv_daftari/domain/repositories/product_repository.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';
import 'package:sotuv_daftari/features/quick_add/presentation/quick_add_sheet.dart';

import '../../app/app_test_utils.dart';

CalendarDate d(int y, int m, int day) => CalendarDate(y, m, day);
Money m(int major) => Money.major(major);

/// "Daftar": 10 bought at 10 000, one sold at 15 000.
Future<void> seedNotebook() async {
  final product = await getIt<ProductRepository>().create(
    const ProductDraft(name: 'Daftar'),
  );
  await getIt<PurchaseRepository>().add(
    PurchaseDraft(
      productId: product.id,
      quantity: 10,
      unitPrice: m(10000),
      date: d(2026, 12, 1),
    ),
  );
  await getIt<SaleRepository>().add(
    SaleDraft(
      productId: product.id,
      quantity: 1,
      unitPrice: m(15000),
      date: d(2026, 12, 2),
    ),
  );
}

Future<Book> loadBook(WidgetTester tester) =>
    drive(tester, () => getIt<BookRepository>().loadBook());

/// The centre "+" of the bottom bar (an empty Home has its own button).
Finder get addButton => find.descendant(
  of: find.byType(AppBottomBar),
  matching: find.bySemanticsLabel('Yozuv qoʻshish'),
);

Finder button(String label) => find.widgetWithText(AppButton, label);

/// [finder] inside the quick-add sheet (the bottom bar has a "More" tab).
Finder inSheet(Finder finder) =>
    find.descendant(of: find.byType(QuickAddSheet), matching: finder);

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await settleApp(tester);
}

void main() {
  testWidgets('a typical sale takes 3 taps on one screen', (tester) async {
    await pumpTestApp(tester, seed: seedNotebook);

    await tap(tester, addButton); // 1
    expect(find.byType(QuickAddSheet), findsOneWidget);
    // Sold is preselected; the recent product is a chip.
    await tap(tester, find.widgetWithText(AppChip, 'Daftar')); // 2
    // Price prefilled from the last sale; quantity 1.
    expect(find.widgetWithText(MoneyField, '15\u00A0000'), findsOneWidget);
    expect(
      inSheet(find.text('15\u00A0000\u00A0soʻm')),
      findsOneWidget,
    ); // total
    await tap(tester, button('Saqlash')); // 3

    expect(find.byType(QuickAddSheet), findsNothing);
    expect(find.text('Sotildi: Daftar × 1'), findsOneWidget);
    final book = await loadBook(tester);
    expect(book.sales, hasLength(2));
    final sale = book.sales.last;
    expect(sale.quantity, 1);
    expect(sale.unitPrice, m(15000));
    expect(sale.date, d(2026, 12, 7));
  });

  testWidgets('Undo on the snackbar removes the sale again', (tester) async {
    await pumpTestApp(tester, seed: seedNotebook);
    await tap(tester, addButton);
    await tap(tester, find.widgetWithText(AppChip, 'Daftar'));
    await tap(tester, button('Saqlash'));
    expect((await loadBook(tester)).sales, hasLength(2));

    await tap(tester, find.text('Bekor qilish'));
    expect((await loadBook(tester)).sales, hasLength(1));
  });

  testWidgets('a new product is added inline and the price gets the focus', (
    tester,
  ) async {
    await pumpTestApp(tester);
    await tap(tester, addButton);
    await tester.enterText(find.byType(AppSearchField), 'ruchka');
    await settleApp(tester);
    await tap(tester, find.text('«ruchka» — yangi mahsulot qoʻshish'));

    expect(find.byType(PickedProductField), findsOneWidget);
    final price = tester.widget<MoneyField>(find.byType(MoneyField));
    expect(price.focusNode!.hasFocus, isTrue);
    // Never bought: a warning, but Save still works.
    expect(find.textContaining('Omborda yoʻq'), findsOneWidget);

    await tester.enterText(find.byType(MoneyField), '2500');
    await settleApp(tester);
    expect(find.widgetWithText(MoneyField, '2\u00A0500'), findsOneWidget);
    await tap(tester, button('Saqlash'));

    final book = await loadBook(tester);
    expect(book.products.single.name, 'ruchka');
    expect(book.sales.single.unitPrice, m(2500));
  });

  testWidgets('selling more than the stock warns but never blocks', (
    tester,
  ) async {
    await pumpTestApp(tester, seed: seedNotebook);
    await tap(tester, addButton);
    await tap(tester, find.widgetWithText(AppChip, 'Daftar'));
    // 9 left; step to 10.
    final textField = find.descendant(
      of: find.byType(QuantityStepper),
      matching: find.byType(TextField),
    );
    await tester.enterText(textField, '10');
    await settleApp(tester);
    expect(find.textContaining('Omborda faqat 9 dona bor'), findsOneWidget);
    await tap(tester, button('Saqlash'));
    expect((await loadBook(tester)).sales.last.quantity, 10);
  });

  testWidgets('problems are explained inline; nothing is saved', (
    tester,
  ) async {
    await pumpTestApp(tester, seed: seedNotebook);
    await tap(tester, addButton);
    await tap(tester, button('Saqlash'));
    expect(find.text('Mahsulotni tanlang'), findsOneWidget);
    expect(find.text('Narxni kiriting'), findsOneWidget);

    // Owed without a customer: "More" opens to show it.
    await tap(tester, find.widgetWithText(AppChip, 'Daftar'));
    await tap(tester, inSheet(find.text('Koʻproq')));
    await tap(tester, inSheet(find.text('Nasiya')));
    await tap(tester, inSheet(find.text('Koʻproq')));
    await tap(tester, button('Saqlash'));
    expect(find.text('Mijoz ismini kiriting'), findsOneWidget);
    expect((await loadBook(tester)).sales, hasLength(1));
  });

  testWidgets('"Add another" keeps the sheet open with the product cleared', (
    tester,
  ) async {
    await pumpTestApp(tester, seed: seedNotebook);
    await tap(tester, addButton);
    await tap(tester, find.widgetWithText(AppChip, 'Daftar'));
    await tap(tester, button('Yana qoʻshish'));

    expect(find.byType(QuickAddSheet), findsOneWidget);
    expect(find.byType(PickedProductField), findsNothing);
    expect(find.text('Sotildi: Daftar × 1'), findsOneWidget); // inline
    expect((await loadBook(tester)).sales, hasLength(2));

    // The inline Undo works too.
    await tap(tester, find.text('Bekor qilish'));
    expect((await loadBook(tester)).sales, hasLength(1));
    expect(find.text('Sotildi: Daftar × 1'), findsNothing);
  });

  testWidgets('Bought prefills the last purchase price; draft survives a '
      'dismiss', (tester) async {
    await pumpTestApp(tester, seed: seedNotebook);
    await tap(tester, addButton);
    await tap(tester, inSheet(find.text('Olindi')));
    await tap(tester, find.widgetWithText(AppChip, 'Daftar'));
    expect(find.widgetWithText(MoneyField, '10\u00A0000'), findsOneWidget);

    // Dismiss by tapping outside, then reopen: the draft is still there.
    await tester.tapAt(const Offset(20, 20));
    await settleApp(tester);
    expect(find.byType(QuickAddSheet), findsNothing);
    await tap(tester, addButton);
    expect(find.widgetWithText(PickedProductField, 'Daftar'), findsOneWidget);
    expect(find.widgetWithText(MoneyField, '10\u00A0000'), findsOneWidget);
  });

  testWidgets('an archived product is restored from the picker', (
    tester,
  ) async {
    await pumpTestApp(
      tester,
      seed: () async {
        await seedNotebook();
        await getIt<ProductRepository>().setArchived(1, archived: true);
      },
    );
    await tap(tester, addButton);
    expect(find.widgetWithText(AppChip, 'Daftar'), findsNothing);
    await tester.enterText(find.byType(AppSearchField), 'daftar');
    await settleApp(tester);
    await tap(tester, find.text('«Daftar»ni arxivdan tiklash'));
    expect(find.widgetWithText(PickedProductField, 'Daftar'), findsOneWidget);
    expect((await loadBook(tester)).products.single.isArchived, isFalse);
  });

  testWidgets('the sheet fits a Russian 1.3× layout in dark mode', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher
      ..textScaleFactorTestValue = 1.3
      ..platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await pumpTestApp(
      tester,
      deviceLocales: const [Locale('ru')],
      seed: seedNotebook,
    );
    await tap(tester, find.bySemanticsLabel('Добавить запись'));
    await tap(tester, find.widgetWithText(AppChip, 'Daftar'));
    await tap(tester, inSheet(find.text('Ещё')));
    await tap(tester, find.text('В долг'));
    expect(tester.takeException(), isNull);
    // Save stays reachable.
    expect(button('Сохранить').hitTestable(), findsOneWidget);
  });
}
