// Store screenshots (PLAN.md Phase 11.4): a believable small shop — mixed
// goods, so no one trade is implied (spec §1) — over three months, then the
// screens the listings show. Run on a fresh install, once per language:
//
//   xcrun simctl uninstall $SIM com.altzet.sotuvdaftari
//   tool/sim_tour.sh integration_test/store_screenshots_test.dart OUT/uz
//   tool/sim_tour.sh integration_test/store_screenshots_test.dart OUT/ru \
//       --dart-define=SOTUV_SHOTS_LANG=ru
//   python3 tool/store/compose_screenshots.py OUT
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sotuv_daftari/app/app.dart';
import 'package:sotuv_daftari/app/dev/dev_appearance.dart';
import 'package:sotuv_daftari/app/di.dart';
import 'package:sotuv_daftari/app/routes.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/data/db/app_database.dart' show AppDatabase;
import 'package:sotuv_daftari/data/db/open_database.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/repositories/book_repository.dart';
import 'package:sotuv_daftari/domain/repositories/expense_repository.dart';
import 'package:sotuv_daftari/domain/repositories/product_repository.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';
import 'package:sotuv_daftari/features/quick_add/presentation/quick_add_sheet.dart';

const String language = String.fromEnvironment(
  'SOTUV_SHOTS_LANG',
  defaultValue: 'uz',
);
const bool ru = language == 'ru';

/// The real time, or a moment in a past month while it is seeded.
final class _ShotsClock implements Clock {
  DateTime? fixed;

  @override
  DateTime now() => fixed ?? DateTime.now();
}

/// Name, cost, selling price, minimum stock.
typedef _Item = ({String uz, String ru, int cost, int price, int? min});

const List<_Item> _items = [
  (
    uz: 'Futbolka oq, paxta',
    ru: 'Футболка белая, хлопок',
    cost: 45000,
    price: 79000,
    min: 5,
  ),
  (
    uz: 'Choy qora, 100 g',
    ru: 'Чай чёрный, 100 г',
    cost: 18000,
    price: 25000,
    min: null,
  ),
  (
    uz: 'Daftar A5, 48 varaq',
    ru: 'Тетрадь A5, 48 листов',
    cost: 6000,
    price: 10000,
    min: null,
  ),
  (
    uz: 'Telefon gʻilofi',
    ru: 'Чехол для телефона',
    cost: 25000,
    price: 55000,
    min: null,
  ),
  (
    uz: 'Shampun 400 ml',
    ru: 'Шампунь 400 мл',
    cost: 32000,
    price: 45000,
    min: 10,
  ),
  (
    uz: 'Sumka, qora',
    ru: 'Сумка чёрная',
    cost: 120000,
    price: 210000,
    min: null,
  ),
];

String _name(_Item item) => ru ? item.ru : item.uz;

