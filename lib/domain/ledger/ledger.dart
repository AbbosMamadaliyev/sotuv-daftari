import 'package:equatable/equatable.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/int_math.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/domain/entities/purchase.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/sale_return.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';

/// Cost of one sale as derived by the ledger.
final class SaleCost extends Equatable {
  const SaleCost({required this.cost, required this.needsReview});

  /// Cost of all sold pieces (before returns).
  final Money cost;

  /// Processed while stock was lower than the sold quantity (spec §4.7.2).
  /// Derived: clears once the missing purchase is entered on an earlier or
  /// the same date.
  final bool needsReview;

  @override
  List<Object?> get props => [cost, needsReview];
}

/// Stock of one product at a point in time.
final class StockLevel extends Equatable {
  const StockLevel({
    required this.quantity,
    required this.value,
    this.averageCost,
  });

  static const StockLevel empty = StockLevel(quantity: 0, value: Money.zero);

  /// Pieces; negative after overselling.
  final int quantity;

  /// Total value at cost; 0 when [quantity] is 0, negative when it is
  /// negative.
  final Money value;

  /// Average unit cost (rounded), or the last known one when out of stock.
  /// `null` if the product never had a cost.
  final Money? averageCost;

  @override
  List<Object?> get props => [quantity, value, averageCost];
}

/// Stock totals over all products that have stock (quantity > 0). Oversold
/// products (negative stock) are not subtracted; their sales need review.
final class StockTotals extends Equatable {
  const StockTotals({required this.quantity, required this.value});

  static const StockTotals empty = StockTotals(quantity: 0, value: Money.zero);

  final int quantity;
  final Money value;

  @override
  List<Object?> get props => [quantity, value];
}

/// The stock ledger: replays every stock event chronologically and derives
/// stock, moving-average cost, the cost of each sale, the restored cost of
/// each return and the value of each adjustment (spec §4.2, §4.7.1–4.7.5).
///
/// Pure and recomputed from scratch, so editing or deleting any record is
/// just a new [Ledger.compute] call.
///
/// Per product it keeps quantity + total value (integers). An outflow of `q`
/// from `n ≥ q` pieces costs `round(value × q ÷ n)`; taking the last piece
/// takes the whole remaining value, so rounding never drifts. An inflow while
/// stock ≤ 0 sets the average cost to the inflow's unit cost.
final class Ledger {
  Ledger._(
    this._saleCosts,
    this._returnCosts,
    this._adjustmentValues,
    this._timelines,
  );

