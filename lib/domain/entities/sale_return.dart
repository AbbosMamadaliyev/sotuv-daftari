import 'package:equatable/equatable.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';

/// "Qaytarish" (spec §3, §4.7.5): goods returned from a sale. Booked in the
/// month of [date]; stock comes back at the sale's unit cost.
final class SaleReturn extends Equatable {
  const SaleReturn({
    required this.id,
    required this.saleId,
    required this.quantity,
    required this.date,
    required this.createdAt,
    this.note,
  });

  final int id;
  final int saleId;

  /// Pieces, > 0; total returned ≤ sold.
  final int quantity;

  /// On or after the sale date.
  final CalendarDate date;
  final String? note;

  /// UTC.
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, saleId, quantity, date, note, createdAt];
}
