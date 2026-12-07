import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/data/db/app_database.dart';
import 'package:sotuv_daftari/data/repositories/drift_book_repository.dart';
import 'package:sotuv_daftari/data/repositories/drift_expense_repository.dart';
import 'package:sotuv_daftari/data/repositories/drift_product_repository.dart';
import 'package:sotuv_daftari/data/repositories/drift_record_repositories.dart';
import 'package:sotuv_daftari/data/repositories/drift_settings_repository.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';

/// A fresh in-memory database (schema v1 + seeds).
AppDatabase memoryDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

/// A clock set to a local time that ticks 1 ms on every read, so records
/// saved one after another get strictly increasing `createdAt`.
final class TestClock implements Clock {
  TestClock(this._now);

  DateTime _now;

  /// Jumps to [time] (local).
  set time(DateTime time) => _now = time;

  @override
  DateTime now() {
    final current = _now;
    _now = _now.add(const Duration(milliseconds: 1));
    return current;
  }
}

CalendarDate d(int year, int month, int day) => CalendarDate(year, month, day);

Money m(int major) => Money.major(major);

/// Matches a [WriteRejected] with [reason].
Matcher rejects(WriteRejection reason) =>
    throwsA(isA<WriteRejected>().having((e) => e.reason, 'reason', reason));

/// All repositories over one database and clock.
final class Repos {
  Repos(this.db, this.clock)
    : books = DriftBookRepository(db),
      settings = DriftSettingsRepository(db, clock),
      products = DriftProductRepository(db, clock),
      purchases = DriftPurchaseRepository(db, clock),
      sales = DriftSaleRepository(db, clock),
      returns = DriftSaleReturnRepository(db, clock),
      adjustments = DriftStockAdjustmentRepository(db, clock),
      payments = DriftDebtPaymentRepository(db, clock),
      expenses = DriftExpenseRepository(db, clock);

  /// Today is 2026-12-07 (November is open until the 5th has passed — it is
  /// already locked; December is open).
  factory Repos.fresh({DateTime? now}) =>
      Repos(memoryDatabase(), TestClock(now ?? DateTime(2026, 12, 7, 10)));

  final AppDatabase db;
  final TestClock clock;
  final DriftBookRepository books;
  final DriftSettingsRepository settings;
  final DriftProductRepository products;
  final DriftPurchaseRepository purchases;
  final DriftSaleRepository sales;
  final DriftSaleReturnRepository returns;
  final DriftStockAdjustmentRepository adjustments;
  final DriftDebtPaymentRepository payments;
  final DriftExpenseRepository expenses;

  Future<int> product(String name) async =>
      (await products.create(ProductDraft(name: name))).id;

  Future<Sale> sell(
    int productId,
    int quantity,
    Money price,
    CalendarDate date, {
    String? owedBy,
    Money? paidNow,
  }) => sales.add(
    SaleDraft(
      productId: productId,
      quantity: quantity,
      unitPrice: price,
      date: date,
      paymentStatus: owedBy == null ? PaymentStatus.paid : PaymentStatus.owed,
      customerName: owedBy,
    ),
    paidNow: paidNow,
  );

  Future<void> close() => db.close();
}
