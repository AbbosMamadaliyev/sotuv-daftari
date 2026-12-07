import 'package:equatable/equatable.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/domain/entities/debt_payment.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/purchase.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/sale_return.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';

// Dated records. Every write is checked against the month lock (spec
// §4.7.7): a new or changed record can't be dated in a closed month or in
// the future, and records of closed months can't be edited or deleted.
// Methods throw `WriteRejected` when a rule is broken; nothing is written
// then.
//
// `delete` returns what was removed; `undoDelete` puts it back with the
// original ids and timestamps (the Undo snackbar). Undo skips the month lock
// — it restores a state from moments ago, and refusing it could lose data —
// but every other rule still applies. Restoring something that already
// exists is a no-op.

abstract interface class PurchaseRepository {
  Future<Purchase> add(PurchaseDraft draft);
  Future<Purchase> update(int id, PurchaseDraft draft);
  Future<Purchase> delete(int id);
  Future<void> undoDelete(Purchase purchase);
}

/// A deleted sale together with its returns and payments (spec §4.7.8).
final class DeletedSale extends Equatable {
  const DeletedSale({
    required this.sale,
    this.returns = const [],
    this.payments = const [],
  });

  final Sale sale;
  final List<SaleReturn> returns;
  final List<DebtPayment> payments;

  @override
  List<Object?> get props => [sale, returns, payments];
}

abstract interface class SaleRepository {
  /// [paidNow]: optional same-day payment of a new owed sale (spec §4.7.6).
  Future<Sale> add(SaleDraft draft, {Money? paidNow});

  /// Switching an owed sale to paid keeps its payments (they are ignored
  /// while it is paid and count again if it becomes owed).
  Future<Sale> update(int id, SaleDraft draft);

  /// Deletes the sale with its returns and payments; all of them must be in
  /// open months.
  Future<DeletedSale> delete(int id);
  Future<void> undoDelete(DeletedSale deleted);
}

abstract interface class SaleReturnRepository {
  Future<SaleReturn> add(SaleReturnDraft draft);
  Future<SaleReturn> update(int id, SaleReturnDraft draft);
  Future<SaleReturn> delete(int id);
  Future<void> undoDelete(SaleReturn saleReturn);
}

abstract interface class StockAdjustmentRepository {
  Future<StockAdjustment> add(StockAdjustmentDraft draft);
  Future<StockAdjustment> update(int id, StockAdjustmentDraft draft);
  Future<StockAdjustment> delete(int id);
  Future<void> undoDelete(StockAdjustment adjustment);
}

/// Result of a customer's lump-sum payment.
final class LumpSumResult extends Equatable {
  const LumpSumResult({required this.payments, required this.unapplied});

  /// One payment per sale, oldest sale first.
  final List<DebtPayment> payments;

  /// The part above the customer's total outstanding; not recorded.
  final Money unapplied;

  @override
  List<Object?> get props => [payments, unapplied];
}

abstract interface class DebtPaymentRepository {
  /// A payment towards one owed sale: dated on or after the sale, at most
  /// its outstanding amount.
  Future<DebtPayment> add({
    required int saleId,
    required Money amount,
    required CalendarDate date,
  });

  /// Spreads [amount] over the customer's owed sales dated on or before
  /// [date], oldest first, capped at their outstanding total (spec §4.7.6).
  /// [customerKey] is `nameKey(customerName)`.
  Future<LumpSumResult> addLumpSum({
    required String customerKey,
    required Money amount,
    required CalendarDate date,
  });

  /// Changes a payment's amount and date: the payment and its new date must
  /// be in open months, the date on or after the sale, and the amount at
  /// most what the sale still owes without this payment.
  Future<DebtPayment> update(
    int id, {
    required Money amount,
    required CalendarDate date,
  });

  /// Deletes payments by id (one, or all rows of a lump sum) in one go.
  Future<List<DebtPayment>> delete(List<int> ids);
  Future<void> undoDelete(List<DebtPayment> payments);
}
