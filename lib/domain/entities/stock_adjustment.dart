import 'package:equatable/equatable.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';

enum AdjustmentReason { countCorrection, damaged, lost, gift, other }

/// "Qoldiqni tuzatish" (spec §3, §4.7.4). A negative delta is a loss valued at
/// the average cost; a positive delta adds stock at the average cost and
/// reduces the month's losses.
final class StockAdjustment extends Equatable {
  const StockAdjustment({
    required this.id,
    required this.productId,
    required this.quantityDelta,
    required this.reason,
    required this.date,
    required this.createdAt,
    this.note,
  });

  final int id;
  final int productId;

  /// Non-zero; negative = stock removed.
  final int quantityDelta;
  final AdjustmentReason reason;
  final CalendarDate date;
  final String? note;

  /// UTC.
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    id,
    productId,
    quantityDelta,
    reason,
    date,
    note,
    createdAt,
  ];
}
