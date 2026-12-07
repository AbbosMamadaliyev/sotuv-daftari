import 'package:equatable/equatable.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/domain/entities/book.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';
import 'package:sotuv_daftari/domain/ledger/ledger.dart';

enum HistoryKind { purchase, sale, saleReturn, adjustment }

/// One stock event of a product, as the product detail lists it.
final class HistoryEntry extends Equatable {
  const HistoryEntry({
    required this.kind,
    required this.id,
    required this.date,
    required this.createdAt,
    required this.quantity,
    required this.amount,
    this.unitPrice,
    this.needsReview = false,
    this.isOpeningStock = false,
    this.isOwed = false,
    this.reason,
  });

  final HistoryKind kind;

  /// Id of the record of [kind].
  final int id;
  final CalendarDate date;
  final DateTime createdAt;

  /// Pieces moved: positive into stock, negative out of it.
  final int quantity;

  /// Purchase: what was paid. Sale: what it sold for. Return: the refunded
  /// sale value. Adjustment: the value change at cost (negative = loss).
  final Money amount;

  /// Purchases and sales.
  final Money? unitPrice;
  final bool needsReview;
  final bool isOpeningStock;
  final bool isOwed;

  /// Adjustments.
  final AdjustmentReason? reason;

  @override
  List<Object?> get props => [kind, id];
}

/// Every purchase, sale, return and adjustment of [productId], newest first
/// (date, then entry order).
List<HistoryEntry> productHistory(Book book, Ledger ledger, int productId) {
  final entries = <HistoryEntry>[
    for (final p in book.purchases)
      if (p.productId == productId)
        HistoryEntry(
          kind: HistoryKind.purchase,
          id: p.id,
          date: p.date,
          createdAt: p.createdAt,
          quantity: p.quantity,
          unitPrice: p.unitPrice,
          amount: p.total,
          isOpeningStock: p.isOpeningStock,
        ),
  ];
  final salesOfProduct = {
    for (final s in book.sales)
      if (s.productId == productId) s.id: s,
  };
  for (final s in salesOfProduct.values) {
    entries.add(
      HistoryEntry(
        kind: HistoryKind.sale,
        id: s.id,
        date: s.date,
        createdAt: s.createdAt,
        quantity: -s.quantity,
        unitPrice: s.unitPrice,
        amount: s.total,
        needsReview: ledger.saleCost(s.id)?.needsReview ?? false,
        isOwed: s.isOwed,
      ),
    );
  }
  for (final r in book.returns) {
    final sale = salesOfProduct[r.saleId];
    if (sale == null) continue;
    entries.add(
      HistoryEntry(
        kind: HistoryKind.saleReturn,
        id: r.id,
        date: r.date,
        createdAt: r.createdAt,
        quantity: r.quantity,
        unitPrice: sale.unitPrice,
        amount: sale.unitPrice * r.quantity,
      ),
    );
  }
  for (final a in book.adjustments) {
    if (a.productId != productId) continue;
    entries.add(
      HistoryEntry(
        kind: HistoryKind.adjustment,
        id: a.id,
        date: a.date,
        createdAt: a.createdAt,
        quantity: a.quantityDelta,
        amount: ledger.adjustmentValue(a.id),
        reason: a.reason,
      ),
    );
  }
  entries.sort((a, b) {
    var c = b.date.compareTo(a.date);
    if (c != 0) return c;
    c = b.createdAt.compareTo(a.createdAt);
    return c != 0 ? c : b.id.compareTo(a.id);
  });
  return entries;
}
