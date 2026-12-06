import 'package:equatable/equatable.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';

/// "Olindi" — stock coming in (spec §3).
final class Purchase extends Equatable {
  const Purchase({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.date,
    required this.createdAt,
    required this.updatedAt,
    this.note,
    this.supplier,
    this.isOpeningStock = false,
  });

  final int id;
  final int productId;

  /// Pieces, > 0.
  final int quantity;

  /// ≥ 0.
  final Money unitPrice;
  final CalendarDate date;
  final String? note;
  final String? supplier;

  /// Goods already on the shelf when the user started (spec §4.7.3): count for
  /// stock and cost, excluded from "Bought this month".
  final bool isOpeningStock;

  /// UTC; breaks ties between records of the same date (spec §4.7.1).
  final DateTime createdAt;
  final DateTime updatedAt;

  Money get total => unitPrice * quantity;

  @override
  List<Object?> get props => [
    id,
    productId,
    quantity,
    unitPrice,
    date,
    note,
    supplier,
    isOpeningStock,
    createdAt,
    updatedAt,
  ];
}
