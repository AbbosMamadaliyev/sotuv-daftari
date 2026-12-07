import 'package:drift/drift.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/data/db/converters.dart';
import 'package:sotuv_daftari/data/db/tables.dart';
import 'package:sotuv_daftari/domain/entities/currency.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';

part 'app_database.g.dart';

/// Thrown when the database file was written by a newer app version (e.g. a
/// platform backup restored onto an older install). Never opened, never
/// touched.
final class DatabaseTooNewException implements Exception {
  const DatabaseTooNewException(this.fileVersion, this.appVersion);

  final int fileVersion;
  final int appVersion;

  @override
  String toString() =>
      'DatabaseTooNewException: file schema v$fileVersion > app v$appVersion';
}

@DriftDatabase(
  tables: [
    Products,
    Purchases,
    Sales,
    DebtPayments,
    SaleReturns,
    StockAdjustments,
    ExpenseCategories,
    Expenses,
    AppSettingsTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Bump together with `dart run drift_dev make-migrations` (PLAN.md §10).
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await seedDefaults();
    },
    onUpgrade: (m, from, to) async {
      // Drift stores the new version only after this succeeds, so a newer
      // file stays untouched.
      if (from > to) throw DatabaseTooNewException(from, to);
      // Step-by-step migrations (generated `app_database.steps.dart`) start
      // with schema v2.
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Rows every database starts with: the settings row and the default
  /// expense categories (spec §3).
  Future<void> seedDefaults() async {
    await into(appSettingsTable).insert(
      AppSettingsTableCompanion.insert(
        currencyCode: AppCurrency.fallback.code,
        currencySymbol: AppCurrency.fallback.defaultSymbol('uz'),
      ),
    );
    await batch((b) {
      b.insertAll(expenseCategories, [
        for (final key in ExpenseCategoryKey.values)
          ExpenseCategoriesCompanion.insert(systemKey: Value(key)),
      ]);
    });
  }

  /// Every table, for whole-database reads and change notifications.
  List<TableInfo<Table, Object?>> get bookTables => [
    products,
    purchases,
    sales,
    debtPayments,
    saleReturns,
    stockAdjustments,
    expenseCategories,
    expenses,
  ];
}
