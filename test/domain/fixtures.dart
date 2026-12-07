import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/domain/entities/debt_payment.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/entities/purchase.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/sale_return.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';

CalendarDate d(int year, int month, int day) => CalendarDate(year, month, day);

Money m(int major) => Money.major(major);

/// Builds records with unique ids and strictly increasing `createdAt`
/// (= entry order), so same-date ordering is deterministic.
final class Fx {
  int _nextId = 1;
  int _tick = 0;

  DateTime _created() => DateTime.utc(2026).add(Duration(seconds: _tick++));

  Purchase buy(
    int productId,
    int quantity,
    Money unitPrice,
    CalendarDate date, {
    bool opening = false,
    String? supplier,
    String? note,
    int? id,
  }) {
    final created = _created();
    return Purchase(
      note: note,
      id: id ?? _nextId++,
      productId: productId,
      quantity: quantity,
      unitPrice: unitPrice,
      date: date,
      isOpeningStock: opening,
      supplier: supplier,
      createdAt: created,
      updatedAt: created,
    );
  }

  Sale sell(
    int productId,
    int quantity,
    Money unitPrice,
    CalendarDate date, {
    bool owed = false,
    String? customer,
    CalendarDate? due,
    String? channel,
    String? note,
    int? id,
  }) {
    final created = _created();
    return Sale(
      note: note,
      channel: channel,
      id: id ?? _nextId++,
      productId: productId,
      quantity: quantity,
      unitPrice: unitPrice,
      date: date,
      paymentStatus: owed ? PaymentStatus.owed : PaymentStatus.paid,
      customerName: customer,
      dueDate: due,
      createdAt: created,
      updatedAt: created,
    );
  }

  SaleReturn ret(Sale sale, int quantity, CalendarDate date) => SaleReturn(
    id: _nextId++,
    saleId: sale.id,
    quantity: quantity,
    date: date,
    createdAt: _created(),
  );

  StockAdjustment adj(
    int productId,
    int delta,
    CalendarDate date, {
    AdjustmentReason reason = AdjustmentReason.countCorrection,
  }) => StockAdjustment(
    id: _nextId++,
    productId: productId,
    quantityDelta: delta,
    reason: reason,
    date: date,
    createdAt: _created(),
  );

  DebtPayment pay(Sale sale, Money amount, CalendarDate date) => DebtPayment(
    id: _nextId++,
    saleId: sale.id,
    amount: amount,
    date: date,
    createdAt: _created(),
  );

  Expense expense(
    Money amount,
    CalendarDate date, {
    int categoryId = 1,
    String? note,
  }) {
    final created = _created();
    return Expense(
      note: note,
      id: _nextId++,
      amount: amount,
      categoryId: categoryId,
      date: date,
      createdAt: created,
      updatedAt: created,
    );
  }
}
