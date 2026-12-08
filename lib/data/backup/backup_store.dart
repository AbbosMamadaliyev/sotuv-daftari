import 'package:drift/drift.dart';
import 'package:sotuv_daftari/core/text/name_key.dart';
import 'package:sotuv_daftari/data/backup/backup_format.dart';
import 'package:sotuv_daftari/data/db/app_database.dart';
import 'package:sotuv_daftari/domain/entities/app_settings.dart';
import 'package:sotuv_daftari/domain/entities/book.dart';
import 'package:sotuv_daftari/domain/repositories/book_repository.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';

/// The whole book and its settings, read in one transaction.
typedef BookWithSettings = ({Book book, AppSettings settings});

/// Whole-database reads and writes for backup and restore (spec §10).
final class DriftBackupStore {
  DriftBackupStore(this._db, this._books, this._settings);

  final AppDatabase _db;
  final BookRepository _books;
  final SettingsRepository _settings;

  /// Everything, as one consistent snapshot.
  Future<BookWithSettings> read() => _db.transaction(() async {
    final book = await _books.loadBook();
    final settings = await _settings.load();
    return (book: book, settings: settings);
  });

  /// Replaces every record, product, category and setting with [backup]'s,
  /// keeping their ids, in **one transaction**: if anything fails (a
  /// constraint, the disk) nothing changes. "Last backup" becomes
  /// [Backup.lastBackupAfterRestore]; the book counts as set up.
  Future<void> replace(Backup backup) => _db.transaction(() async {
    final db = _db;
    // Children first: foreign keys have no cascades (PLAN.md §5).
    for (final TableInfo<Table, Object?> table in [
      db.debtPayments,
      db.saleReturns,
      db.stockAdjustments,
      db.expenses,
      db.sales,
      db.purchases,
      db.products,
      db.expenseCategories,
    ]) {
      await db.delete(table).go();
    }
    final book = backup.book;
    await db.batch((b) {
      b
        ..insertAll(db.products, [
          for (final p in book.products)
            ProductsCompanion.insert(
              id: Value(p.id),
              name: p.name,
              nameKey: nameKey(p.name),
              sku: Value(p.sku),
              minStock: Value(p.minStock),
              isArchived: Value(p.isArchived),
              createdAt: p.createdAt,
            ),
        ])
        ..insertAll(db.expenseCategories, [
          for (final c in book.expenseCategories)
            ExpenseCategoriesCompanion.insert(
              id: Value(c.id),
              systemKey: Value(c.systemKey),
              customName: Value(c.customName),
              isArchived: Value(c.isArchived),
            ),
        ])
        ..insertAll(db.purchases, [
          for (final r in book.purchases)
            PurchasesCompanion.insert(
              id: Value(r.id),
              productId: r.productId,
              quantity: r.quantity,
              unitPrice: r.unitPrice,
              date: r.date,
              note: Value(r.note),
              supplier: Value(r.supplier),
              isOpeningStock: Value(r.isOpeningStock),
              createdAt: r.createdAt,
              updatedAt: r.updatedAt,
            ),
        ])
        ..insertAll(db.sales, [
          for (final r in book.sales)
            SalesCompanion.insert(
              id: Value(r.id),
              productId: r.productId,
              quantity: r.quantity,
              unitPrice: r.unitPrice,
              date: r.date,
              paymentStatus: r.paymentStatus,
              channel: Value(r.channel),
              customerName: Value(r.customerName),
              dueDate: Value(r.dueDate),
              note: Value(r.note),
              createdAt: r.createdAt,
              updatedAt: r.updatedAt,
            ),
        ])
        ..insertAll(db.debtPayments, [
          for (final r in book.payments)
            DebtPaymentsCompanion.insert(
              id: Value(r.id),
              saleId: r.saleId,
              amount: r.amount,
              date: r.date,
              createdAt: r.createdAt,
            ),
        ])
        ..insertAll(db.saleReturns, [
          for (final r in book.returns)
            SaleReturnsCompanion.insert(
              id: Value(r.id),
              saleId: r.saleId,
              quantity: r.quantity,
              date: r.date,
              note: Value(r.note),
              createdAt: r.createdAt,
            ),
        ])
        ..insertAll(db.stockAdjustments, [
          for (final r in book.adjustments)
            StockAdjustmentsCompanion.insert(
              id: Value(r.id),
              productId: r.productId,
              quantityDelta: r.quantityDelta,
              reason: r.reason,
              date: r.date,
              note: Value(r.note),
              createdAt: r.createdAt,
            ),
        ])
        ..insertAll(db.expenses, [
          for (final r in book.expenses)
            ExpensesCompanion.insert(
              id: Value(r.id),
              amount: r.amount,
              categoryId: r.categoryId,
              date: r.date,
              note: Value(r.note),
              createdAt: r.createdAt,
              updatedAt: r.updatedAt,
            ),
        ]);
    });
    final s = backup.settings;
    final updated = await db
        .update(db.appSettingsTable)
        .write(
          AppSettingsTableCompanion(
            currencyCode: Value(s.currencyCode),
            currencySymbol: Value(s.currencySymbol),
            languageCode: Value(s.languageCode),
            lastBackupAt: Value(backup.lastBackupAfterRestore?.toUtc()),
            reopenedMonth: Value(s.reopenedMonth),
            remindersEnabled: Value(s.remindersEnabled),
            onboardingDone: const Value(true),
          ),
        );
    // The settings row always exists; if it somehow didn't, roll back.
    if (updated != 1) throw StateError('settings row missing');
  });
}
