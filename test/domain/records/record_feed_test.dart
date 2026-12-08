import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/domain/entities/book.dart';
import 'package:sotuv_daftari/domain/entities/debt_payment.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/entities/product.dart';
import 'package:sotuv_daftari/domain/entities/purchase.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/sale_return.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';
import 'package:sotuv_daftari/domain/ledger/ledger.dart';
import 'package:sotuv_daftari/domain/records/record_feed.dart';

import '../fixtures.dart';

Product product(int id, String name, {String? sku}) =>
    Product(id: id, name: name, sku: sku, createdAt: DateTime.utc(2025));

const categories = [
  ExpenseCategory(id: 1, systemKey: ExpenseCategoryKey.delivery),
  ExpenseCategory(id: 2, customName: 'Ijara'),
];

String categoryName(ExpenseCategory c) => c.customName ?? 'Yetkazib berish';

Book book({
  List<Product> products = const [],
  List<Purchase> purchases = const [],
  List<Sale> sales = const [],
  List<SaleReturn> returns = const [],
  List<StockAdjustment> adjustments = const [],
  List<DebtPayment> payments = const [],
  List<Expense> expenses = const [],
}) => Book(
  products: products,
  purchases: purchases,
  sales: sales,
  returns: returns,
  adjustments: adjustments,
  payments: payments,
  expenseCategories: categories,
  expenses: expenses,
);

RecordFeed feedOf(Book b) => RecordFeed.build(
  b,
  Ledger.compute(
    purchases: b.purchases,
    sales: b.sales,
    returns: b.returns,
    adjustments: b.adjustments,
  ),
);

