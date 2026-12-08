import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/data/backup/backup_format.dart';
import 'package:sotuv_daftari/data/backup/backup_store.dart';
import 'package:sotuv_daftari/domain/entities/book.dart';
import 'package:sotuv_daftari/domain/entities/currency.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/product.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';
import 'package:sotuv_daftari/domain/ledger/ledger.dart';
import 'package:sotuv_daftari/domain/reports/debts.dart';
import 'package:sotuv_daftari/domain/reports/month_summary.dart';

import '../db_test_utils.dart';
import 'backup_format_test.dart' show expectSameBook;

/// A shop with every kind of record, written through the repositories.
Future<void> seedShop(Repos r) async {
  r.clock.time = DateTime(2026, 11, 4, 9);
  final daftar = await r.product('Daftar');
  final ruchka = (await r.products.create(
    const ProductDraft(name: 'Ruchka', sku: 'R-1', minStock: 3),
  )).id;
  await r.purchases.add(
    PurchaseDraft(
      productId: daftar,
      quantity: 10,
      unitPrice: m(10000),
      date: d(2026, 11, 2),
      isOpeningStock: true,
    ),
  );
  await r.purchases.add(
    PurchaseDraft(
      productId: ruchka,
      quantity: 9,
      unitPrice: m(1000),
      date: d(2026, 11, 3),
      supplier: 'Chorsu',
      note: 'Birinchi partiya',
    ),
  );
  await r.sell(daftar, 2, m(15000), d(2026, 11, 4));
  r.clock.time = DateTime(2026, 12, 4, 9);
  final owed = await r.sales.add(
    SaleDraft(
      productId: ruchka,
      quantity: 4,
      unitPrice: m(2500),
      date: d(2026, 12, 1),
      paymentStatus: PaymentStatus.owed,
      customerName: 'Ali aka',
      dueDate: d(2026, 12, 20),
      channel: 'Telegram',
    ),
    paidNow: m(3000),
  );
  await r.returns.add(
    SaleReturnDraft(saleId: owed.id, quantity: 1, date: d(2026, 12, 2)),
  );
  await r.adjustments.add(
    StockAdjustmentDraft(
      productId: daftar,
      quantityDelta: -1,
      reason: AdjustmentReason.damaged,
      date: d(2026, 12, 3),
      note: 'Yirtilgan',
    ),
  );
  final categories = (await r.books.loadBook()).expenseCategories;
  await r.expenses.add(
    ExpenseDraft(
      amount: m(7000),
      categoryId: categories.first.id,
      date: d(2026, 12, 4),
      note: 'Taksi',
    ),
  );
  r.clock.time = DateTime(2026, 12, 7, 10);
  await r.settings.reopenMonth(YearMonth(2026, 11));
}

Future<Backup> backupOf(Repos r, {DateTime? at}) async {
  final current = await DriftBackupStore(r.db, r.books, r.settings).read();
  return Backup(
    kind: BackupKind.backup,
    appVersion: '1.0.0+1',
    exportedAt: at ?? DateTime.utc(2026, 12, 7, 5),
    settings: current.settings,
    book: current.book,
  );
}

/// Every number the app shows for a book (stock, profit, debts).
(MonthSummary, MonthSummary, List<DebtStatus>) numbers(Book book) {
  final ledger = Ledger.compute(
    purchases: book.purchases,
    sales: book.sales,
    returns: book.returns,
    adjustments: book.adjustments,
  );
  MonthSummary month(YearMonth m) => summarizeMonth(
    month: m,
    today: d(2026, 12, 7),
    ledger: ledger,
    sales: book.sales,
    purchases: book.purchases,
    returns: book.returns,
    adjustments: book.adjustments,
    expenses: book.expenses,
  );
  return (
    month(YearMonth(2026, 11)),
    month(YearMonth(2026, 12)),
    computeDebts(
      sales: book.sales,
      today: d(2026, 12, 7),
      returns: book.returns,
      payments: book.payments,
    ),
  );
}

