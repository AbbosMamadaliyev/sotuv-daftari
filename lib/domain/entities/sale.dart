import 'package:equatable/equatable.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';

enum PaymentStatus { paid, owed }

/// "Sotildi" — stock going out (spec §3). The cost of the sold items is
/// derived by the ledger, never stored.
final class Sale extends Equatable {
  const Sale({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.date,
    required this.createdAt,
    required this.updatedAt,
    this.paymentStatus = PaymentStatus.paid,
    this.channel,
    this.customerName,
    this.dueDate,
    this.note,
  });

  final int id;
  final int productId;

  /// Pieces, > 0; never below the already returned quantity.
  final int quantity;

  /// ≥ 0.
  final Money unitPrice;
  final CalendarDate date;
  final PaymentStatus paymentStatus;
  final String? channel;

  /// Needed when [paymentStatus] is owed.
  final String? customerName;

  /// Only for owed sales.
  final CalendarDate? dueDate;
  final String? note;

  /// UTC; breaks ties between records of the same date (spec §4.7.1).
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isOwed => paymentStatus == PaymentStatus.owed;

  /// Gross total before returns.
  Money get total => unitPrice * quantity;

  @override
  List<Object?> get props => [
    id,
    productId,
    quantity,
    unitPrice,
    date,
    paymentStatus,
    channel,
    customerName,
    dueDate,
    note,
    createdAt,
    updatedAt,
  ];
}