  factory Ledger.compute({
    required Iterable<Purchase> purchases,
    required Iterable<Sale> sales,
    Iterable<SaleReturn> returns = const [],
    Iterable<StockAdjustment> adjustments = const [],
  }) {
    final salesById = {for (final sale in sales) sale.id: sale};
    final events = <_Event>[
      for (final p in purchases)
        _Event(
          kind: _Kind.purchase,
          id: p.id,
          productId: p.productId,
          dateKey: p.date.key,
          phase: _Phase.inflow,
          createdAt: p.createdAt,
          quantity: p.quantity,
          unitPrice: p.unitPrice.minorUnits,
        ),
      for (final s in salesById.values)
        _Event(
          kind: _Kind.sale,
          id: s.id,
          productId: s.productId,
          dateKey: s.date.key,
          phase: _Phase.outflow,
          createdAt: s.createdAt,
          quantity: s.quantity,
        ),
      for (final a in adjustments)
        if (a.quantityDelta != 0)
          _Event(
            kind: a.quantityDelta > 0
                ? _Kind.adjustmentIn
                : _Kind.adjustmentOut,
            id: a.id,
            productId: a.productId,
            dateKey: a.date.key,
            phase: a.quantityDelta > 0 ? _Phase.inflow : _Phase.outflow,
            createdAt: a.createdAt,
            quantity: a.quantityDelta.abs(),
          ),
      for (final r in returns)
        if (salesById[r.saleId] case final sale?) _returnEvent(r, sale),
    ]..sort();

    final states = <int, _ProductState>{};
    final saleCosts = <int, SaleCost>{};
    final returnCosts = <int, Money>{};
    final adjustmentValues = <int, Money>{};
    final returnedQty = <int, int>{};

    for (final event in events) {
      final state = states.putIfAbsent(event.productId, _ProductState.new);
      switch (event.kind) {
        case _Kind.purchase:
          state.inflow(event.quantity, event.unitPrice * event.quantity);
        case _Kind.adjustmentIn:
          final added = state.valueAtAverage(event.quantity);
          state.inflow(event.quantity, added);
          adjustmentValues[event.id] = Money(added);
        case _Kind.adjustmentOut:
          adjustmentValues[event.id] = Money(-state.outflow(event.quantity));
        case _Kind.sale:
          final needsReview = state.quantity < event.quantity;
          saleCosts[event.id] = SaleCost(
            cost: Money(state.outflow(event.quantity)),
            needsReview: needsReview,
          );
        case _Kind.saleReturn:
          final sale = salesById[event.saleId]!;
          final already = returnedQty[sale.id] ?? 0;
          // Never return more than was sold (validation prevents it; the
          // ledger stays sane even with bad data).
          final qty = _min(event.quantity, sale.quantity - already);
          var restored = 0;
          if (qty > 0) {
            final saleCost = saleCosts[sale.id]?.cost.minorUnits ?? 0;
            // Cumulative split: all returns of a sale restore exactly its cost.
            restored =
                mulDivRound(saleCost, already + qty, sale.quantity) -
                mulDivRound(saleCost, already, sale.quantity);
            returnedQty[sale.id] = already + qty;
            state.inflow(qty, restored);
          }
          returnCosts[event.id] = Money(restored);
      }
      state.snapshot(event.dateKey);
    }

    return Ledger._(saleCosts, returnCosts, adjustmentValues, {
      for (final entry in states.entries) entry.key: entry.value.timeline,
    });
  }

  static _Event _returnEvent(SaleReturn r, Sale sale) {
    // Processed after its own sale: a return dated on (or, with bad data,
    // before) the sale date goes after that day's outflows.
    final sameDayAsSale = r.date.key <= sale.date.key;
    return _Event(
      kind: _Kind.saleReturn,
      id: r.id,
      productId: sale.productId,
      dateKey: sameDayAsSale ? sale.date.key : r.date.key,
      phase: sameDayAsSale ? _Phase.afterSales : _Phase.inflow,
      createdAt: r.createdAt,
      quantity: r.quantity,
      saleId: sale.id,
    );
  }

  final Map<int, SaleCost> _saleCosts;
  final Map<int, Money> _returnCosts;
  final Map<int, Money> _adjustmentValues;
  final Map<int, _Timeline> _timelines;

  /// `null` for an unknown sale id.
  SaleCost? saleCost(int saleId) => _saleCosts[saleId];

  /// Cost that a return put back into stock (reduces the cost of sold items
  /// in the return's month).
  Money returnCost(int returnId) => _returnCosts[returnId] ?? Money.zero;

  /// Value change of an adjustment: negative = loss, positive = gain.
  Money adjustmentValue(int adjustmentId) =>
      _adjustmentValues[adjustmentId] ?? Money.zero;

  /// Ids of sales that need checking (spec §4.7.2), all-time.
  Set<int> get needsReviewSaleIds => {
    for (final entry in _saleCosts.entries)
      if (entry.value.needsReview) entry.key,
  };

  /// Product ids that have at least one stock event.
  Iterable<int> get productIds => _timelines.keys;

  /// Stock of [productId] after all events up to and including [asOf]
  /// (all events when `null`).
  StockLevel stockOf(int productId, {CalendarDate? asOf}) =>
      _timelines[productId]?.at(asOf) ?? StockLevel.empty;