void main() {
  late Repos source;
  late Repos target;

  setUp(() {
    source = Repos.fresh();
    target = Repos.fresh();
  });

  tearDown(() async {
    await source.close();
    await target.close();
  });

  test('export → file → restore on another phone: the same book, numbers '
      'and settings', () async {
    await seedShop(source);
    await source.settings.setCurrency(AppCurrency.fromCode('USD')!, r'$');
    final original = await backupOf(source);
    final file = encodeBackup(original);

    // The other phone has its own data, which is replaced as a whole.
    await target.product('Eski mahsulot');
    final store = DriftBackupStore(target.db, target.books, target.settings);
    await store.replace(decodeBackup(file));

    final restored = await store.read();
    expectSameBook(restored.book, original.book);
    final (nov, dec, debts) = numbers(restored.book);
    final (nov0, dec0, debts0) = numbers(original.book);
    expect((nov, dec), (nov0, dec0));
    expect(debts, debts0);
    // 7 500 sales (net of the return) − 3 000 cost − 10 000 damaged.
    expect(dec.profit, m(-5500));
    final s = restored.settings;
    expect((s.currencyCode, s.currencySymbol), ('USD', r'$'));
    expect(s.reopenedMonth, YearMonth(2026, 11));
    expect(s.remindersEnabled, isTrue);
    expect(s.onboardingDone, isTrue);
    // The file itself is the latest backup.
    expect(s.lastBackupAt, DateTime.utc(2026, 12, 7, 5));
  });

  test('restored ids are kept; new records get new ids; names stay '
      'unique', () async {
    await seedShop(source);
    final original = await backupOf(source);
    final store = DriftBackupStore(target.db, target.books, target.settings);
    await store.replace(original);

    final book = await target.books.loadBook();
    expect(book.sales.map((s) => s.id), original.book.sales.map((s) => s.id));
    final ruchka = book.products.firstWhere((p) => p.name == 'Ruchka');
    final sale = await target.sell(ruchka.id, 1, m(2500), d(2026, 12, 7));
    expect(book.sales.map((s) => s.id), isNot(contains(sale.id)));
    // The name key was rebuilt: a duplicate name is still refused.
    expect(
      () => target.products.create(const ProductDraft(name: 'RUCHKA')),
      throwsA(anything),
    );
    // The restored book works with the normal rules (a return capped by
    // what's left of the sale).
    final owed = book.sales.firstWhere((s) => s.isOwed);
    expect(
      () => target.returns.add(
        SaleReturnDraft(saleId: owed.id, quantity: 4, date: d(2026, 12, 7)),
      ),
      throwsA(anything),
    );
  });

  test('a safety copy keeps the phone\'s own "last backup"', () async {
    await seedShop(source);
    await source.settings.markBackedUp(DateTime.utc(2026, 11, 30));
    final current = await backupOf(source);
    final copy = Backup(
      kind: BackupKind.safetyCopy,
      appVersion: current.appVersion,
      exportedAt: DateTime.utc(2026, 12, 7, 9),
      settings: current.settings,
      book: current.book,
    );
    final store = DriftBackupStore(target.db, target.books, target.settings);
    await store.replace(decodeBackup(encodeBackup(copy)));
    expect(
      (await target.settings.load()).lastBackupAt,
      DateTime.utc(2026, 11, 30),
    );
  });

  test('restoring an empty book leaves the seeded categories of the file '
      'and nothing else', () async {
    await seedShop(target);
    final empty = await backupOf(source); // a fresh install's book
    final store = DriftBackupStore(target.db, target.books, target.settings);
    await store.replace(empty);
    final book = await target.books.loadBook();
    expect(book.products, isEmpty);
    expect(book.recordCount, 0);
    expect(book.expenseCategories, empty.book.expenseCategories);
    expect((await target.settings.load()).reopenedMonth, isNull);
  });

  test('a failing restore changes nothing (one transaction)', () async {
    await seedShop(target);
    final store = DriftBackupStore(target.db, target.books, target.settings);
    final before = await store.read();

    // Two products with the same name: the database's unique index refuses
    // the second one halfway through the inserts.
    final good = await backupOf(target);
    final broken = Backup(
      kind: BackupKind.backup,
      appVersion: '',
      exportedAt: DateTime.utc(2026, 12, 8),
      settings: good.settings,
      book: good.book.copyWith(
        products: [
          ...good.book.products,
          Product(id: 99, name: 'daftar', createdAt: DateTime.utc(2026)),
        ],
      ),
    );
    await expectLater(store.replace(broken), throwsA(anything));

    final after = await store.read();
    expectSameBook(after.book, before.book);
    expect(after.settings, before.settings);
  });
}
