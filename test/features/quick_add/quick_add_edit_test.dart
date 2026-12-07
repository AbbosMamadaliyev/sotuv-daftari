import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/domain/catalog/catalog_index.dart';
import 'package:sotuv_daftari/domain/entities/currency.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/purchase.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';
import 'package:sotuv_daftari/features/quick_add/presentation/quick_add_cubit.dart';
import 'package:sotuv_daftari/features/quick_add/presentation/quick_add_state.dart';
import 'package:sotuv_daftari/features/records/presentation/record_actions.dart';

import '../../data/db_test_utils.dart';

void main() {
  late Repos repos;
  late BookCubit book;
  late int cup;
  late int pen;
  final cubits = <QuickAddCubit>[];

  Future<BookData> until(bool Function(BookData data) test) async {
    final current = book.state.data;
    if (current != null && test(current)) return current;
    final state = await book.stream
        .firstWhere((s) => s.data != null && test(s.data!))
        .timeout(const Duration(seconds: 5));
    return state.data!;
  }

  /// Waits for the book to contain the latest commit.
  Future<BookData> synced() async {
    final count = (await repos.books.loadBook()).recordCount;
    return until((d) => d.book.recordCount == count);
  }

  QuickAddCubit edit(EditTarget target) {
    final cubit = QuickAddCubit(
      book: book,
      products: repos.products,
      sales: repos.sales,
      purchases: repos.purchases,
      clock: repos.clock,
      editing: target,
    );
    cubits.add(cubit);
    return cubit;
  }

  RecordActions actions() => RecordActions(
    sales: repos.sales,
    purchases: repos.purchases,
    returns: repos.returns,
    adjustments: repos.adjustments,
    payments: repos.payments,
    expenses: repos.expenses,
  );

  setUp(() async {
    repos = Repos.fresh();
    book = BookCubit(books: repos.books, settings: repos.settings);
    cup = await repos.product('Cup');
    pen = await repos.product('Pen');
    await repos.purchases.add(
      PurchaseDraft(
        productId: cup,
        quantity: 10,
        unitPrice: m(10000),
        date: d(2026, 12, 1),
      ),
    );
    await until((d) => d.catalog.product(pen) != null);
  });

  tearDown(() async {
    for (final c in cubits) {
      await c.close();
    }
    cubits.clear();
    await book.close();
    await repos.books.dispose();
    await repos.close();
  });

  Future<Sale> owedSale() async {
    final sale = await repos.sales.add(
      SaleDraft(
        productId: cup,
        quantity: 3,
        unitPrice: m(15000),
        date: d(2026, 12, 2),
        paymentStatus: PaymentStatus.owed,
        customerName: 'Ali',
        dueDate: d(2026, 12, 20),
        channel: 'Instagram',
        note: 'blue',
      ),
      paidNow: m(5000),
    );
    await synced();
    return sale;
  }

  group('a sale', () {
    test('starts with its values; type stays; "More" is open', () async {
      final sale = await owedSale();
      final cubit = edit(EditSale(sale));
      final s = cubit.state;
      expect(cubit.isEditing, isTrue);
      expect(s.kind, EntryKind.sold);
      expect(s.productId, cup);
      expect(s.productName, 'Cup');
      expect(s.quantity, 3);
      expect(s.price, '15 000');
      expect(s.priceEdited, isTrue);
      expect(s.date, d(2026, 12, 2));
      expect(s.owed, isTrue);
      expect(s.customer, 'Ali');
      expect(s.dueDate, d(2026, 12, 20));
      expect(s.channel, 'Instagram');
      expect(s.note, 'blue');
      expect(s.moreOpen, isTrue);
      expect(s.paidNow, isEmpty);

      cubit.setKind(EntryKind.bought);
      expect(cubit.state.kind, EntryKind.sold);
      // Picking another product never replaces the record's price.
      cubit.pickProduct(book.state.data!.catalog.product(pen)!);
      expect(cubit.state.price, '15 000');
      // A date set to today stays a date (an edit never floats with "today").
      cubit.setDate(d(2026, 12, 7));
      expect(cubit.state.date, d(2026, 12, 7));
    });

    test('a plain sale opens with "More" closed', () async {
      final sale = await repos.sell(cup, 1, m(15000), d(2026, 12, 3));
      await synced();
      expect(edit(EditSale(sale)).state.moreOpen, isFalse);
    });

    test('save updates it in place; Undo puts the old values back', () async {
      final sale = await owedSale();
      final cubit = edit(EditSale(sale))
        ..setQuantity(2)
        ..typePrice('16 000')
        ..setOwed(owed: false);
      final saved = (await cubit.save())! as SavedSale;
      expect(saved.previous, sale);
      expect(saved.sale.id, sale.id);
      expect(saved.sale.createdAt, sale.createdAt);

      var stored = (await repos.books.loadBook()).sales.single;
      expect(stored.quantity, 2);
      expect(stored.unitPrice, m(16000));
      expect(stored.isOwed, isFalse);
      expect(stored.customerName, isNull);
      expect(stored.dueDate, isNull);
      // Switching to paid keeps the payment (spec §4.7.13).
      expect((await repos.books.loadBook()).payments, hasLength(1));

      expect(await cubit.undo(saved), UndoResult.undone);
      stored = (await repos.books.loadBook()).sales.single;
      expect(stored.quantity, 3);
      expect(stored.unitPrice, m(15000));
      expect(stored.isOwed, isTrue);
      expect(stored.customerName, 'Ali');
      expect(stored.dueDate, d(2026, 12, 20));
      expect(stored.channel, 'Instagram');
      expect(stored.note, 'blue');
    });

    test('undo of an edit fails safely when the record changed', () async {
      final sale = await owedSale();
      final cubit = edit(EditSale(sale))..setQuantity(1);
      final saved = (await cubit.save())!;
      // Deleted elsewhere in between.
      await repos.sales.delete(sale.id);
      expect(await cubit.undo(saved), UndoResult.failed);
      expect((await repos.books.loadBook()).sales, isEmpty);
    });

    test('undo of an edit is refused once its month closed', () async {
      repos.clock.time = DateTime(2026, 12, 7, 10);
      final sale = await repos.sell(cup, 1, m(15000), d(2026, 12, 3));
      await synced();
      final cubit = edit(EditSale(sale))..setQuantity(2);
      final saved = (await cubit.save())!;
      repos.clock.time = DateTime(2027, 1, 6, 0, 1);
      expect(await cubit.undo(saved), UndoResult.monthClosed);
      expect((await repos.books.loadBook()).sales.single.quantity, 2);
    });

    test('returns and payments limit quantity and date', () async {
      final sale = await owedSale(); // paid 5 000 on 2 Dec
      await repos.returns.add(
        SaleReturnDraft(saleId: sale.id, quantity: 2, date: d(2026, 12, 4)),
      );
      await synced();
      var cubit = edit(EditSale(sale));
      expect(cubit.minQuantity, 2);
      // The payment on the sale date is the earliest linked record.
      expect(cubit.latestDate, d(2026, 12, 2));
      expect(cubit.isSelectableDate(d(2026, 12, 2)), isTrue);
      expect(cubit.isSelectableDate(d(2026, 12, 3)), isFalse);

      // Without the payment the return date limits it.
      final payments = (await repos.books.loadBook()).payments;
      await repos.payments.delete([payments.single.id]);
      await synced();
      cubit = edit(EditSale(sale));
      expect(cubit.latestDate, d(2026, 12, 4));
      expect(cubit.isSelectableDate(d(2026, 12, 5)), isFalse);

      // The database refuses what the form prevents (stale data).
      cubit.setDate(d(2026, 12, 6));
      expect(await cubit.save(), isNull);
      expect(cubit.state.rejection, WriteRejection.saleAfterLinkedRecord);
      cubit
        ..setDate(d(2026, 12, 2))
        ..setQuantity(1);
      expect(cubit.state.quantity, 1);
      expect(await cubit.save(), isNull);
      expect(cubit.state.rejection, WriteRejection.saleBelowReturned);
    });

    test("the sale's own pieces count as stock for the warning", () async {
      final sale = await repos.sell(cup, 4, m(15000), d(2026, 12, 3));
      await synced();
      final cubit = edit(EditSale(sale));
      // 10 bought − 4 sold = 6 left, but this sale's 4 are available to it.
      expect(cubit.stockFor(cup, d(2026, 12, 3)), 10);
      // Moved before its own date: its pieces weren't out yet anyway.
      expect(cubit.stockFor(cup, d(2026, 12, 2)), 10);
      expect(cubit.stockFor(pen, d(2026, 12, 3)), 0);
    });

    test('delete takes its payments and returns; one Undo restores', () async {
      final sale = await owedSale();
      await repos.returns.add(
        SaleReturnDraft(saleId: sale.id, quantity: 1, date: d(2026, 12, 4)),
      );
      final before = await repos.books.loadBook();
      await synced();
      final cubit = edit(EditSale(sale));
      final deleted = (await cubit.delete())! as DeletedSaleRecord;
      expect(deleted.hadLinked, isTrue);
      expect(deleted.deleted.payments, hasLength(1));
      expect(deleted.deleted.returns, hasLength(1));
      var after = await repos.books.loadBook();
      expect(after.sales, isEmpty);
      expect(after.payments, isEmpty);
      expect(after.returns, isEmpty);

      await actions().undo(deleted);
      after = await repos.books.loadBook();
      expect(after.sales, before.sales);
      expect(after.payments, before.payments);
      expect(after.returns, before.returns);
    });

    test('a refused delete is explained and nothing changes', () async {
      final sale = await repos.sell(cup, 1, m(15000), d(2026, 12, 3));
      await synced();
      final cubit = edit(EditSale(sale));
      repos.clock.time = DateTime(2027, 1, 6, 9);
      expect(await cubit.delete(), isNull);
      expect(cubit.state.rejection, WriteRejection.monthLocked);
      expect(cubit.state.deleting, isFalse);
      expect((await repos.books.loadBook()).sales, hasLength(1));
    });

    test('quick add has nothing to delete', () async {
      final cubit = QuickAddCubit(
        book: book,
        products: repos.products,
        sales: repos.sales,
        purchases: repos.purchases,
        clock: repos.clock,
      );
      cubits.add(cubit);
      expect(cubit.isEditing, isFalse);
      expect(await cubit.delete(), isNull);
      expect(cubit.minQuantity, 1);
      expect(cubit.latestDate, d(2026, 12, 7));
    });
  });

  group('a purchase', () {
    Future<Purchase> opening() async {
      final purchase = await repos.purchases.add(
        PurchaseDraft(
          productId: pen,
          quantity: 5,
          unitPrice: m(2000),
          date: d(2026, 12, 2),
          supplier: 'Chorsu',
          isOpeningStock: true,
        ),
      );
      await synced();
      return purchase;
    }

    test('starts with its values and saves in place', () async {
      final purchase = await opening();
      final cubit = edit(EditPurchase(purchase));
      expect(cubit.state.kind, EntryKind.bought);
      expect(cubit.state.supplier, 'Chorsu');
      expect(cubit.state.openingStock, isTrue);
      expect(cubit.state.moreOpen, isTrue);
      expect(cubit.state.price, '2 000');
      // Purchases have no linked records: today is the limit.
      expect(cubit.latestDate, d(2026, 12, 7));

      cubit
        ..setOpeningStock(opening: false)
        ..setQuantity(6);
      final saved = (await cubit.save())! as SavedPurchase;
      expect(saved.previous, purchase);
      final stored = (await repos.books.loadBook()).purchases.firstWhere(
        (p) => p.id == purchase.id,
      );
      expect(stored.quantity, 6);
      expect(stored.isOpeningStock, isFalse);

      expect(await cubit.undo(saved), UndoResult.undone);
      final back = (await repos.books.loadBook()).purchases.firstWhere(
        (p) => p.id == purchase.id,
      );
      expect(back.quantity, 5);
      expect(back.isOpeningStock, isTrue);
    });

    test('delete + Undo', () async {
      final purchase = await opening();
      final cubit = edit(EditPurchase(purchase));
      final deleted = (await cubit.delete())! as DeletedPurchaseRecord;
      expect(deleted.purchase, purchase);
      expect(
        (await repos.books.loadBook()).purchases.map((p) => p.id),
        isNot(contains(purchase.id)),
      );
      await actions().undo(deleted);
      expect((await repos.books.loadBook()).purchases, contains(purchase));
    });
  });

  test(
    'a price with a fraction stays editable in a whole-number currency',
    () async {
      final sale = await repos.sell(cup, 1, const Money(1250), d(2026, 12, 3));
      await synced();
      expect(book.state.data!.currency, AppCurrency.uzs);
      final cubit = QuickAddCubit(
        book: book,
        products: repos.products,
        sales: repos.sales,
        purchases: repos.purchases,
        clock: repos.clock,
        editing: EditSale(sale),
      );
      cubits.add(cubit);
      expect(cubit.allowsDecimals, isTrue);
      expect(cubit.state.price, '12,50');
      final saved = (await cubit.save())! as SavedSale;
      expect(saved.sale.unitPrice, const Money(1250));
    },
  );
}
