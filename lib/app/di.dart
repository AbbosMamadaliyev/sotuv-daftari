import 'package:get_it/get_it.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/data/db/app_database.dart';
import 'package:sotuv_daftari/data/db/open_database.dart';
import 'package:sotuv_daftari/data/platform/local_notification_scheduler.dart';
import 'package:sotuv_daftari/data/platform/reminder_scheduler.dart';
import 'package:sotuv_daftari/data/repositories/drift_book_repository.dart';
import 'package:sotuv_daftari/data/repositories/drift_expense_repository.dart';
import 'package:sotuv_daftari/data/repositories/drift_product_repository.dart';
import 'package:sotuv_daftari/data/repositories/drift_record_repositories.dart';
import 'package:sotuv_daftari/data/repositories/drift_settings_repository.dart';
import 'package:sotuv_daftari/domain/repositories/book_repository.dart';
import 'package:sotuv_daftari/domain/repositories/expense_repository.dart';
import 'package:sotuv_daftari/domain/repositories/product_repository.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';

/// Service locator. Only `bootstrap()` and the app root read from it; widgets
/// receive dependencies through providers, never from `getIt` directly.
final GetIt getIt = GetIt.instance;

/// Registers everything. Tests pass an in-memory [database], a fixed
/// [clock] and a fake [reminders] scheduler.
void configureDependencies({
  AppDatabase? database,
  Clock? clock,
  ReminderScheduler? reminders,
}) {
  final db = database ?? openAppDatabase();
  final time = clock ?? const SystemClock();
  getIt
    ..registerSingleton<Clock>(time)
    ..registerSingleton<ReminderScheduler>(
      reminders ?? LocalNotificationScheduler(),
    )
    ..registerSingleton<AppDatabase>(db, dispose: (db) => db.close())
    ..registerLazySingleton<BookRepository>(
      () => DriftBookRepository(db),
      dispose: (books) => (books as DriftBookRepository).dispose(),
    )
    ..registerLazySingleton<SettingsRepository>(
      () => DriftSettingsRepository(db, time),
    )
    ..registerLazySingleton<ProductRepository>(
      () => DriftProductRepository(db, time),
    )
    ..registerLazySingleton<PurchaseRepository>(
      () => DriftPurchaseRepository(db, time),
    )
    ..registerLazySingleton<SaleRepository>(() => DriftSaleRepository(db, time))
    ..registerLazySingleton<SaleReturnRepository>(
      () => DriftSaleReturnRepository(db, time),
    )
    ..registerLazySingleton<StockAdjustmentRepository>(
      () => DriftStockAdjustmentRepository(db, time),
    )
    ..registerLazySingleton<DebtPaymentRepository>(
      () => DriftDebtPaymentRepository(db, time),
    )
    ..registerLazySingleton<ExpenseRepository>(
      () => DriftExpenseRepository(db, time),
    );
}
