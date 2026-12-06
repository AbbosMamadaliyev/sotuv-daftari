import 'package:equatable/equatable.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/entities/purchase.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/sale_return.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';
import 'package:sotuv_daftari/domain/ledger/ledger.dart';

/// Dashboard numbers for one month (spec §4.3). "Owed to me" is all-time and
/// comes from the debt engine.
final class MonthSummary extends Equatable {
  const MonthSummary({
    required this.month,
    required this.stockAsOf,
    required this.sales,
    required this.returns,
    required this.costOfSold,
    required this.netLosses,
    required this.expenses,
    required this.bought,
    required this.stockLeft,
    required this.needsReviewCount,
  });

  final YearMonth month;

  /// Date [stockLeft] refers to: the month's last day, or today for the
  /// current month.
  final CalendarDate stockAsOf;

  /// Revenue net of returns booked this month.
  final Money sales;

  /// Revenue given back by returns booked this month (already in [sales]).
  final Money returns;

  /// Cost of sold items net of the cost restored by returns.
  final Money costOfSold;

  /// Adjustment losses minus gains; negative = net gain.
  final Money netLosses;
  final Money expenses;

  /// Purchases of the month, excluding opening stock (spec §4.7.3).
  final Money bought;
  final StockTotals stockLeft;

  /// This month's sales that need checking.
  final int needsReviewCount;

  /// Sales − cost of sold items − losses. NOT sales − purchases.
  Money get profit => sales - costOfSold - netLosses;

  Money get netProfit => profit - expenses;

  @override
  List<Object?> get props => [
    month,
    stockAsOf,
    sales,
    returns,
    costOfSold,
    netLosses,
    expenses,
    bought,
    stockLeft,
    needsReviewCount,
  ];
}

/// Summarizes [month]. Pass all records (any month); they are filtered here.
MonthSummary summarizeMonth({
  required YearMonth month,
  required CalendarDate today,
  required Ledger ledger,
  required Iterable<Sale> sales,
  required Iterable<Purchase> purchases,
  Iterable<SaleReturn> returns = const [],
  Iterable<StockAdjustment> adjustments = const [],
  Iterable<Expense> expenses = const [],
}) {
  var gross = 0;
  var cost = 0;
  var needsReview = 0;
  final salesById = <int, Sale>{};
  for (final sale in sales) {
    salesById[sale.id] = sale;
    if (!month.contains(sale.date)) continue;
    gross += sale.total.minorUnits;
    final saleCost = ledger.saleCost(sale.id);
    if (saleCost != null) {
      cost += saleCost.cost.minorUnits;
      if (saleCost.needsReview) needsReview++;
    }
  }

  var returned = 0;
  for (final r in returns) {
    if (!month.contains(r.date)) continue;
    final sale = salesById[r.saleId];
    if (sale == null) continue;
    returned += (sale.unitPrice * r.quantity).minorUnits;
    cost -= ledger.returnCost(r.id).minorUnits;
  }

  var losses = 0;
  for (final a in adjustments) {
    if (month.contains(a.date)) {
      losses -= ledger.adjustmentValue(a.id).minorUnits;
    }
  }

  var bought = 0;
  for (final p in purchases) {
    if (!p.isOpeningStock && month.contains(p.date)) {
      bought += p.total.minorUnits;
    }
  }

  var spent = 0;
  for (final e in expenses) {
    if (month.contains(e.date)) spent += e.amount.minorUnits;
  }

  final stockAsOf = CalendarDate.min(month.lastDay, today);
  return MonthSummary(
    month: month,
    stockAsOf: stockAsOf,
    sales: Money(gross - returned),
    returns: Money(returned),
    costOfSold: Money(cost),
    netLosses: Money(losses),
    expenses: Money(spent),
    bought: Money(bought),
    stockLeft: ledger.totalStock(asOf: stockAsOf),
    needsReviewCount: needsReview,
  );
}
