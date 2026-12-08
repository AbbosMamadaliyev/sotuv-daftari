// Phase 10.3: every screen, empty and full of long text, in both languages,
// on small phones with large text. A layout that overflows fails the test
// (Flutter reports it as an error); empty screens must explain themselves.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sotuv_daftari/app/di.dart';
import 'package:sotuv_daftari/app/routes.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/text/name_key.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';
import 'package:sotuv_daftari/domain/repositories/expense_repository.dart';
import 'package:sotuv_daftari/domain/repositories/product_repository.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';

import '../../app/app_test_utils.dart';
import '../../data/db_test_utils.dart' show TestClock;
import '../record_flow_utils.dart';

/// A small phone and the text size the app must hold (spec §6.3).
typedef Screen = ({Size size, double textScale});

const List<Screen> screens = [
  (size: Size(360, 640), textScale: 1.3),
  (size: Size(320, 568), textScale: 1.3),
];

const String longProduct =
    'Футболка хлопковая оверсайз с длинным рукавом, размер XXL, тёмно-синяя';
const String longWordProduct =
    'Суперводонепроницаемыйпереносныйконтейнердляхранения 120 л';
const String longCustomer =
    'Abdurahmonov Abdulaziz Abdurashidovich (Chilonzor bozori, 12-qator)';
const String longNote =
    'Mijoz ertaga ertalab soat oʻnda keladi, qolgan pulni naqd beradi; '
    'agar kelmasa, telefon qilish kerak. Chegirma berilmagan.';

void useScreen(WidgetTester tester, Screen screen) {
  tester.view
    ..physicalSize = screen.size * 3
    ..devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = screen.textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// November: long names, big numbers, a debt; December: more of each.
Future<void> seedLong() async {
  final clock = getIt<Clock>() as TestClock;
  final products = getIt<ProductRepository>();
  final purchases = getIt<PurchaseRepository>();
  final sales = getIt<SaleRepository>();
  clock.time = DateTime(2026, 11, 20, 9);
  final a = await products.create(
    const ProductDraft(
      name: longProduct,
      sku: 'ART-000123456789-XXL-NAVY-2026',
      minStock: 999999,
    ),
  );
  final b = await products.create(const ProductDraft(name: longWordProduct));
  await purchases.add(
    PurchaseDraft(
      productId: a.id,
      quantity: 9000,
      unitPrice: m(999999),
      date: d(2026, 11, 20),
      isOpeningStock: true,
      supplier: longCustomer,
      note: longNote,
    ),
  );
  clock.time = DateTime(2026, 11, 25, 9);
  final owed = await sales.add(
    SaleDraft(
      productId: a.id,
      quantity: 8000,
      unitPrice: m(1249999),
      date: d(2026, 11, 25),
      paymentStatus: PaymentStatus.owed,
      customerName: longCustomer,
      dueDate: d(2026, 12, 1),
      channel: 'Instagram, Telegram va doʻkon (ulgurji)',
      note: longNote,
    ),
  );
  clock.time = DateTime(2026, 12, 7, 9);
  await sales.add(
    SaleDraft(
      productId: b.id,
      quantity: 999,
      unitPrice: m(9999999),
      date: d(2026, 12, 7),
      paymentStatus: PaymentStatus.owed,
      customerName: longCustomer,
      dueDate: d(2027, 1, 15),
    ),
  );
  await getIt<DebtPaymentRepository>().add(
    saleId: owed.id,
    amount: m(1234567),
    date: d(2026, 12, 3),
  );
  await getIt<SaleReturnRepository>().add(
    SaleReturnDraft(saleId: owed.id, quantity: 3, date: d(2026, 12, 4)),
  );
  await getIt<StockAdjustmentRepository>().add(
    StockAdjustmentDraft(
      productId: a.id,
      quantityDelta: -120,
      reason: AdjustmentReason.damaged,
      date: d(2026, 12, 5),
      note: longNote,
    ),
  );
  final expenses = getIt<ExpenseRepository>();
  final category = await expenses.addCategory(
    'Yetkazib berish va qadoqlash xizmatlari (viloyatlararo pochta)',
  );
  await expenses.add(
    ExpenseDraft(
      amount: m(99999999),
      categoryId: category.id,
      date: d(2026, 12, 6),
      note: longNote,
    ),
  );
}

GoRouter routerOf(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Scaffold).first));

