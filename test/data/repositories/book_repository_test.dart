import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/data/db/dev/synthetic_data.dart';
import 'package:sotuv_daftari/data/db/open_database.dart';
import 'package:sotuv_daftari/domain/entities/book.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';
import 'package:sotuv_daftari/domain/ledger/ledger.dart';
import 'package:sotuv_daftari/domain/reports/debts.dart';
import 'package:sotuv_daftari/domain/reports/month_summary.dart';

import '../db_test_utils.dart';

Ledger ledgerOf(Book book) => Ledger.compute(
  purchases: book.purchases,
  sales: book.sales,
  returns: book.returns,
  adjustments: book.adjustments,
);

void main() {
  late Repos r;

  setUp(() => r = Repos.fresh());
  tearDown(() => r.close());

  test('a new book has only the default categories', () async {
    final book = await r.books.loadBook();
    expect(book.products, isEmpty);
    expect(book.recordCount, 0);
    expect(book.expenseCategories, hasLength(6));
    expect(() => book.products.add(book.products.first), throwsA(anything));
    expect(book.expenseCategories.clear, throwsUnsupportedError);
  });

  test('watchBook emits on listen and after every write', () async {
    // Open first, like the app does at startup (the seed rows of a new
    // database would otherwise trigger one more snapshot).
    await r.db.ensureOpen();
    final books = StreamIterator(r.books.watchBook());
    expect(await books.moveNext(), isTrue);
    expect(books.current.products, isEmpty);

    final id = await r.product('Item');
    expect(await books.moveNext(), isTrue);
    expect(books.current.products.single.id, id);

    await r.sell(id, 1, m(10), d(2026, 12, 7));
    expect(await books.moveNext(), isTrue);
    expect(books.current.sales, hasLength(1));
    await books.cancel();
  });

  test('a burst of writes ends with a book that has all of them', () async {
    final id = await r.product('Item');
    final seen = <Book>[];
    final done = Completer<void>();
    final sub = r.books.watchBook().listen((book) {
      seen.add(book);
      if (book.sales.length == 20 && !done.isCompleted) done.complete();
    });
    await Future.wait([
      for (var i = 0; i < 20; i++) r.sell(id, 1, m(10), d(2026, 12, 7)),
    ]);
    await done.future.timeout(const Duration(seconds: 5));
    await sub.cancel();
    expect(seen.last.sales, hasLength(20));
    // Coalesced: fewer snapshots than writes (+1 initial).
    expect(seen.length, lessThanOrEqualTo(21));
  });

  group('shared live snapshot', () {
    setUp(() => r.db.ensureOpen());

    test('only changed tables are re-read; the rest are shared', () async {
      final id = await r.product('Item');
      final books = StreamIterator(r.books.watchBook());
      await books.moveNext();
      final before = books.current;
      await r.sell(id, 1, m(10), d(2026, 12, 7));
      await books.moveNext();
      final after = books.current;
      expect(after.sales, hasLength(1));
      expect(identical(after.products, before.products), isTrue);
      expect(identical(after.purchases, before.purchases), isTrue);
      expect(identical(after.sales, before.sales), isFalse);
      await books.cancel();
    });

    test('listeners share one pipeline; a late one gets the latest', () async {
      final first = StreamIterator(r.books.watchBook());
      await first.moveNext();
      await r.product('Item');
      await first.moveNext();
      final late = StreamIterator(r.books.watchBook());
      expect(await late.moveNext(), isTrue);
      expect(identical(late.current, first.current), isTrue);
      await first.cancel();
      await late.cancel();
    });

    test('after every listener left, a new one starts fresh', () async {
      final first = StreamIterator(r.books.watchBook());
      await first.moveNext();
      await first.cancel();
      await r.product('Made while nobody listened');
      final again = StreamIterator(r.books.watchBook());
      await again.moveNext();
      expect(again.current.products.single.name, 'Made while nobody listened');
      await again.cancel();
    });

    test('a published book never splits one commit', () async {
      final id = await r.product('Item');
      final seen = <Book>[];
      final sub = r.books.watchBook().listen(seen.add);
      final writes = <Future<void>>[];
      for (var i = 0; i < 15; i++) {
        final sale = await r.sell(
          id,
          2,
          m(10),
          d(2026, 12, 7),
          owedBy: 'A',
          paidNow: m(5),
        );
        await r.returns.add(
          SaleReturnDraft(saleId: sale.id, quantity: 1, date: d(2026, 12, 7)),
        );
        // Deleting touches sales, returns and payments in one commit, while
        // other writes keep landing.
        writes
          ..add(r.sales.delete(sale.id))
          ..add(r.product('Other $i'))
          ..add(r.sell(id, 1, m(10), d(2026, 12, 7)));
      }
      await Future.wait(writes);
      await pumpEventQueue(times: 50);
      await sub.cancel();
      expect(seen, isNotEmpty);
      for (final book in seen) {
        final saleIds = {for (final s in book.sales) s.id};
        expect(book.returns.every((x) => saleIds.contains(x.saleId)), isTrue);
        expect(book.payments.every((x) => saleIds.contains(x.saleId)), isTrue);
      }
      final last = seen.last;
      expect(last.returns, isEmpty);
      expect(last.payments, isEmpty);
      expect(last.products, hasLength(16));
    });

    test('dispose ends live streams', () async {
      final done = Completer<void>();
      r.books.watchBook().listen((_) {}, onDone: done.complete);
      await r.books.dispose();
      await done.future.timeout(const Duration(seconds: 2));
    });
  });

  test('a rejected write changes nothing', () async {
    final id = await r.product('Item');
    final before = await r.books.loadBook();
    await expectLater(
      r.sell(id, 1, m(10), d(2026, 12, 7), owedBy: 'A', paidNow: m(11)),
      throwsA(anything),
    );
    final after = await r.books.loadBook();
    expect(after.sales, before.sales);
    expect(after.payments, before.payments);
  });

  test('end to end: records → book → ledger → month summary', () async {
    final shirt = await r.product('Shirt');
    final cap = await r.product('Cap');
    await r.purchases.add(
      PurchaseDraft(
        productId: shirt,
        quantity: 10,
        unitPrice: m(100),
        date: d(2026, 12, 1),
        isOpeningStock: true,
      ),
    );
    await r.purchases.add(
      PurchaseDraft(
        productId: shirt,
        quantity: 10,
        unitPrice: m(120),
        date: d(2026, 12, 2),
      ),
    );
    await r.purchases.add(
      PurchaseDraft(
        productId: cap,
        quantity: 3,
        unitPrice: const Money(1000000),
        date: d(2026, 12, 2),
      ),
    );
    final sale = await r.sell(shirt, 4, m(200), d(2026, 12, 3), owedBy: 'Ali');
    await r.payments.add(saleId: sale.id, amount: m(300), date: d(2026, 12, 4));
    await r.returns.add(
      SaleReturnDraft(saleId: sale.id, quantity: 1, date: d(2026, 12, 5)),
    );
    await r.sell(cap, 3, const Money(1500000), d(2026, 12, 5));
    await r.adjustments.add(
      StockAdjustmentDraft(
        productId: shirt,
        quantityDelta: -1,
        reason: AdjustmentReason.damaged,
        date: d(2026, 12, 6),
      ),
    );
    await r.expenses.add(
      ExpenseDraft(amount: m(50), categoryId: 1, date: d(2026, 12, 6)),
    );

    final book = await r.books.loadBook();
    final ledger = ledgerOf(book);
    final summary = summarizeMonth(
      month: YearMonth(2026, 12),
      today: d(2026, 12, 7),
      ledger: ledger,
      sales: book.sales,
      purchases: book.purchases,
      returns: book.returns,
      adjustments: book.adjustments,
      expenses: book.expenses,
    );
    // Shirt avg = (10×100 + 10×120) / 20 = 110. Sold 4 → cost 440; 1
    // returned → 110 back. Cap: 3 × 10 000 = cost 30 000.
    expect(summary.sales, m(600) + m(45000));
    expect(summary.returns, m(200));
    expect(summary.costOfSold, m(330) + m(30000));
    expect(summary.netLosses, m(110));
    expect(summary.profit, m(45600) - m(30330) - m(110));
    expect(summary.expenses, m(50));
    expect(summary.bought, m(1200) + m(30000)); // opening stock excluded
    // Shirt: 20 − 4 + 1 − 1 = 16 left at 110.
    expect(summary.stockLeft.quantity, 16);
    expect(summary.stockLeft.value, m(1760));
    expect(summary.needsReviewCount, 0);

    final debts = computeDebts(
      sales: book.sales,
      today: d(2026, 12, 7),
      returns: book.returns,
      payments: book.payments,
    );
    // Debt: (4 − 1) × 200 = 600, paid 300.
    expect(totalOutstanding(debts), m(300));
  });

  test('synthetic data satisfies every constraint and computes', () async {
    await seedSyntheticData(r.db, records: 3000, today: d(2026, 12, 7));
    final book = await r.books.loadBook();
    expect(book.recordCount, greaterThan(2900));
    expect(book.products, hasLength(300));
    // Every kind of record is there, roughly in the documented mix.
    expect(book.purchases.length, inInclusiveRange(700, 1100));
    expect(book.sales.length, inInclusiveRange(1500, 2100));
    expect(book.sales.where((s) => s.isOwed), isNotEmpty);
    for (final records in [
      book.returns,
      book.adjustments,
      book.payments,
      book.expenses,
    ]) {
      expect(records, isNotEmpty);
    }
    final ledger = ledgerOf(book);
    expect(ledger.totalStock().quantity, greaterThan(0));
  });
}
