import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/sale_return.dart';

/// Pieces of [sale] that can still be returned (spec §4.7.5). Pass the sale's
/// returns; [excludingReturnId] leaves out the return being edited.
int returnableQuantity(
  Sale sale,
  Iterable<SaleReturn> returnsOfSale, {
  int? excludingReturnId,
}) {
  var returned = 0;
  for (final r in returnsOfSale) {
    if (r.saleId == sale.id && r.id != excludingReturnId) {
      returned += r.quantity;
    }
  }
  final left = sale.quantity - returned;
  return left < 0 ? 0 : left;
}

/// The smallest quantity a sale can be edited to: its returned pieces (≥ 1).
int minimumSaleQuantity(int saleId, Iterable<SaleReturn> returnsOfSale) {
  var returned = 0;
  for (final r in returnsOfSale) {
    if (r.saleId == saleId) returned += r.quantity;
  }
  return returned < 1 ? 1 : returned;
}

/// A return is dated on or after its sale (and never in the future).
bool isValidReturnDate(Sale sale, CalendarDate date, CalendarDate today) =>
    !date.isBefore(sale.date) && !date.isAfter(today);

/// A sale's date can't move after the date of any of its returns.
CalendarDate? latestSaleDateAllowed(
  int saleId,
  Iterable<SaleReturn> returnsOfSale,
) {
  CalendarDate? earliest;
  for (final r in returnsOfSale) {
    if (r.saleId != saleId) continue;
    if (earliest == null || r.date.isBefore(earliest)) earliest = r.date;
  }
  return earliest;
}
