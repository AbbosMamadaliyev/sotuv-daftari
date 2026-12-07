import 'package:equatable/equatable.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';

/// A payment towards an owed sale (spec §3, §4.7.6).
final class DebtPayment extends Equatable {
  const DebtPayment({
    required this.id,
    required this.saleId,
    required this.amount,
    required this.date,
    required this.createdAt,
  });

  final int id;
  final int saleId;

  /// > 0.
  final Money amount;
  final CalendarDate date;

  /// UTC.
  final DateTime createdAt;

  DebtPayment copyWith({Money? amount, CalendarDate? date}) => DebtPayment(
    id: id,
    saleId: saleId,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    createdAt: createdAt,
  );

  @override
  List<Object?> get props => [id, saleId, amount, date, createdAt];
}
