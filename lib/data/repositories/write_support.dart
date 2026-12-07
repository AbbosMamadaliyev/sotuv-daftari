import 'package:drift/drift.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/data/db/app_database.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';

/// Shared helpers for repository writes. Call them inside a transaction so
/// the checks and the write see the same data.
extension WriteSupport on AppDatabase {
  /// Today (device-local) and the reopened month, read from the settings
  /// row.
  Future<WriteContext> loadWriteContext(Clock clock) async {
    final settings = await select(appSettingsTable).getSingle();
    return WriteContext(
      today: CalendarDate.fromDateTime(clock.now()),
      reopenedMonth: settings.reopenedMonth,
    );
  }

  /// The product; with [active], also rejects an archived one.
  Future<ProductRow> requireProduct(int id, {bool active = false}) async {
    final row = await (select(
      products,
    )..where((p) => p.id.equals(id))).getSingleOrNull();
    if (row == null) throw const WriteRejected(WriteRejection.notFound);
    if (active && row.isArchived) {
      throw const WriteRejected(WriteRejection.productArchived);
    }
    return row;
  }

  Future<SaleRow> requireSale(int id) async {
    final row = await (select(
      sales,
    )..where((s) => s.id.equals(id))).getSingleOrNull();
    if (row == null) throw const WriteRejected(WriteRejection.notFound);
    return row;
  }

  Future<List<SaleReturnRow>> returnsOfSales(Iterable<int> saleIds) =>
      (select(saleReturns)
            ..where((r) => r.saleId.isIn(saleIds))
            ..orderBy([(r) => OrderingTerm.asc(r.id)]))
          .get();

  Future<List<DebtPaymentRow>> paymentsOfSales(Iterable<int> saleIds) =>
      (select(debtPayments)
            ..where((p) => p.saleId.isIn(saleIds))
            ..orderBy([(p) => OrderingTerm.asc(p.id)]))
          .get();
}

/// Now in UTC, truncated to the stored millisecond precision so an entity
/// returned by a write equals the one read back later.
DateTime nowUtc(Clock clock) => DateTime.fromMillisecondsSinceEpoch(
  clock.now().millisecondsSinceEpoch,
  isUtc: true,
);
