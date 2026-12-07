import 'package:flutter/material.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/debt_payment.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/entities/purchase.dart';
import 'package:sotuv_daftari/domain/entities/sale_return.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';
import 'package:sotuv_daftari/domain/records/record_feed.dart';
import 'package:sotuv_daftari/domain/repositories/expense_repository.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// What a delete removed, kept for Undo (spec §4.5: Undo over "Are you
/// sure?").
sealed class DeletedRecord {
  const DeletedRecord();
}

/// A sale with its returns and payments (spec §4.7.8: one Undo restores
/// everything).
final class DeletedSaleRecord extends DeletedRecord {
  const DeletedSaleRecord(this.deleted);

  final DeletedSale deleted;

  /// Returns or payments went with it.
  bool get hadLinked =>
      deleted.returns.isNotEmpty || deleted.payments.isNotEmpty;
}

final class DeletedPurchaseRecord extends DeletedRecord {
  const DeletedPurchaseRecord(this.purchase);

  final Purchase purchase;
}

final class DeletedReturnRecord extends DeletedRecord {
  const DeletedReturnRecord(this.saleReturn);

  final SaleReturn saleReturn;
}

final class DeletedAdjustmentRecord extends DeletedRecord {
  const DeletedAdjustmentRecord(this.adjustment);

  final StockAdjustment adjustment;
}

final class DeletedPaymentRecord extends DeletedRecord {
  const DeletedPaymentRecord(this.payments);

  final List<DebtPayment> payments;
}

final class DeletedExpenseRecord extends DeletedRecord {
  const DeletedExpenseRecord(this.expense);

  final Expense expense;
}

/// Deletes any dated record and undoes the delete. Repositories re-check the
/// rules (closed months) and throw `WriteRejected`; Undo restores the
/// original ids and ignores the month lock (spec §4.7.13).
final class RecordActions {
  const RecordActions({
    required this._sales,
    required this._purchases,
    required this._returns,
    required this._adjustments,
    required this._payments,
    required this._expenses,
  });

  final SaleRepository _sales;
  final PurchaseRepository _purchases;
  final SaleReturnRepository _returns;
  final StockAdjustmentRepository _adjustments;
  final DebtPaymentRepository _payments;
  final ExpenseRepository _expenses;

  Future<DeletedRecord> delete(RecordEntry entry) async => switch (entry) {
    SaleEntry() => DeletedSaleRecord(await _sales.delete(entry.id)),
    PurchaseEntry() => DeletedPurchaseRecord(await _purchases.delete(entry.id)),
    ReturnEntry() => DeletedReturnRecord(await _returns.delete(entry.id)),
    AdjustmentEntry() => DeletedAdjustmentRecord(
      await _adjustments.delete(entry.id),
    ),
    PaymentEntry() => DeletedPaymentRecord(await _payments.delete([entry.id])),
    ExpenseEntry() => DeletedExpenseRecord(await _expenses.delete(entry.id)),
  };

  Future<void> undo(DeletedRecord deleted) => switch (deleted) {
    DeletedSaleRecord(:final deleted) => _sales.undoDelete(deleted),
    DeletedPurchaseRecord(:final purchase) => _purchases.undoDelete(purchase),
    DeletedReturnRecord(:final saleReturn) => _returns.undoDelete(saleReturn),
    DeletedAdjustmentRecord(:final adjustment) => _adjustments.undoDelete(
      adjustment,
    ),
    DeletedPaymentRecord(:final payments) => _payments.undoDelete(payments),
    DeletedExpenseRecord(:final expense) => _expenses.undoDelete(expense),
  };
}

/// "Deleted: …" with Undo, shown on [messenger] (the list row or sheet that
/// deleted the record may be gone by then).
void showDeletedSnackBar(
  ScaffoldMessengerState messenger,
  AppLocalizations l10n,
  RecordActions actions,
  DeletedRecord deleted,
  String summary,
) {
  final message = deleted is DeletedSaleRecord && deleted.hadLinked
      ? l10n.recordDeletedWithLinked(summary)
      : l10n.recordDeleted(summary);
  showUndoSnackBarOn(
    messenger,
    message: message,
    undoLabel: l10n.actionUndo,
    onUndo: () async {
      try {
        await actions.undo(deleted);
      } on Object catch (error) {
        debugPrint('[records] undo failed: $error');
        showMessageSnackBarOn(messenger, l10n.undoFailed);
      }
    },
  );
}
