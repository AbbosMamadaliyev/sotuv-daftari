// The Drift DSL defines CHECK constraints by referring to the column's own
// getter; that is not recursion at runtime.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';
import 'package:sotuv_daftari/data/db/converters.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';

// Schema v1 (spec §3). Rules that keep the math sane are CHECK constraints;
// everything else (limits, lock, return/payment rules) is validated by the
// repositories with the pure functions in `domain/rules/`.
//
// Conventions: ids are `INTEGER PRIMARY KEY AUTOINCREMENT` (never reused, so
// an undo can re-insert a deleted row with its original id); money is
// integer minor units; record dates are `yyyymmdd`; timestamps are UTC epoch
// milliseconds; enums are stored by name. Foreign keys are enforced
// (`PRAGMA foreign_keys = ON`) without cascades: deleting a parent with
// children fails instead of silently deleting them.

@DataClassName('ProductRow')
class Products extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Display form (trimmed, single spaces).
  TextColumn get name => text().check(name.length.isBiggerThanValue(0))();

  /// `nameKey(name)`: case/apostrophe/`ё`-insensitive uniqueness and search.
  TextColumn get nameKey => text().unique()();
  TextColumn get sku => text().nullable()();
  IntColumn get minStock =>
      integer().nullable().check(minStock.isBiggerOrEqualValue(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer().map(const UtcMillisConverter())();
}

@DataClassName('PurchaseRow')
@TableIndex(name: 'purchases_date', columns: {#date})
@TableIndex(name: 'purchases_product_id', columns: {#productId})
class Purchases extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId => integer().references(Products, #id)();
  IntColumn get quantity => integer().check(quantity.isBiggerThanValue(0))();
  IntColumn get unitPrice => integer()
      .map(const MoneyConverter())
      .check(unitPrice.isBiggerOrEqualValue(0))();
  IntColumn get date => integer().map(const CalendarDateConverter())();
  TextColumn get note => text().nullable()();
  TextColumn get supplier => text().nullable()();
  BoolColumn get isOpeningStock =>
      boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer().map(const UtcMillisConverter())();
  IntColumn get updatedAt => integer().map(const UtcMillisConverter())();
}

@DataClassName('SaleRow')
@TableIndex(name: 'sales_date', columns: {#date})
@TableIndex(name: 'sales_product_id', columns: {#productId})
class Sales extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId => integer().references(Products, #id)();
  IntColumn get quantity => integer().check(quantity.isBiggerThanValue(0))();
  IntColumn get unitPrice => integer()
      .map(const MoneyConverter())
      .check(unitPrice.isBiggerOrEqualValue(0))();
  IntColumn get date => integer().map(const CalendarDateConverter())();
  TextColumn get paymentStatus => textEnum<PaymentStatus>().check(
    paymentStatus.isIn(PaymentStatus.values.map((v) => v.name)),
  )();
  TextColumn get channel => text().nullable()();
  TextColumn get customerName => text().nullable()();
  IntColumn get dueDate =>
      integer().map(const CalendarDateConverter()).nullable()();
  TextColumn get note => text().nullable()();
  IntColumn get createdAt => integer().map(const UtcMillisConverter())();
  IntColumn get updatedAt => integer().map(const UtcMillisConverter())();
}

@DataClassName('DebtPaymentRow')
@TableIndex(name: 'debt_payments_sale_id', columns: {#saleId})
class DebtPayments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get saleId => integer().references(Sales, #id)();
  IntColumn get amount => integer()
      .map(const MoneyConverter())
      .check(amount.isBiggerThanValue(0))();
  IntColumn get date => integer().map(const CalendarDateConverter())();
  IntColumn get createdAt => integer().map(const UtcMillisConverter())();
}

@DataClassName('SaleReturnRow')
@TableIndex(name: 'sale_returns_sale_id', columns: {#saleId})
@TableIndex(name: 'sale_returns_date', columns: {#date})
class SaleReturns extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get saleId => integer().references(Sales, #id)();
  IntColumn get quantity => integer().check(quantity.isBiggerThanValue(0))();
  IntColumn get date => integer().map(const CalendarDateConverter())();
  TextColumn get note => text().nullable()();
  IntColumn get createdAt => integer().map(const UtcMillisConverter())();
}

@DataClassName('StockAdjustmentRow')
@TableIndex(name: 'stock_adjustments_product_id', columns: {#productId})
@TableIndex(name: 'stock_adjustments_date', columns: {#date})
class StockAdjustments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId => integer().references(Products, #id)();
  IntColumn get quantityDelta =>
      integer().check(quantityDelta.equals(0).not())();
  TextColumn get reason => textEnum<AdjustmentReason>().check(
    reason.isIn(AdjustmentReason.values.map((v) => v.name)),
  )();
  IntColumn get date => integer().map(const CalendarDateConverter())();
  TextColumn get note => text().nullable()();
  IntColumn get createdAt => integer().map(const UtcMillisConverter())();
}

@DataClassName('ExpenseCategoryRow')
class ExpenseCategories extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Set for the seeded defaults; their name is localized at display time
  /// until the user renames them ([customName]).
  TextColumn get systemKey => textEnum<ExpenseCategoryKey>()
      .nullable()
      .unique()
      .check(systemKey.isIn(ExpenseCategoryKey.values.map((v) => v.name)))();
  TextColumn get customName => text().nullable()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  @override
  List<String> get customConstraints => [
    'CHECK (system_key IS NOT NULL OR custom_name IS NOT NULL)',
  ];
}

@DataClassName('ExpenseRow')
@TableIndex(name: 'expenses_date', columns: {#date})
class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get amount => integer()
      .map(const MoneyConverter())
      .check(amount.isBiggerThanValue(0))();
  IntColumn get categoryId => integer().references(ExpenseCategories, #id)();
  IntColumn get date => integer().map(const CalendarDateConverter())();
  TextColumn get note => text().nullable()();
  IntColumn get createdAt => integer().map(const UtcMillisConverter())();
  IntColumn get updatedAt => integer().map(const UtcMillisConverter())();
}

/// Exactly one row (`id = 1`), created with the database.
@DataClassName('AppSettingsRow')
class AppSettingsTable extends Table {
  @override
  String get tableName => 'app_settings';

  IntColumn get id =>
      integer().withDefault(const Constant(1)).check(id.equals(1))();
  TextColumn get currencyCode => text()();
  TextColumn get currencySymbol => text()();

  /// `uz` / `ru`; null = the default, Uzbek (spec §11).
  TextColumn get languageCode => text().nullable()();
  IntColumn get lastBackupAt =>
      integer().map(const UtcMillisConverter()).nullable()();
  IntColumn get reopenedMonth =>
      integer().map(const YearMonthConverter()).nullable()();
  BoolColumn get remindersEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get onboardingDone =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
