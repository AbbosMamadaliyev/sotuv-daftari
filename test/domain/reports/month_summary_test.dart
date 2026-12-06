import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/entities/purchase.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/sale_return.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';
import 'package:sotuv_daftari/domain/ledger/ledger.dart';
import 'package:sotuv_daftari/domain/reports/month_summary.dart';

import '../fixtures.dart';

const int p1 = 1;
const int p2 = 2;

void main() {
  late Fx fx;
  setUp(() => fx = Fx());

  MonthSummary summarize(
    YearMonth month, {
    required CalendarDate today,
    List<Purchase> purchases = const [],
    List<Sale> sales = const [],
    List<SaleReturn> returns = const [],
    List<StockAdjustment> adjustments = const [],
    List<Expense> expenses = const [],
  }) {
    final ledger = Ledger.compute(
      purchases: purchases,
      sales: sales,
      returns: returns,
      adjustments: adjustments,
    );
    return summarizeMonth(
      month: month,
      today: today,
      ledger: ledger,
      sales: sales,
      purchases: purchases,
      returns: returns,
      adjustments: adjustments,
      expenses: expenses,
    );
  }

  test('a typical month: profit is not sales minus purchases', () {
    final dec = YearMonth(2026, 12);
    final summary = summarize(
      dec,
      today: d(2026, 12, 20),
      purchases: [
        fx.buy(p1, 10, m(100), d(2026, 12, 1)),
        fx.buy(p2, 4, m(50), d(2026, 12, 2)),
      ],
      sales: [
        fx.sell(p1, 3, m(150), d(2026, 12, 5)),
        fx.sell(p2, 1, m(80), d(2026, 12, 6)),
      ],
      expenses: [
        fx.expense(m(30), d(2026, 12, 7)),
        fx.expense(m(999), d(2026, 11, 30)),
      ],
    );
    expect(summary.sales, m(530));
    expect(summary.returns, Money.zero);
    expect(summary.costOfSold, m(350));
    expect(summary.netLosses, Money.zero);
    expect(summary.profit, m(180));
    expect(summary.expenses, m(30));
    expect(summary.netProfit, m(150));
    expect(summary.bought, m(1200));
    expect(summary.stockLeft, StockTotals(quantity: 10, value: m(850)));
    expect(summary.stockAsOf, d(2026, 12, 20));
    expect(summary.needsReviewCount, 0);
  });

  test('opening stock counts for stock and cost, not for "bought"', () {
    final summary = summarize(
      YearMonth(2026, 12),
      today: d(2026, 12, 10),
      purchases: [
        fx.buy(p1, 5, m(100), d(2026, 12, 1), opening: true),
        fx.buy(p1, 5, m(100), d(2026, 12, 2)),
      ],
      sales: [fx.sell(p1, 2, m(150), d(2026, 12, 3))],
    );
    expect(summary.bought, m(500));
    expect(summary.costOfSold, m(200));
    expect(summary.stockLeft.quantity, 8);
  });

  test('month boundaries: 31 Dec vs 1 Jan, and stock carries over', () {
    final purchases = [fx.buy(p1, 10, m(100), d(2026, 12, 31))];
    final sales = [
      fx.sell(p1, 1, m(150), d(2026, 12, 31)),
      fx.sell(p1, 2, m(150), d(2027, 1, 1)),
    ];
    final dec = summarize(
      YearMonth(2026, 12),
      today: d(2027, 1, 15),
      purchases: purchases,
      sales: sales,
    );
    final jan = summarize(
      YearMonth(2027, 1),
      today: d(2027, 1, 15),
      purchases: purchases,
      sales: sales,
    );
    expect(dec.sales, m(150));
    expect(dec.stockAsOf, d(2026, 12, 31));
    expect(dec.stockLeft.quantity, 9);
    expect(jan.sales, m(300));
    expect(jan.bought, Money.zero);
    expect(jan.stockLeft.quantity, 7);
    expect(jan.stockAsOf, d(2027, 1, 15));
  });

  test('leap day belongs to February', () {
    final summary = summarize(
      YearMonth(2028, 2),
      today: d(2028, 3, 10),
      purchases: [fx.buy(p1, 1, m(10), d(2028, 2, 29))],
      sales: [fx.sell(p1, 1, m(20), d(2028, 2, 29))],
    );
    expect(summary.profit, m(10));
    expect(summary.stockAsOf, d(2028, 2, 29));
  });

  test('a return is booked in its own month; the sale month is unchanged', () {
    final purchases = [fx.buy(p1, 5, m(100), d(2026, 11, 1))];
    final sale = fx.sell(p1, 2, m(150), d(2026, 11, 20));
    final returns = [fx.ret(sale, 1, d(2026, 12, 3))];
    final nov = summarize(
      YearMonth(2026, 11),
      today: d(2026, 12, 10),
      purchases: purchases,
      sales: [sale],
      returns: returns,
    );
    final dec = summarize(
      YearMonth(2026, 12),
      today: d(2026, 12, 10),
      purchases: purchases,
      sales: [sale],
      returns: returns,
    );
    expect(nov.sales, m(300));
    expect(nov.profit, m(100));
    expect(dec.returns, m(150));
    expect(dec.sales, m(-150));
    expect(dec.costOfSold, m(-100));
    expect(dec.profit, m(-50));
    expect(dec.stockLeft.quantity, 4);
  });

  test('losses and gains from adjustments', () {
    final summary = summarize(
      YearMonth(2026, 12),
      today: d(2026, 12, 31),
      purchases: [fx.buy(p1, 10, m(100), d(2026, 12, 1))],
      adjustments: [
        fx.adj(p1, -3, d(2026, 12, 2), reason: AdjustmentReason.damaged),
        fx.adj(p1, 1, d(2026, 12, 3)),
        fx.adj(p1, -1, d(2026, 11, 30)),
      ],
    );
    // The Nov adjustment happened before any purchase (cost 0) and is in
    // another month anyway.
    expect(summary.netLosses, m(200));
    expect(summary.profit, m(-200));
  });

  test('a net gain makes losses negative and raises profit', () {
    final summary = summarize(
      YearMonth(2026, 12),
      today: d(2026, 12, 31),
      purchases: [fx.buy(p1, 2, m(100), d(2026, 12, 1))],
      adjustments: [fx.adj(p1, 1, d(2026, 12, 2))],
    );
    expect(summary.netLosses, m(-100));
    expect(summary.profit, m(100));
  });

  test('needs-review sales are counted per month', () {
    final summary = summarize(
      YearMonth(2026, 12),
      today: d(2026, 12, 31),
      sales: [
        fx.sell(p1, 1, m(10), d(2026, 12, 2)),
        fx.sell(p1, 1, m(10), d(2026, 11, 2)),
      ],
      returns: [],
    );
    expect(summary.needsReviewCount, 1);
    expect(summary.costOfSold, Money.zero);
  });

  test('a return whose sale is missing is ignored', () {
    final ghost = fx.sell(p1, 1, m(10), d(2026, 12, 1));
    final summary = summarize(
      YearMonth(2026, 12),
      today: d(2026, 12, 31),
      returns: [fx.ret(ghost, 1, d(2026, 12, 2))],
    );
    expect(summary.returns, Money.zero);
    expect(summary, isA<MonthSummary>());
    expect(summary.props, hasLength(10));
  });
}
