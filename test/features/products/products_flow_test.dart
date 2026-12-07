import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/app/di.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/book.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';
import 'package:sotuv_daftari/domain/repositories/book_repository.dart';
import 'package:sotuv_daftari/domain/repositories/product_repository.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';
import 'package:sotuv_daftari/features/products/presentation/product_detail_screen.dart';
import 'package:sotuv_daftari/features/products/presentation/product_form_sheet.dart';

import '../../app/app_test_utils.dart';

const String nb = ' ';
CalendarDate d(int y, int m, int day) => CalendarDate(y, m, day);
Money m(int major) => Money.major(major);

Future<Book> loadBook(WidgetTester tester) =>
    drive(tester, () => getIt<BookRepository>().loadBook());

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await settleApp(tester);
}

Future<void> openProducts(WidgetTester tester) =>
    tap(tester, find.text('Mahsulotlar'));

/// "Daftar": 10 bought at 10 000, 1 sold at 15 000, alert at 9; "Ruchka"
/// never used; "Eski" archived with a purchase.
Future<void> seedShop() async {
  final products = getIt<ProductRepository>();
  final purchases = getIt<PurchaseRepository>();
  final daftar = await products.create(
    const ProductDraft(name: 'Daftar', sku: 'D-1', minStock: 9),
  );
  await products.create(const ProductDraft(name: 'Ruchka'));
  final old = await products.create(const ProductDraft(name: 'Eski'));
  await purchases.add(
    PurchaseDraft(
      productId: daftar.id,
      quantity: 10,
      unitPrice: m(10000),
      date: d(2026, 12, 1),
      isOpeningStock: true,
    ),
  );
  await getIt<SaleRepository>().add(
    SaleDraft(
      productId: daftar.id,
      quantity: 1,
      unitPrice: m(15000),
      date: d(2026, 12, 2),
    ),
  );
  await getIt<StockAdjustmentRepository>().add(
    StockAdjustmentDraft(
      productId: daftar.id,
      quantityDelta: -1,
      reason: AdjustmentReason.damaged,
      date: d(2026, 12, 3),
    ),
  );
  await purchases.add(
    PurchaseDraft(
      productId: old.id,
      quantity: 1,
      unitPrice: m(1),
      date: d(2026, 12, 1),
    ),
  );
  await products.setArchived(old.id, archived: true);
}