Future<void> _seed(_ShotsClock clock) async {
  final today = CalendarDate.fromDateTime(DateTime.now());
  final month = today.yearMonth;
  final last = month.previous;
  final first = last.previous;
  CalendarDate day(YearMonth m, int d) => CalendarDate(m.year, m.month, d);
  CalendarDate now(int d) => day(month, d < today.day ? d : today.day);
  Money som(int major) => Money.major(major);
  void at(YearMonth m, int d) => clock.fixed = DateTime(m.year, m.month, d, 12);

  final products = getIt<ProductRepository>();
  final purchases = getIt<PurchaseRepository>();
  final sales = getIt<SaleRepository>();
  final expenses = getIt<ExpenseRepository>();

  at(first, 1);
  final ids = <int>[
    for (final item in _items)
      (await products.create(
        ProductDraft(name: _name(item), minStock: item.min),
      )).id,
  ];
  final categories =
      (await getIt<BookRepository>().loadBook()).expenseCategories;
  int category(ExpenseCategoryKey key) =>
      categories.firstWhere((c) => c.systemKey == key).id;

  Future<void> buy(int i, int qty, CalendarDate date, {int? cost}) =>
      purchases.add(
        PurchaseDraft(
          productId: ids[i],
          quantity: qty,
          unitPrice: som(cost ?? _items[i].cost),
          date: date,
          isOpeningStock: date.day == 1 && date.yearMonth == first,
        ),
      );
  Future<Sale> sell(
    int i,
    int qty,
    CalendarDate date, {
    String? owedBy,
    CalendarDate? due,
    int? paidNow,
  }) => sales.add(
    SaleDraft(
      productId: ids[i],
      quantity: qty,
      unitPrice: som(_items[i].price),
      date: date,
      paymentStatus: owedBy == null ? PaymentStatus.paid : PaymentStatus.owed,
      customerName: owedBy,
      dueDate: due,
    ),
    paidNow: paidNow == null ? null : som(paidNow),
  );
  Future<void> spend(ExpenseCategoryKey key, int amount, CalendarDate date) =>
      expenses.add(
        ExpenseDraft(
          amount: som(amount),
          categoryId: category(key),
          date: date,
        ),
      );

  // Two months ago: opening stock, a month of sales, rent.
  for (final (i, qty) in [
    (0, 40),
    (1, 60),
    (2, 200),
    (3, 50),
    (4, 30),
    (5, 10),
  ]) {
    await buy(i, qty, day(first, 1));
  }
  for (final (i, qty, d) in [
    (0, 12, 6),
    (1, 25, 9),
    (2, 80, 12),
    (3, 18, 16),
    (4, 12, 20),
    (5, 3, 24),
  ]) {
    at(first, d);
    await sell(i, qty, day(first, d));
  }
  at(first, 2);
  await spend(ExpenseCategoryKey.rent, 600000, day(first, 2));

  // Last month: restocking, more sales, a customer who still owes.
  at(last, 3);
  await buy(0, 30, day(last, 3), cost: 46000);
  await buy(2, 100, day(last, 3));
  await buy(4, 20, day(last, 3), cost: 31000);
  await spend(ExpenseCategoryKey.rent, 600000, day(last, 2));
  await spend(ExpenseCategoryKey.delivery, 180000, day(last, 3));
  for (final (i, qty, d) in [
    (0, 25, 8),
    (1, 20, 11),
    (2, 90, 14),
    (3, 15, 18),
    (4, 18, 21),
    (5, 2, 25),
  ]) {
    at(last, d);
    await sell(i, qty, day(last, d));
  }
  at(last, 27);
  await sell(
    5,
    2,
    day(last, 27),
    owedBy: ru ? 'Наталья' : 'Malika opa',
    due: now(20),
    paidNow: 150000,
  );

  // This month.
  clock.fixed = null;
  await spend(ExpenseCategoryKey.rent, 600000, now(1));
  await buy(1, 40, now(2), cost: 18500);
  await buy(3, 30, now(3), cost: 24000);
  await spend(ExpenseCategoryKey.delivery, 40000, now(3));
  for (final (i, qty, d) in [
    (2, 10, 1),
    (1, 5, 1),
    (0, 4, 2),
    (4, 3, 2),
    (3, 4, 3),
    (2, 8, 3),
    (1, 6, 4),
    (5, 1, 4),
    (4, 4, 5),
    (2, 9, 6),
    (1, 5, 7),
    (0, 2, 7),
  ]) {
    await sell(i, qty, now(d));
  }
  await sell(
    0,
    3,
    now(5),
    owedBy: ru ? 'Дмитрий' : 'Dilshod aka',
    due: now(5).addDays(10),
    paidNow: 100000,
  );
  await sell(
    3,
    2,
    now(6),
    owedBy: ru ? 'Рустам' : 'Sardor',
    due: now(6).addDays(6),
  );
  // Today.
  for (final (i, qty) in [(0, 1), (1, 6), (2, 8), (4, 5), (3, 5)]) {
    await sell(i, qty, today);
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('store screenshots ($language)', (tester) async {
    final clock = _ShotsClock();
    configureDependencies(clock: clock);
    await getIt<AppDatabase>().ensureOpen();
    final settings = getIt<SettingsRepository>();
    await settings.setLanguage(language);
    await settings.completeOnboarding();
    await _seed(clock);
    // Backed up just now: no backup reminder on Home.
    await settings.markBackedUp(DateTime.now());
    runApp(App(clock: clock, setUp: true, languageCode: language));

    Future<void> settle([int frames = 8]) async {
      await Future<void>.delayed(Duration(milliseconds: 60 * frames));
      await tester.pump();
    }

    Future<void> shot(String name) async {
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(14);
      debugPrint('SHOT:$name');
      // The driver's log reaches tool/sim_tour.sh with a delay.
      await Future<void>.delayed(const Duration(milliseconds: 3000));
    }

    Future<void> go(String location) async {
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go(location);
      await settle(16);
    }

    await settle(30);
    devAppearance.value = devAppearance.value.copyWith(
      themeMode: ThemeMode.light,
    );
    await settle(10);
    await shot('01-home');

    // The typical sale: + → a recent product → Save.
    await tester.tap(
      find.descendant(
        of: find.byType(AppBottomBar),
        matching: find.byIcon(AppIcons.add),
      ),
    );
    await settle(14);
    await tester.tap(
      find
          .descendant(
            of: find.byType(QuickAddSheet),
            matching: find.widgetWithText(AppChip, _name(_items[3])),
          )
          .first,
    );
    await settle(10);
    await shot('02-quick-add');
    Navigator.of(tester.element(find.byType(AppSheet).first)).pop();
    await settle(14);

    await go(AppRoutes.products);
    await shot('03-products');
    await go(AppRoutes.moreOwed);
    await shot('04-owed');
    await go(AppRoutes.archive);
    await shot('05-archive');

    await go(AppRoutes.home);
    devAppearance.value = devAppearance.value.copyWith(
      themeMode: ThemeMode.dark,
    );
    await settle(10);
    await shot('06-home-dark');
    devAppearance.value = devAppearance.value.copyWith(
      themeMode: ThemeMode.system,
    );
    await settle(4);
  });
}