/// Opens [location] and scrolls its page to the end, so every part of it is
/// laid out.
Future<void> visit(
  WidgetTester tester,
  String location, {
  bool scroll = true,
}) async {
  routerOf(tester).go(location);
  await settleApp(tester);
  if (!scroll) return;
  final scrollables = find.byWidgetPredicate(
    (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
  );
  if (scrollables.evaluate().isEmpty) return;
  for (var i = 0; i < 6; i++) {
    await tester.drag(scrollables.first, const Offset(0, -500));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await settleApp(tester);
}

Future<void> closeSheet(WidgetTester tester) async {
  Navigator.of(tester.element(find.byType(AppSheet).first)).pop();
  await settleApp(tester);
}

const List<String> tabRoutes = [
  AppRoutes.home,
  AppRoutes.products,
  AppRoutes.archive,
  AppRoutes.more,
  AppRoutes.moreHistory,
  AppRoutes.moreExpenses,
  AppRoutes.moreExpenseCategories,
  AppRoutes.moreOwed,
  AppRoutes.moreExport,
  AppRoutes.moreSettings,
  AppRoutes.moreBackup,
  AppRoutes.moreAbout,
  AppRoutes.morePrivacy,
];

void main() {
  for (final language in ['uz', 'ru']) {
    for (final screen in screens) {
      final name =
          '$language ${screen.size.width.toInt()}×'
          '${screen.size.height.toInt()} ${screen.textScale}×';

      testWidgets('$name: first launch fits', (tester) async {
        useScreen(tester, screen);
        await pumpTestApp(tester, setUp: false, language: language);
        for (final location in [
          AppRoutes.welcome,
          AppRoutes.welcomeCurrency,
          AppRoutes.welcomeProduct,
        ]) {
          await visit(tester, location);
        }
      });

      testWidgets('$name: an empty book — every screen fits and says what '
          'to do', (tester) async {
        useScreen(tester, screen);
        await pumpTestApp(tester, language: language);
        for (final location in tabRoutes) {
          await visit(tester, location);
        }
        // The empty lists each have their own empty state.
        for (final location in [
          AppRoutes.home,
          AppRoutes.products,
          AppRoutes.archive,
          AppRoutes.moreHistory,
          AppRoutes.moreExpenses,
          AppRoutes.moreOwed,
          AppRoutes.moreExport,
        ]) {
          await visit(tester, location);
          expect(
            find.byType(EmptyState),
            findsOneWidget,
            reason: '$location has no empty state',
          );
        }
      });

      testWidgets('$name: long names and big numbers fit everywhere', (
        tester,
      ) async {
        useScreen(tester, screen);
        await pumpTestApp(tester, language: language, seed: seedLong);
        final book = await loadBook(tester);
        final product = book.products.first;
        // The pages are really laid out with the long texts.
        await visit(tester, AppRoutes.product(product.id), scroll: false);
        expect(find.textContaining('Футболка хлопковая'), findsWidgets);
        await visit(
          tester,
          AppRoutes.owedCustomer(nameKey(longCustomer)),
          scroll: false,
        );
        expect(find.textContaining('Abdurahmonov Abdulaziz'), findsWidgets);

        for (final location in [
          ...tabRoutes,
          AppRoutes.product(product.id),
          AppRoutes.product(book.products.last.id),
          AppRoutes.archiveMonth(YearMonth(2026, 11)),
          AppRoutes.owedCustomer(nameKey(longCustomer)),
          AppRoutes.history(needsReview: true),
        ]) {
          await visit(tester, location);
        }
        // Sheets: quick add, a record opened for editing, the product form,
        // the language and currency choices.
        final ru = language == 'ru';
        await visit(tester, AppRoutes.home);
        await tester.tap(
          find.bySemanticsLabel(ru ? 'Добавить запись' : 'Yozuv qoʻshish'),
        );
        await settleApp(tester);
        expect(find.byType(AppSheet), findsOneWidget);
        await closeSheet(tester);

        // The newest record (December: open, so it opens for editing).
        await visit(tester, AppRoutes.moreHistory, scroll: false);
        await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
        await settleApp(tester);
        await tap(tester, find.byType(RecordRow).first);
        expect(find.byType(AppSheet), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(AppSheet),
            matching: find.textContaining('Суперводонепроницаемый'),
          ),
          findsWidgets,
        );
        await closeSheet(tester);

        await visit(tester, AppRoutes.product(product.id), scroll: false);
        await tester.tap(find.byTooltip(ru ? 'Изменить' : 'Tahrirlash'));
        await settleApp(tester);
        await closeSheet(tester);

        await visit(tester, AppRoutes.moreSettings, scroll: false);
        for (final row in ru ? ['Язык', 'Валюта'] : ['Til', 'Valyuta']) {
          await tap(tester, find.widgetWithText(AppListRow, row));
          expect(find.byType(AppSheet), findsOneWidget);
          await closeSheet(tester);
        }
      });
    }
  }
}
