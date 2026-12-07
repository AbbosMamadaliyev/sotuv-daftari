import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/domain/catalog/catalog_index.dart';
import 'package:sotuv_daftari/domain/catalog/product_history.dart';
import 'package:sotuv_daftari/domain/entities/book.dart';
import 'package:sotuv_daftari/domain/entities/product.dart';
import 'package:sotuv_daftari/domain/entities/purchase.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/sale_return.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';
import 'package:sotuv_daftari/domain/ledger/ledger.dart';

import '../fixtures.dart';

Product product(
  int id,
  String name, {
  bool archived = false,
  String? sku,
  int? minStock,
  int createdSecond = 0,
}) => Product(
  id: id,
  name: name,
  sku: sku,
  minStock: minStock,
  isArchived: archived,
  createdAt: DateTime.utc(2025).add(Duration(seconds: createdSecond)),
);

Book book({
  List<Product> products = const [],
  List<Purchase> purchases = const [],
  List<Sale> sales = const [],
  List<SaleReturn> returns = const [],
  List<StockAdjustment> adjustments = const [],
}) => Book(
  products: products,
  purchases: purchases,
  sales: sales,
  returns: returns,
  adjustments: adjustments,
  payments: const [],
  expenseCategories: const [],
  expenses: const [],
);

void main() {
  group('last prices', () {
    test('take the chronologically last record, not the last entered', () {
      final fx = Fx();
      final index = CatalogIndex.build(
        book(
          products: [product(1, 'Cup')],
          purchases: [
            fx.buy(1, 5, m(100), d(2026, 12, 5)),
            // Entered later, but dated earlier (backfill from paper).
            fx.buy(1, 5, m(90), d(2026, 12, 1)),
          ],
          sales: [
            fx.sell(1, 1, m(150), d(2026, 12, 6)),
            fx.sell(1, 1, m(140), d(2026, 12, 6)),
            fx.sell(1, 1, m(120), d(2026, 12, 2)),
          ],
        ),
      );
      expect(index.lastPurchasePrice(1), m(100));
      // Same date: the later entry wins.
      expect(index.lastSalePrice(1), m(140));
      expect(index.lastPrice(1, EntryKind.sold), m(140));
      expect(index.lastPrice(1, EntryKind.bought), m(100));
    });

    test('are null for a product without records', () {
      final index = CatalogIndex.build(book(products: [product(1, 'Cup')]));
      expect(index.lastSalePrice(1), isNull);
      expect(index.lastPurchasePrice(1), isNull);
      expect(index.hasHistory(1), isFalse);
    });

    test('a zero price is a real price', () {
      final fx = Fx();
      final index = CatalogIndex.build(
        book(
          products: [product(1, 'Gift')],
          purchases: [fx.buy(1, 1, Money.zero, d(2026, 12, 1))],
        ),
      );
      expect(index.lastPurchasePrice(1), Money.zero);
    });
  });

  group('history', () {
    test('purchases, sales and adjustments count; returns alone do not', () {
      final fx = Fx();
      final index = CatalogIndex.build(
        book(
          products: [
            product(1, 'A'),
            product(2, 'B'),
            product(3, 'C'),
            product(4, 'D'),
          ],
          purchases: [fx.buy(1, 1, m(1), d(2026, 12, 1))],
          sales: [fx.sell(2, 1, m(1), d(2026, 12, 1))],
          adjustments: [fx.adj(3, -1, d(2026, 12, 1))],
        ),
      );
      expect([1, 2, 3, 4].map(index.hasHistory), [true, true, true, false]);
    });
  });

  group('recent products', () {
    final fx = Fx();
    final products = [
      product(1, 'Sold first'),
      product(2, 'Sold last'),
      product(3, 'Only bought'),
      product(4, 'New, older', createdSecond: 1),
      product(5, 'New, newest', createdSecond: 2),
      product(6, 'Archived', archived: true),
    ];
    final data = book(
      products: products,
      purchases: [
        fx.buy(3, 1, m(1), d(2026, 12, 1)),
        fx.buy(1, 1, m(1), d(2026, 12, 1)),
      ],
      sales: [
        fx.sell(1, 1, m(1), d(2026, 12, 2)),
        fx.sell(6, 1, m(1), d(2026, 12, 2)),
        fx.sell(2, 1, m(1), d(2026, 12, 1)), // entered last, older date
      ],
    );
    final index = CatalogIndex.build(data);

    test('Sold: last sold (by entry), then bought, then new products', () {
      expect(index.recentProducts(EntryKind.sold).map((p) => p.id), [
        2,
        1,
        3,
        5,
        4,
      ]);
    });

    test('Bought: last bought first', () {
      expect(index.recentProducts(EntryKind.bought).map((p) => p.id), [
        1,
        3,
        2,
        5,
        4,
      ]);
    });

    test('respects the limit and skips archived products', () {
      expect(index.recentProducts(EntryKind.sold, limit: 2).map((p) => p.id), [
        2,
        1,
      ]);
      expect(
        index.recentProducts(EntryKind.sold).any((p) => p.isArchived),
        isFalse,
      );
    });
  });

  group('search', () {
    final index = CatalogIndex.build(
      book(
        products: [
          product(1, 'Oʻyinchoq mashina'),
          product(2, 'Katta mashina'),
          product(3, 'Mashina qizil', sku: 'MQ-1'),
          product(4, 'Ёлка'),
          product(5, 'Mashina eski', archived: true),
          product(6, 'Daftar', sku: 'D-77'),
        ],
      ),
    );

    test('prefix matches first, then contains, alphabetical', () {
      expect(index.search('mash').map((p) => p.id), [3, 2, 1]);
    });

    test('ignores case, apostrophe variants and ё', () {
      expect(index.search("o'yin").map((p) => p.id), [1]);
      expect(index.search('ЕЛКА').map((p) => p.id), [4]);
    });

    test('matches the SKU', () {
      expect(index.search('d-7').map((p) => p.id), [6]);
    });

    test('archived products only when asked', () {
      expect(index.search('eski'), isEmpty);
      expect(index.search('eski', archived: true).map((p) => p.id), [5]);
    });

    test('an empty query lists all products of the kind, by name', () {
      expect(index.search('  ').map((p) => p.id), [6, 2, 3, 1, 4]);
      expect(index.activeProducts.map((p) => p.id), [6, 2, 3, 1, 4]);
      expect(index.archivedProducts.map((p) => p.id), [5]);
    });

    test('exact match finds active and archived names', () {
      expect(index.exactMatch('  katta   MASHINA ')?.id, 2);
      expect(index.exactMatch('mashina eski')?.id, 5);
      expect(index.exactMatch('mashina'), isNull);
      expect(index.exactMatch(''), isNull);
    });
  });

  group('suggestions', () {
    final fx = Fx();
    final index = CatalogIndex.build(
      book(
        products: [product(1, 'A')],
        sales: [
          fx.sell(1, 1, m(1), d(2026, 12, 1), channel: 'instagram'),
          fx.sell(1, 1, m(1), d(2026, 12, 1), channel: 'Telegram'),
          fx.sell(1, 1, m(1), d(2026, 12, 1), channel: 'Instagram'),
          fx.sell(1, 1, m(1), d(2026, 12, 1), owed: true, customer: 'Ali'),
          fx.sell(1, 1, m(1), d(2026, 12, 1), owed: true, customer: 'Vali'),
        ],
        purchases: [fx.buy(1, 1, m(1), d(2026, 12, 1), supplier: 'Bozor')],
      ),
    );

    test('distinct, latest spelling, most recent first', () {
      expect(index.channels, ['Instagram', 'Telegram']);
      expect(index.customers, ['Vali', 'Ali']);
      expect(index.suppliers, ['Bozor']);
    });

    test('filter by what is typed, never the full match', () {
      expect(suggest(index.channels, ''), ['Instagram', 'Telegram']);
      expect(suggest(index.channels, 'gram'), ['Instagram', 'Telegram']);
      expect(suggest(index.channels, 'TELE'), ['Telegram']);
      expect(suggest(index.channels, 'telegram'), isEmpty);
      expect(suggest(index.channels, '', limit: 1), ['Instagram']);
    });
  });

  group('margin', () {
    test('profit share of the price, rounded', () {
      expect(marginPercent(price: m(150), cost: m(100)), 33);
      expect(marginPercent(price: m(200), cost: m(100)), 50);
      expect(marginPercent(price: m(100), cost: m(100)), 0);
      expect(marginPercent(price: m(80), cost: m(100)), -25);
      expect(marginPercent(price: const Money(3), cost: const Money(2)), 33);
      expect(marginPercent(price: const Money(8), cost: const Money(1)), 88);
    });

    test('unknown without a price or a cost', () {
      expect(marginPercent(price: null, cost: m(1)), isNull);
      expect(marginPercent(price: m(1), cost: null), isNull);
      expect(marginPercent(price: Money.zero, cost: m(1)), isNull);
    });

    test('large values do not overflow', () {
      expect(
        marginPercent(
          price: const Money(999999999999),
          cost: const Money(499999999999),
        ),
        50,
      );
    });
  });

  test('low stock: at or below the threshold, only when one is set', () {
    expect(isLowStock(product(1, 'A', minStock: 3), 3), isTrue);
    expect(isLowStock(product(1, 'A', minStock: 3), 4), isFalse);
    expect(isLowStock(product(1, 'A', minStock: 0), 0), isTrue);
    expect(isLowStock(product(1, 'A', minStock: 0), -2), isTrue);
    expect(isLowStock(product(1, 'A'), 0), isFalse);
  });

  group('product history', () {
    test('every event of the product, newest first, with amounts', () {
      final fx = Fx();
      final buy = fx.buy(1, 10, m(100), d(2026, 12, 1), opening: true);
      final sale = fx.sell(
        1,
        4,
        m(150),
        d(2026, 12, 3),
        owed: true,
        customer: 'A',
      );
      final other = fx.sell(2, 1, m(1), d(2026, 12, 3));
      final oversell = fx.sell(1, 9, m(150), d(2026, 12, 4));
      final ret = fx.ret(sale, 1, d(2026, 12, 4));
      final damaged = fx.adj(
        1,
        -1,
        d(2026, 12, 2),
        reason: AdjustmentReason.damaged,
      );
      final data = book(
        products: [product(1, 'A'), product(2, 'B')],
        purchases: [buy],
        sales: [sale, other, oversell],
        returns: [ret],
        adjustments: [damaged],
      );
      final ledger = Ledger.compute(
        purchases: data.purchases,
        sales: data.sales,
        returns: data.returns,
        adjustments: data.adjustments,
      );
      final history = productHistory(data, ledger, 1);

      expect(history.map((e) => (e.kind, e.id)), [
        (HistoryKind.saleReturn, ret.id),
        (HistoryKind.sale, oversell.id),
        (HistoryKind.sale, sale.id),
        (HistoryKind.adjustment, damaged.id),
        (HistoryKind.purchase, buy.id),
      ]);
      final byKind = {for (final e in history) (e.kind, e.id): e};
      final purchase = byKind[(HistoryKind.purchase, buy.id)]!;
      expect(purchase.quantity, 10);
      expect(purchase.amount, m(1000));
      expect(purchase.isOpeningStock, isTrue);
      final sold = byKind[(HistoryKind.sale, sale.id)]!;
      expect(sold.quantity, -4);
      expect(sold.amount, m(600));
      expect(sold.isOwed, isTrue);
      expect(sold.needsReview, isFalse);
      expect(byKind[(HistoryKind.sale, oversell.id)]!.needsReview, isTrue);
      final returned = byKind[(HistoryKind.saleReturn, ret.id)]!;
      expect(returned.quantity, 1);
      expect(returned.amount, m(150));
      final adjustment = byKind[(HistoryKind.adjustment, damaged.id)]!;
      expect(adjustment.quantity, -1);
      expect(adjustment.amount, m(-100));
      expect(adjustment.reason, AdjustmentReason.damaged);
    });
  });
}
