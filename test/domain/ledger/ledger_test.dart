import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/domain/entities/purchase.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/sale_return.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';
import 'package:sotuv_daftari/domain/ledger/ledger.dart';

import '../fixtures.dart';

const int p1 = 1;
const int p2 = 2;

void main() {
  late Fx fx;
  setUp(() => fx = Fx());

  Ledger compute({
    List<Purchase> purchases = const [],
    List<Sale> sales = const [],
    List<SaleReturn> returns = const [],
    List<StockAdjustment> adjustments = const [],
  }) => Ledger.compute(
    purchases: purchases,
    sales: sales,
    returns: returns,
    adjustments: adjustments,
  );

  group('moving average', () {
    test('two purchases average the cost; a sale takes it', () {
      final purchases = [
        fx.buy(p1, 10, m(100), d(2026, 12, 1)),
        fx.buy(p1, 10, m(200), d(2026, 12, 2)),
      ];
      final sale = fx.sell(p1, 5, m(300), d(2026, 12, 3));
      final ledger = compute(purchases: purchases, sales: [sale]);

      expect(
        ledger.saleCost(sale.id),
        SaleCost(cost: m(750), needsReview: false),
      );
      expect(
        ledger.stockOf(p1),
        StockLevel(quantity: 15, value: m(2250), averageCost: m(150)),
      );
    });

    test('the average follows each purchase', () {
      final ledger = compute(
        purchases: [
          fx.buy(p1, 2, m(100), d(2026, 12, 1)),
          fx.buy(p1, 1, m(400), d(2026, 12, 2)),
        ],
        sales: [fx.sell(p1, 1, m(500), d(2026, 12, 3))],
      );
      // (2×100 + 1×400) / 3 = 200 → sold 1 at 200 → 2 left worth 400.
      expect(ledger.stockOf(p1).averageCost, m(200));
      expect(ledger.stockOf(p1).value, m(400));
    });

    test('rounding never drifts: 3 pieces worth 10 000 sell to exactly 0', () {
      final purchases = [
        fx.buy(p1, 1, const Money(3000), d(2026, 12, 1)),
        fx.buy(p1, 2, const Money(3500), d(2026, 12, 1)),
      ];
      final sales = [
        fx.sell(p1, 1, m(1), d(2026, 12, 2)),
        fx.sell(p1, 1, m(1), d(2026, 12, 3)),
        fx.sell(p1, 1, m(1), d(2026, 12, 4)),
      ];
      final ledger = compute(purchases: purchases, sales: sales);
      final costs = [
        for (final s in sales) ledger.saleCost(s.id)!.cost.minorUnits,
      ];

      expect(costs.reduce((a, b) => a + b), 10000);
      expect(costs.every((c) => c == 3333 || c == 3334), isTrue);
      expect(ledger.stockOf(p1).quantity, 0);
      expect(ledger.stockOf(p1).value, Money.zero);
    });

    test('zero-price purchases cost 0 and are not flagged', () {
      final sale = fx.sell(p1, 2, m(50), d(2026, 12, 2));
      final ledger = compute(
        purchases: [fx.buy(p1, 5, Money.zero, d(2026, 12, 1))],
        sales: [sale],
      );
      expect(
        ledger.saleCost(sale.id),
        const SaleCost(cost: Money.zero, needsReview: false),
      );
      expect(ledger.stockOf(p1).averageCost, Money.zero);
    });

    test('products are independent', () {
      final ledger = compute(
        purchases: [
          fx.buy(p1, 1, m(100), d(2026, 12, 1)),
          fx.buy(p2, 1, m(900), d(2026, 12, 1)),
        ],
        sales: [fx.sell(p2, 1, m(1000), d(2026, 12, 2))],
      );
      expect(ledger.stockOf(p1).quantity, 1);
      expect(ledger.stockOf(p2).quantity, 0);
      expect(ledger.productIds, unorderedEquals([p1, p2]));
    });
  });

  group('same-date order (spec §4.7.1)', () {
    test('a purchase entered after a sale on the same date comes first', () {
      final sale = fx.sell(p1, 2, m(150), d(2026, 12, 5));
      final purchase = fx.buy(p1, 2, m(100), d(2026, 12, 5));
      final ledger = compute(purchases: [purchase], sales: [sale]);
      expect(
        ledger.saleCost(sale.id),
        SaleCost(cost: m(200), needsReview: false),
      );
    });

    test('ties among outflows follow entry order', () {
      final purchases = [
        fx.buy(p1, 1, m(100), d(2026, 12, 1)),
        fx.buy(p1, 1, m(300), d(2026, 12, 1)),
      ];
      final first = fx.sell(p1, 1, m(500), d(2026, 12, 2));
      final second = fx.sell(p1, 2, m(500), d(2026, 12, 2));
      final ledger = compute(purchases: purchases, sales: [second, first]);
      expect(ledger.saleCost(first.id)!.needsReview, isFalse);
      expect(ledger.saleCost(second.id)!.needsReview, isTrue);
    });
  });

  group('overselling (spec §4.7.2)', () {
    test('known average: cost at the average, flagged, stock negative', () {
      final sale = fx.sell(p1, 5, m(150), d(2026, 12, 2));
      final ledger = compute(
        purchases: [fx.buy(p1, 3, m(100), d(2026, 12, 1))],
        sales: [sale],
      );
      expect(
        ledger.saleCost(sale.id),
        SaleCost(cost: m(500), needsReview: true),
      );
      expect(
        ledger.stockOf(p1),
        StockLevel(quantity: -2, value: m(-200), averageCost: m(100)),
      );
      expect(ledger.needsReviewSaleIds, {sale.id});
    });

    test('out of stock but bought before: last known average', () {
      final sold = fx.sell(p1, 2, m(150), d(2026, 12, 2));
      final oversold = fx.sell(p1, 1, m(150), d(2026, 12, 3));
      final ledger = compute(
        purchases: [fx.buy(p1, 2, m(100), d(2026, 12, 1))],
        sales: [sold, oversold],
      );
      expect(ledger.saleCost(sold.id)!.needsReview, isFalse);
      expect(
        ledger.saleCost(oversold.id),
        SaleCost(cost: m(100), needsReview: true),
      );
    });

    test('never bought: cost 0 and flagged', () {
      final sale = fx.sell(p1, 2, m(150), d(2026, 12, 2));
      final ledger = compute(sales: [sale]);
      expect(
        ledger.saleCost(sale.id),
        const SaleCost(cost: Money.zero, needsReview: true),
      );
      expect(ledger.stockOf(p1).averageCost, isNull);
    });

    test('the flag clears when the missing purchase is added earlier', () {
      final sale = fx.sell(p1, 2, m(150), d(2026, 12, 5));
      final late = fx.buy(p1, 2, m(100), d(2026, 12, 6));
      expect(
        compute(
          purchases: [late],
          sales: [sale],
        ).saleCost(sale.id)!.needsReview,
        isTrue,
      );

      final missing = fx.buy(p1, 2, m(100), d(2026, 12, 5));
      final fixed = compute(purchases: [late, missing], sales: [sale]);
      expect(
        fixed.saleCost(sale.id),
        SaleCost(cost: m(200), needsReview: false),
      );
      expect(fixed.needsReviewSaleIds, isEmpty);
    });

    test('a purchase into negative stock sets the average to its price', () {
      final ledger = compute(
        purchases: [
          fx.buy(p1, 3, m(100), d(2026, 12, 1)),
          fx.buy(p1, 10, m(120), d(2026, 12, 3)),
        ],
        sales: [fx.sell(p1, 5, m(150), d(2026, 12, 2))],
      );
      expect(
        ledger.stockOf(p1),
        StockLevel(quantity: 8, value: m(960), averageCost: m(120)),
      );
    });

    test('a purchase that leaves stock still negative', () {
      final ledger = compute(
        purchases: [fx.buy(p1, 2, m(80), d(2026, 12, 3))],
        sales: [fx.sell(p1, 5, m(150), d(2026, 12, 2))],
      );
      expect(
        ledger.stockOf(p1),
        StockLevel(quantity: -3, value: m(-240), averageCost: m(80)),
      );
    });
  });

  group('editing and deleting history', () {
    test('editing a past purchase price recomputes later sales', () {
      final sale = fx.sell(p1, 2, m(150), d(2026, 12, 10));
      final before = fx.buy(p1, 5, m(100), d(2026, 12, 1), id: 50);
      final edited = fx.buy(p1, 5, m(110), d(2026, 12, 1), id: 50);
      expect(
        compute(purchases: [before], sales: [sale]).saleCost(sale.id)!.cost,
        m(200),
      );
      expect(
        compute(purchases: [edited], sales: [sale]).saleCost(sale.id)!.cost,
        m(220),
      );
    });

    test('deleting a past purchase flags the sale it covered', () {
      final sale = fx.sell(p1, 2, m(150), d(2026, 12, 10));
      final purchase = fx.buy(p1, 5, m(100), d(2026, 12, 1));
      expect(
        compute(purchases: [purchase], sales: [sale]).needsReviewSaleIds,
        isEmpty,
      );
      expect(compute(sales: [sale]).needsReviewSaleIds, {sale.id});
    });

    test('moving a purchase after the sale changes the order', () {
      final sale = fx.sell(p1, 1, m(150), d(2026, 12, 10));
      final moved = fx.buy(p1, 1, m(100), d(2026, 12, 11));
      expect(
        compute(purchases: [moved], sales: [sale]).saleCost(sale.id),
        const SaleCost(cost: Money.zero, needsReview: true),
      );
    });
  });

  group('returns (spec §4.7.5)', () {
    test('a full return restores exactly the sale cost', () {
      final sale = fx.sell(p1, 3, m(200), d(2026, 12, 2));
      final r = fx.ret(sale, 3, d(2026, 12, 4));
      final ledger = compute(
        purchases: [
          fx.buy(p1, 1, const Money(3000), d(2026, 12, 1)),
          fx.buy(p1, 2, const Money(3500), d(2026, 12, 1)),
        ],
        sales: [sale],
        returns: [r],
      );
      expect(ledger.returnCost(r.id), const Money(10000));
      expect(ledger.stockOf(p1).quantity, 3);
      expect(ledger.stockOf(p1).value, const Money(10000));
    });

    test('partial returns split the cost cumulatively', () {
      final sale = fx.sell(p1, 3, m(200), d(2026, 12, 2));
      final first = fx.ret(sale, 1, d(2026, 12, 3));
      final second = fx.ret(sale, 2, d(2026, 12, 4));
      final ledger = compute(
        purchases: [
          fx.buy(p1, 1, const Money(3000), d(2026, 12, 1)),
          fx.buy(p1, 2, const Money(3500), d(2026, 12, 1)),
        ],
        sales: [sale],
        returns: [first, second],
      );
      expect(ledger.returnCost(first.id), const Money(3333));
      expect(ledger.returnCost(second.id), const Money(6667));
    });

    test('a same-day return is processed after its sale', () {
      final sale = fx.sell(p1, 1, m(200), d(2026, 12, 2));
      final r = fx.ret(sale, 1, d(2026, 12, 2));
      final other = fx.sell(p1, 1, m(200), d(2026, 12, 2));
      final ledger = compute(
        purchases: [fx.buy(p1, 1, m(100), d(2026, 12, 2))],
        sales: [sale, other],
        returns: [r],
      );
      expect(ledger.saleCost(sale.id)!.needsReview, isFalse);
      // The return comes after both outflows of that day.
      expect(ledger.saleCost(other.id)!.needsReview, isTrue);
      expect(ledger.returnCost(r.id), m(100));
      expect(ledger.stockOf(p1).quantity, 0);
    });

    test('a return dated before its sale still goes after it', () {
      final sale = fx.sell(p1, 1, m(200), d(2026, 12, 5));
      final r = fx.ret(sale, 1, d(2026, 12, 3));
      final ledger = compute(
        purchases: [fx.buy(p1, 1, m(100), d(2026, 12, 1))],
        sales: [sale],
        returns: [r],
      );
      expect(ledger.saleCost(sale.id)!.needsReview, isFalse);
      expect(ledger.returnCost(r.id), m(100));
      expect(ledger.stockOf(p1, asOf: d(2026, 12, 4)).quantity, 1);
      expect(ledger.stockOf(p1, asOf: d(2026, 12, 5)).quantity, 1);
    });

    test('returning more than sold is capped', () {
      final sale = fx.sell(p1, 2, m(200), d(2026, 12, 2));
      final first = fx.ret(sale, 2, d(2026, 12, 3));
      final extra = fx.ret(sale, 1, d(2026, 12, 4));
      final ledger = compute(
        purchases: [fx.buy(p1, 2, m(100), d(2026, 12, 1))],
        sales: [sale],
        returns: [first, extra],
      );
      expect(ledger.returnCost(first.id), m(200));
      expect(ledger.returnCost(extra.id), Money.zero);
      expect(ledger.stockOf(p1).quantity, 2);
    });

    test('a return of an unknown sale is ignored', () {
      final ghost = fx.sell(p1, 1, m(200), d(2026, 12, 2));
      final r = fx.ret(ghost, 1, d(2026, 12, 3));
      final ledger = compute(returns: [r]);
      expect(ledger.returnCost(r.id), Money.zero);
      expect(ledger.stockOf(p1), StockLevel.empty);
    });

    test('a return into negative stock sets the average to its unit cost', () {
      final sale = fx.sell(p1, 3, m(200), d(2026, 12, 2));
      final r = fx.ret(sale, 1, d(2026, 12, 3));
      final ledger = compute(
        purchases: [fx.buy(p1, 1, m(100), d(2026, 12, 1))],
        sales: [sale],
        returns: [r],
      );
      // Sold 3 of 1 at avg 100 → stock −2; the return brings 1 back at 100.
      expect(
        ledger.stockOf(p1),
        StockLevel(quantity: -1, value: m(-100), averageCost: m(100)),
      );
    });
  });

  group('adjustments (spec §4.7.4)', () {
    test('a negative adjustment is a loss at the average cost', () {
      final a = fx.adj(
        p1,
        -2,
        d(2026, 12, 3),
        reason: AdjustmentReason.damaged,
      );
      final ledger = compute(
        purchases: [
          fx.buy(p1, 2, m(100), d(2026, 12, 1)),
          fx.buy(p1, 2, m(200), d(2026, 12, 2)),
        ],
        adjustments: [a],
      );
      expect(ledger.adjustmentValue(a.id), m(-300));
      expect(ledger.stockOf(p1).quantity, 2);
      expect(ledger.stockOf(p1).value, m(300));
    });

    test('a positive adjustment adds stock at the average cost (a gain)', () {
      final a = fx.adj(p1, 1, d(2026, 12, 3));
      final ledger = compute(
        purchases: [fx.buy(p1, 2, m(150), d(2026, 12, 1))],
        adjustments: [a],
      );
      expect(ledger.adjustmentValue(a.id), m(150));
      expect(
        ledger.stockOf(p1),
        StockLevel(quantity: 3, value: m(450), averageCost: m(150)),
      );
    });

    test('a positive adjustment at zero stock uses the last average', () {
      final a = fx.adj(p1, 2, d(2026, 12, 4));
      final ledger = compute(
        purchases: [fx.buy(p1, 1, m(150), d(2026, 12, 1))],
        sales: [fx.sell(p1, 1, m(200), d(2026, 12, 2))],
        adjustments: [a],
      );
      expect(ledger.adjustmentValue(a.id), m(300));
      expect(ledger.stockOf(p1).value, m(300));
    });

    test('a positive adjustment of a never-bought product costs 0', () {
      final a = fx.adj(p1, 4, d(2026, 12, 1));
      final ledger = compute(adjustments: [a]);
      expect(ledger.adjustmentValue(a.id), Money.zero);
      expect(ledger.stockOf(p1).quantity, 4);
      expect(ledger.stockOf(p1).value, Money.zero);
    });

    test('a negative adjustment beyond stock uses the last average', () {
      final a = fx.adj(p1, -3, d(2026, 12, 2), reason: AdjustmentReason.lost);
      final ledger = compute(
        purchases: [fx.buy(p1, 1, m(100), d(2026, 12, 1))],
        adjustments: [a],
      );
      expect(ledger.adjustmentValue(a.id), m(-300));
      expect(ledger.stockOf(p1).quantity, -2);
    });

    test('a zero delta and unknown ids are ignored', () {
      final a = fx.adj(p1, 0, d(2026, 12, 2));
      final ledger = compute(adjustments: [a]);
      expect(ledger.adjustmentValue(a.id), Money.zero);
      expect(ledger.saleCost(999), isNull);
      expect(ledger.returnCost(999), Money.zero);
      expect(ledger.stockOf(999), StockLevel.empty);
    });

    test('positive adjustments are inflows: they come before sales', () {
      final sale = fx.sell(p1, 1, m(200), d(2026, 12, 2));
      final a = fx.adj(p1, 1, d(2026, 12, 2));
      final ledger = compute(
        purchases: [fx.buy(p1, 1, m(100), d(2026, 12, 1))],
        sales: [sale],
        adjustments: [
          fx.adj(p1, -1, d(2026, 12, 2), reason: AdjustmentReason.gift),
          a,
        ],
      );
      // +1 (inflow) → 2, then gift −1 → 1, then the sale → 0. No oversell.
      expect(ledger.saleCost(sale.id)!.needsReview, isFalse);
    });
  });

  group('stock over time', () {
    test('stock as of a date, totals skip negative stock', () {
      final ledger = compute(
        purchases: [
          fx.buy(p1, 5, m(100), d(2026, 11, 20)),
          fx.buy(p2, 1, m(50), d(2026, 12, 2)),
        ],
        sales: [
          fx.sell(p1, 2, m(150), d(2026, 12, 1)),
          fx.sell(p2, 3, m(80), d(2026, 12, 3)),
        ],
      );
      expect(ledger.stockOf(p1, asOf: d(2026, 11, 19)), StockLevel.empty);
      expect(ledger.stockOf(p1, asOf: d(2026, 11, 30)).quantity, 5);
      expect(ledger.stockOf(p1, asOf: d(2026, 12, 1)).quantity, 3);
      expect(
        ledger.totalStock(asOf: d(2026, 11, 30)),
        StockTotals(quantity: 5, value: m(500)),
      );
      expect(
        ledger.totalStock(asOf: d(2026, 12, 2)),
        StockTotals(quantity: 4, value: m(350)),
      );
      // p2 is now −2: not subtracted.
      expect(ledger.totalStock(), StockTotals(quantity: 3, value: m(300)));
    });

    test('an empty ledger has no stock', () {
      final ledger = compute();
      expect(ledger.totalStock(), StockTotals.empty);
      expect(ledger.needsReviewSaleIds, isEmpty);
    });
  });

  test('large numbers do not overflow', () {
    const price = Money(999999999999); // 9 999 999 999.99
    final purchase = fx.buy(p1, 999999, price, d(2026, 12, 1));
    final big = fx.sell(p1, 999998, price, d(2026, 12, 2));
    final last = fx.sell(p1, 1, price, d(2026, 12, 3));
    final ledger = compute(purchases: [purchase], sales: [big, last]);
    expect(ledger.saleCost(big.id)!.cost, price * 999998);
    expect(ledger.saleCost(last.id)!.cost, price);
    expect(ledger.stockOf(p1).value, Money.zero);
  });
}