  /// Totals over products with stock > 0, as of [asOf].
  StockTotals totalStock({CalendarDate? asOf}) {
    var quantity = 0;
    var value = 0;
    for (final timeline in _timelines.values) {
      final level = timeline.at(asOf);
      if (level.quantity > 0) {
        quantity += level.quantity;
        value += level.value.minorUnits;
      }
    }
    return StockTotals(quantity: quantity, value: Money(value));
  }
}

int _min(int a, int b) => a < b ? a : b;

enum _Kind { purchase, adjustmentIn, saleReturn, sale, adjustmentOut }

/// Same-date order (spec §4.7.1): inflows, then outflows, then returns of
/// sales made that same day.
enum _Phase { inflow, outflow, afterSales }

final class _Event implements Comparable<_Event> {
  _Event({
    required this.kind,
    required this.id,
    required this.productId,
    required this.dateKey,
    required this.phase,
    required this.createdAt,
    required this.quantity,
    this.unitPrice = 0,
    this.saleId,
  });

  final _Kind kind;
  final int id;
  final int productId;
  final int dateKey;
  final _Phase phase;
  final DateTime createdAt;
  final int quantity;
  final int unitPrice;
  final int? saleId;

  @override
  int compareTo(_Event other) {
    var c = dateKey.compareTo(other.dateKey);
    if (c != 0) return c;
    c = phase.index.compareTo(other.phase.index);
    if (c != 0) return c;
    c = createdAt.compareTo(other.createdAt);
    if (c != 0) return c;
    c = kind.index.compareTo(other.kind.index);
    if (c != 0) return c;
    return id.compareTo(other.id);
  }
}

final class _ProductState {
  int quantity = 0;
  int value = 0;
  int? unitCost;
  final _Timeline timeline = _Timeline();

  void inflow(int qty, int inValue) {
    if (quantity <= 0) {
      final after = quantity + qty;
      value = mulDivRound(inValue, after, qty);
      quantity = after;
      unitCost = divRound(inValue, qty);
    } else {
      quantity += qty;
      value += inValue;
      unitCost = divRound(value, quantity);
    }
  }

  /// Value of [qty] pieces at the current average cost.
  int valueAtAverage(int qty) =>
      quantity > 0 ? mulDivRound(value, qty, quantity) : (unitCost ?? 0) * qty;

  /// Removes [qty] pieces and returns their cost.
  int outflow(int qty) {
    final int cost;
    if (quantity >= qty) {
      cost = mulDivRound(value, qty, quantity);
    } else {
      final onHand = quantity > 0 ? quantity : 0;
      final onHandValue = quantity > 0 ? value : 0;
      cost = onHandValue + (qty - onHand) * (unitCost ?? 0);
    }
    quantity -= qty;
    value -= cost;
    if (quantity > 0) unitCost = divRound(value, quantity);
    return cost;
  }

  void snapshot(int dateKey) {
    timeline.record(
      dateKey,
      StockLevel(
        quantity: quantity,
        value: Money(value),
        averageCost: unitCost == null ? null : Money(unitCost!),
      ),
    );
  }
}

/// End-of-day stock levels of one product, ordered by date.
final class _Timeline {
  final List<int> _dateKeys = [];
  final List<StockLevel> _levels = [];

  void record(int dateKey, StockLevel level) {
    if (_dateKeys.isNotEmpty && _dateKeys.last == dateKey) {
      _levels[_levels.length - 1] = level;
    } else {
      _dateKeys.add(dateKey);
      _levels.add(level);
    }
  }

  StockLevel at(CalendarDate? asOf) {
    if (_levels.isEmpty) return StockLevel.empty;
    if (asOf == null) return _levels.last;
    // Last index with dateKey <= asOf.
    var low = 0;
    var high = _dateKeys.length - 1;
    var found = -1;
    while (low <= high) {
      final mid = (low + high) >> 1;
      if (_dateKeys[mid] <= asOf.key) {
        found = mid;
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }
    return found < 0 ? StockLevel.empty : _levels[found];
  }
}
