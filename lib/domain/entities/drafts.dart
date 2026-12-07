import 'package:equatable/equatable.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/entities/purchase.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/sale_return.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';

// What a form submits: the user-editable fields of a record, without id and
// timestamps. Repositories validate drafts (`domain/rules/write_rules.dart`),
// normalize their text and stamp `createdAt` / `updatedAt`.

final class ProductDraft extends Equatable {
  const ProductDraft({required this.name, this.sku, this.minStock});

  final String name;
  final String? sku;
  final int? minStock;

  @override
  List<Object?> get props => [name, sku, minStock];
}

final class PurchaseDraft extends Equatable {
  const PurchaseDraft({
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.date,
    this.note,
    this.supplier,
    this.isOpeningStock = false,
  });

  /// The fields of an existing purchase (undo of an edit puts them back).
  PurchaseDraft.of(Purchase purchase)
    : this(
        productId: purchase.productId,
        quantity: purchase.quantity,
        unitPrice: purchase.unitPrice,
        date: purchase.date,
        note: purchase.note,
        supplier: purchase.supplier,
        isOpeningStock: purchase.isOpeningStock,
      );

  final int productId;
  final int quantity;
  final Money unitPrice;
  final CalendarDate date;
  final String? note;
  final String? supplier;
  final bool isOpeningStock;

  @override
  List<Object?> get props => [
    productId,
    quantity,
    unitPrice,
    date,
    note,
    supplier,
    isOpeningStock,
  ];
}

final class SaleDraft extends Equatable {
  const SaleDraft({
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.date,
    this.paymentStatus = PaymentStatus.paid,
    this.channel,
    this.customerName,
    this.dueDate,
    this.note,
  });

  /// The fields of an existing sale (undo of an edit puts them back).
  SaleDraft.of(Sale sale)
    : this(
        productId: sale.productId,
        quantity: sale.quantity,
        unitPrice: sale.unitPrice,
        date: sale.date,
        paymentStatus: sale.paymentStatus,
        channel: sale.channel,
        customerName: sale.customerName,
        dueDate: sale.dueDate,
        note: sale.note,
      );

  final int productId;
  final int quantity;
  final Money unitPrice;
  final CalendarDate date;
  final PaymentStatus paymentStatus;
  final String? channel;
  final String? customerName;
  final CalendarDate? dueDate;
  final String? note;

  bool get isOwed => paymentStatus == PaymentStatus.owed;

  Money get total => unitPrice * quantity;

  @override
  List<Object?> get props => [
    productId,
    quantity,
    unitPrice,
    date,
    paymentStatus,
    channel,
    customerName,
    dueDate,
    note,
  ];
}

final class SaleReturnDraft extends Equatable {
  const SaleReturnDraft({
    required this.saleId,
    required this.quantity,
    required this.date,
    this.note,
  });

  /// The fields of an existing return (undo of an edit puts them back).
  SaleReturnDraft.of(SaleReturn saleReturn)
    : this(
        saleId: saleReturn.saleId,
        quantity: saleReturn.quantity,
        date: saleReturn.date,
        note: saleReturn.note,
      );

  final int saleId;
  final int quantity;
  final CalendarDate date;
  final String? note;

  @override
  List<Object?> get props => [saleId, quantity, date, note];
}

final class StockAdjustmentDraft extends Equatable {
  const StockAdjustmentDraft({
    required this.productId,
    required this.quantityDelta,
    required this.reason,
    required this.date,
    this.note,
  });

  /// The fields of an existing adjustment (undo of an edit puts them back).
  StockAdjustmentDraft.of(StockAdjustment adjustment)
    : this(
        productId: adjustment.productId,
        quantityDelta: adjustment.quantityDelta,
        reason: adjustment.reason,
        date: adjustment.date,
        note: adjustment.note,
      );

  final int productId;
  final int quantityDelta;
  final AdjustmentReason reason;
  final CalendarDate date;
  final String? note;

  @override
  List<Object?> get props => [productId, quantityDelta, reason, date, note];
}

final class ExpenseDraft extends Equatable {
  const ExpenseDraft({
    required this.amount,
    required this.categoryId,
    required this.date,
    this.note,
  });

  /// The fields of an existing expense (undo of an edit puts them back).
  ExpenseDraft.of(Expense expense)
    : this(
        amount: expense.amount,
        categoryId: expense.categoryId,
        date: expense.date,
        note: expense.note,
      );

  final Money amount;
  final int categoryId;
  final CalendarDate date;
  final String? note;

  @override
  List<Object?> get props => [amount, categoryId, date, note];
}