void main() {
  testWidgets('empty state offers to add the first product', (tester) async {
    await pumpTestApp(tester);
    await openProducts(tester);
    expect(find.text('Hali mahsulot yoʻq'), findsOneWidget);

    await tap(tester, find.widgetWithText(AppButton, 'Mahsulot qoʻshish'));
    expect(find.byType(ProductFormSheet), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(AppTextField, 'Nomi'),
      ' Sumka  charm ',
    );
    await tester.enterText(
      find.widgetWithText(AppTextField, 'Kod (ixtiyoriy)'),
      's-1',
    );
    await tester.enterText(
      find.widgetWithText(AppTextField, 'Shuncha qolganda ogohlantirish'),
      '3',
    );
    await tap(tester, find.widgetWithText(AppButton, 'Saqlash'));

    expect(find.byType(ProductFormSheet), findsNothing);
    final product = (await loadBook(tester)).products.single;
    expect(product.name, 'Sumka charm');
    expect(product.sku, 's-1');
    expect(product.minStock, 3);
    expect(find.widgetWithText(ProductRow, 'Sumka charm'), findsOneWidget);
  });

  testWidgets('list: stock, cost, price, profit share, low stock, search', (
    tester,
  ) async {
    await pumpTestApp(tester, seed: seedShop);
    await openProducts(tester);

    final daftar = find.widgetWithText(ProductRow, 'Daftar');
    expect(daftar, findsOneWidget);
    expect(
      find.descendant(of: daftar, matching: find.text('8 dona')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: daftar,
        matching: find.text(
          'tannarx 10${nb}000 · sotuv 15${nb}000 · foyda 33%',
        ),
      ),
      findsOneWidget,
    );
    // 8 ≤ 9: running low.
    expect(
      find.descendant(of: daftar, matching: find.byType(LowStockMark)),
      findsOneWidget,
    );
    // Archived products are behind the filter.
    expect(find.widgetWithText(ProductRow, 'Eski'), findsNothing);
    await tap(tester, find.widgetWithText(AppChip, 'Arxivdagilar'));
    expect(find.widgetWithText(ProductRow, 'Eski'), findsOneWidget);
    expect(find.widgetWithText(ProductRow, 'Daftar'), findsNothing);
    await tap(tester, find.widgetWithText(AppChip, 'Faol'));

    await tester.enterText(find.byType(AppSearchField), 'RUCH');
    await settleApp(tester);
    expect(find.widgetWithText(ProductRow, 'Ruchka'), findsOneWidget);
    expect(find.widgetWithText(ProductRow, 'Daftar'), findsNothing);
    // SKU search.
    await tester.enterText(find.byType(AppSearchField), 'd-1');
    await settleApp(tester);
    expect(find.widgetWithText(ProductRow, 'Daftar'), findsOneWidget);
  });

  testWidgets('detail: numbers, history newest first, archive with Undo', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1290, 2796)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pumpTestApp(tester, seed: seedShop);
    await openProducts(tester);
    await tap(tester, find.widgetWithText(ProductRow, 'Daftar'));
    expect(find.byType(ProductDetailScreen), findsOneWidget);

    expect(find.widgetWithText(StatTile, '8 dona'), findsOneWidget);
    expect(
      find.widgetWithText(StatTile, '80${nb}000${nb}soʻm'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(StatTile, '10${nb}000${nb}soʻm'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(StatTile, '15${nb}000${nb}soʻm'),
      findsOneWidget,
    );
    expect(find.widgetWithText(StatTile, '5${nb}000${nb}soʻm'), findsOneWidget);
    expect(
      find.widgetWithText(StatTile, 'Ogohlantirish: 9 dona'),
      findsOneWidget,
    );

    final rows = tester
        .widgetList<RecordRow>(find.byType(RecordRow))
        .map((r) => r.title)
        .toList();
    expect(rows, [
      'Qoldiqni tuzatish: shikastlangan',
      'Sotildi',
      'Boshlangʻich qoldiq',
    ]);
    expect(
      find.widgetWithText(RecordRow, '−10${nb}000${nb}soʻm'),
      findsOneWidget,
    );

    // Has history: archive (not delete), with Undo.
    expect(
      find.widgetWithText(AppButton, 'Mahsulotni oʻchirish'),
      findsNothing,
    );
    final archive = find.widgetWithText(AppButton, 'Arxivga oʻtkazish');
    // The page is a lazy list: scroll the button into being first.
    await tester.scrollUntilVisible(
      archive,
      200,
      scrollable: find
          .descendant(
            of: find.byType(ProductDetailScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tap(tester, archive);
    expect((await loadBook(tester)).products.first.isArchived, isTrue);
    expect(find.widgetWithText(AppBanner, 'Tiklash'), findsOneWidget);
    await tap(tester, find.text('Bekor qilish'));
    expect((await loadBook(tester)).products.first.isArchived, isFalse);
  });

  testWidgets('a product without history is deleted, and Undo brings it back', (
    tester,
  ) async {
    await pumpTestApp(tester, seed: seedShop);
    await openProducts(tester);
    await tap(tester, find.widgetWithText(ProductRow, 'Ruchka'));
    expect(find.text('Hali yozuv yoʻq'), findsOneWidget);
    await tap(tester, find.widgetWithText(AppButton, 'Mahsulotni oʻchirish'));

    expect(find.byType(ProductDetailScreen), findsNothing);
    expect(find.widgetWithText(ProductRow, 'Ruchka'), findsNothing);
    expect(find.text('Oʻchirildi: Ruchka'), findsOneWidget);
    await tap(tester, find.text('Bekor qilish'));
    expect(find.widgetWithText(ProductRow, 'Ruchka'), findsOneWidget);
  });

  testWidgets('edit: a duplicate name is explained; an archived one offers '
      'Restore', (tester) async {
    await pumpTestApp(tester, seed: seedShop);
    await openProducts(tester);
    await tap(tester, find.widgetWithText(ProductRow, 'Ruchka'));
    await tap(tester, find.byTooltip('Tahrirlash'));

    final name = find.widgetWithText(AppTextField, 'Nomi');
    await tester.enterText(name, 'daftar');
    await settleApp(tester);
    expect(find.text('Bu nomli mahsulot allaqachon bor.'), findsOneWidget);
    await tap(tester, find.widgetWithText(AppButton, 'Saqlash'));
    expect(find.byType(ProductFormSheet), findsOneWidget);

    await tester.enterText(name, 'ESKI');
    await settleApp(tester);
    expect(find.text('Bu nom arxivdagi mahsulotniki.'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Tiklash'), findsOneWidget);

    await tester.enterText(name, 'Ruchka koʻk');
    await settleApp(tester);
    await tap(tester, find.widgetWithText(AppButton, 'Saqlash'));
    expect(find.byType(ProductFormSheet), findsNothing);
    expect(find.text('Ruchka koʻk'), findsOneWidget);
  });
}