void main() {
  final products = [
    product(1, 'Daftar', sku: 'A-12'),
    product(2, 'Ruchka'),
    product(3, 'Qogʻoz'),
  ];

  group('RecordFeed', () {
    test('lists every type, newest first by date then entry order', () {
      final fx = Fx();
      final buy = fx.buy(1, 10, m(1000), d(2026, 12, 1));
      final sale = fx.sell(1, 3, m(1500), d(2026, 12, 3), owed: true);
      // Entered after the sale but dated earlier (from the paper notebook).
      final late = fx.buy(2, 5, m(200), d(2026, 12, 2));
      final ret = fx.ret(sale, 1, d(2026, 12, 4));
      final adj = fx.adj(1, -2, d(2026, 12, 4));
      final pay = fx.pay(sale, m(1000), d(2026, 12, 5));
      final exp = fx.expense(m(300), d(2026, 12, 5), categoryId: 2);
      final feed = feedOf(
        book(
          products: products,
          purchases: [buy, late],
          sales: [sale],
          returns: [ret],
          adjustments: [adj],
          payments: [pay],
          expenses: [exp],
        ),
      );

      expect(feed.entries.map((e) => e.key), [
        'expense:${exp.id}',
        'payment:${pay.id}',
        'adjustment:${adj.id}',
        'saleReturn:${ret.id}',
        'sale:${sale.id}',
        'purchase:${late.id}',
        'purchase:${buy.id}',
      ]);
      expect(feed.firstDate, d(2026, 12, 1));
    });

    test('the payment taken with a sale (same entry time) is newer than the '
        'sale, whatever the ids', () {
      final fx = Fx();
      final buy = fx.buy(1, 10, m(1000), d(2026, 12, 1));
      final sale = fx.sell(1, 3, m(1500), d(2026, 12, 3), owed: true);
      // Written in the sale's transaction: same instant; the payment's id
      // (another table) happens to be lower.
      final paidNow = DebtPayment(
        id: 1,
        saleId: sale.id,
        amount: m(1000),
        date: sale.date,
        createdAt: sale.createdAt,
      );
      final feed = feedOf(
        book(
          products: products,
          purchases: [buy],
          sales: [sale],
          payments: [paidNow],
        ),
      );
      expect(sale.id, greaterThan(paidNow.id));
      expect(feed.entries.map((e) => e.key), [
        'payment:${paidNow.id}',
        'sale:${sale.id}',
        'purchase:${buy.id}',
      ]);
    });

    test('carries the numbers a row shows', () {
      final fx = Fx();
      final buy = fx.buy(1, 10, m(1000), d(2026, 12, 1));
      final sale = fx.sell(1, 3, m(1500), d(2026, 12, 3));
      final ret = fx.ret(sale, 1, d(2026, 12, 4));
      final adj = fx.adj(1, -2, d(2026, 12, 4));
      final oversold = fx.sell(2, 1, m(500), d(2026, 12, 4));
      final pay = fx.pay(sale, m(700), d(2026, 12, 5));
      final feed = feedOf(
        book(
          products: products,
          purchases: [buy],
          sales: [sale, oversold],
          returns: [ret],
          adjustments: [adj],
          payments: [pay],
        ),
      );
      T entry<T extends RecordEntry>(int id) =>
          feed.entries.whereType<T>().singleWhere((e) => e.id == id);

      final s = entry<SaleEntry>(sale.id);
      expect(s.amount, m(4500));
      expect(s.returnedQuantity, 1);
      expect(s.needsReview, isFalse);
      expect(s.cost!.cost, m(3000));
      expect(entry<SaleEntry>(oversold.id).needsReview, isTrue);
      expect(entry<PurchaseEntry>(buy.id).amount, m(10000));
      final r = entry<ReturnEntry>(ret.id);
      expect(r.amount, m(1500));
      expect(r.productId, 1);
      expect(entry<AdjustmentEntry>(adj.id).amount, m(-2000));
      final p = entry<PaymentEntry>(pay.id);
      expect(p.amount, m(700));
      expect(p.productId, 1);
    });

    test('expenses keep their category; orphans are left out', () {
      final fx = Fx();
      final sale = fx.sell(1, 1, m(100), d(2026, 12, 1));
      final orphanReturn = SaleReturn(
        id: 99,
        saleId: 12345,
        quantity: 1,
        date: d(2026, 12, 2),
        createdAt: DateTime.utc(2026),
      );
      final exp = fx.expense(m(50), d(2026, 12, 2));
      final unknown = fx.expense(m(60), d(2026, 12, 2), categoryId: 77);
      final feed = feedOf(
        book(
          products: products,
          sales: [sale],
          returns: [orphanReturn],
          expenses: [exp, unknown],
        ),
      );
      final expenses = feed.entries.whereType<ExpenseEntry>().toList();
      expect(expenses, hasLength(2));
      expect(
        expenses.firstWhere((e) => e.id == exp.id).category,
        categories[0],
      );
      expect(expenses.firstWhere((e) => e.id == unknown.id).category, isNull);
      expect(expenses.first.productId, isNull);
      expect(feed.entries.whereType<ReturnEntry>(), isEmpty);
    });

    test('day, month and month list lookups', () {
      final fx = Fx();
      final feed = feedOf(
        book(
          products: products,
          purchases: [
            fx.buy(1, 1, m(1), d(2026, 10, 31)),
            fx.buy(1, 1, m(1), d(2026, 12, 1)),
            fx.buy(1, 1, m(1), d(2026, 12, 7)),
            fx.buy(1, 1, m(1), d(2026, 12, 7)),
          ],
        ),
      );
      expect(feed.on(d(2026, 12, 7)), hasLength(2));
      expect(feed.on(d(2026, 12, 6)), isEmpty);
      expect(feed.inMonth(YearMonth(2026, 12)), hasLength(3));
      expect(feed.inMonth(YearMonth(2026, 11)), isEmpty);
      expect(feed.months, [YearMonth(2026, 12), YearMonth(2026, 10)]);
      expect(RecordFeed.empty.firstDate, isNull);
      expect(RecordFeed.empty.months, isEmpty);
    });
  });

  group('filterRecords', () {
    final fx = Fx();
    final daftarBuy = fx.buy(
      1,
      10,
      m(1000),
      d(2026, 11, 20),
      supplier: 'Chorsu',
    );
    final daftarSale = fx.sell(
      1,
      2,
      m(1500),
      d(2026, 12, 2),
      owed: true,
      customer: 'Aliʼjon',
    );
    final ruchkaSale = fx.sell(
      2,
      1,
      m(500),
      d(2026, 12, 3),
      channel: 'Instagram',
      note: 'tez yetkazish',
    );
    final pay = fx.pay(daftarSale, m(1000), d(2026, 12, 4));
    final rent = fx.expense(m(300), d(2026, 12, 5), categoryId: 2);
    final delivery = fx.expense(m(50), d(2026, 12, 5), note: 'taksi');
    final feed = feedOf(
      book(
        products: products,
        purchases: [daftarBuy],
        sales: [daftarSale, ruchkaSale],
        payments: [pay],
        expenses: [rent, delivery],
      ),
    );

    List<String> run(RecordFilter filter) => [
      for (final e in filterRecords(
        feed.entries,
        filter,
        products: products,
        categories: categories,
        categoryName: categoryName,
      ))
        e.key,
    ];

    test('an empty filter returns the same list', () {
      expect(
        filterRecords(
          feed.entries,
          const RecordFilter(query: '  '),
          products: products,
          categories: categories,
          categoryName: categoryName,
        ),
        same(feed.entries),
      );
    });

    test('by type, product, month', () {
      expect(run(const RecordFilter(kind: RecordKind.sale)), [
        'sale:${ruchkaSale.id}',
        'sale:${daftarSale.id}',
      ]);
      // A payment belongs to its sale's product.
      expect(run(const RecordFilter(productId: 1)), [
        'payment:${pay.id}',
        'sale:${daftarSale.id}',
        'purchase:${daftarBuy.id}',
      ]);
      expect(run(RecordFilter(month: YearMonth(2026, 11))), [
        'purchase:${daftarBuy.id}',
      ]);
      expect(
        run(RecordFilter(kind: RecordKind.sale, month: YearMonth(2026, 11))),
        isEmpty,
      );
    });

    test('search: product name or code, people, channel, note, category', () {
      expect(run(const RecordFilter(query: 'daf')), [
        'payment:${pay.id}',
        'sale:${daftarSale.id}',
        'purchase:${daftarBuy.id}',
      ]);
      expect(run(const RecordFilter(query: 'a-12')), hasLength(3));
      // Apostrophe variants and case don't matter.
      expect(run(const RecordFilter(query: "ALI'JON")), [
        'payment:${pay.id}',
        'sale:${daftarSale.id}',
      ]);
      expect(run(const RecordFilter(query: 'insta')), [
        'sale:${ruchkaSale.id}',
      ]);
      expect(run(const RecordFilter(query: 'tez')), ['sale:${ruchkaSale.id}']);
      expect(run(const RecordFilter(query: 'chorsu')), [
        'purchase:${daftarBuy.id}',
      ]);
      // Localized default category name and a renamed one.
      expect(run(const RecordFilter(query: 'yetkazib')), [
        'expense:${delivery.id}',
      ]);
      expect(run(const RecordFilter(query: 'ijara')), ['expense:${rent.id}']);
      expect(run(const RecordFilter(query: 'taksi')), [
        'expense:${delivery.id}',
      ]);
      // Never across two fields ("Instagram" + "tez").
      expect(run(const RecordFilter(query: 'instagram tez')), isEmpty);
      expect(run(const RecordFilter(query: 'xyz')), isEmpty);
    });

    test('search combines with filters', () {
      expect(
        run(const RecordFilter(query: 'daftar', kind: RecordKind.purchase)),
        ['purchase:${daftarBuy.id}'],
      );
    });

    test('needs checking: only flagged sales', () {
      final fx = Fx();
      final ok = fx.sell(1, 1, m(10), d(2026, 12, 2));
      final flagged = fx.sell(2, 1, m(10), d(2026, 12, 2));
      final b = book(
        products: products,
        purchases: [fx.buy(1, 5, m(5), d(2026, 12, 1))],
        sales: [ok, flagged],
      );
      final entries = filterRecords(
        feedOf(b).entries,
        const RecordFilter(needsReviewOnly: true),
        products: products,
        categories: categories,
        categoryName: categoryName,
      );
      expect(entries.map((e) => e.id), [flagged.id]);
    });

    test('filter state helpers', () {
      const empty = RecordFilter();
      expect(empty.isEmpty, isTrue);
      expect(empty.hasFilters, isFalse);
      final f = empty.copyWith(
        kind: () => RecordKind.expense,
        month: () => YearMonth(2026, 12),
        query: 'x',
      );
      expect(f.isEmpty, isFalse);
      expect(f.hasFilters, isTrue);
      expect(f.cleared(), const RecordFilter(query: 'x'));
      expect(f.copyWith(kind: () => null).kind, isNull);
      expect(
        const RecordFilter(needsReviewOnly: true).copyWith(productId: () => 3),
        const RecordFilter(needsReviewOnly: true, productId: 3),
      );
    });
  });
}
