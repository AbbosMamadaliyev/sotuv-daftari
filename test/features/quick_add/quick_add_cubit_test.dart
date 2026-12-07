import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/domain/catalog/catalog_index.dart';
import 'package:sotuv_daftari/domain/entities/currency.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/product.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';
import 'package:sotuv_daftari/features/quick_add/presentation/quick_add_cubit.dart';
import 'package:sotuv_daftari/features/quick_add/presentation/quick_add_state.dart';

import '../../data/db_test_utils.dart';

void main() {
  late Repos repos;
  late BookCubit book;
  late QuickAddCubit cubit;

  /// Waits until the live book satisfies [test].
  Future<BookData> until(bool Function(BookData data) test) async {
    final current = book.state.data;
    if (current != null && test(current)) return current;
    final state = await book.stream
        .firstWhere((s) => s.data != null && test(s.data!))
        .timeout(const Duration(seconds: 5));
    return state.data!;
  }

  Future<Product> product(String name) async {
    final created = await repos.products.create(ProductDraft(name: name));
    await until((d) => d.catalog.product(created.id) != null);
    return created;
  }

  setUp(() async {
    repos = Repos.fresh();
    book = BookCubit(books: repos.books, settings: repos.settings);
    cubit = QuickAddCubit(
      book: book,
      products: repos.products,
      sales: repos.sales,
      purchases: repos.purchases,
      clock: repos.clock,
    );
    await until((_) => true);
    cubit.open(decimalSeparator: ',');
  });

  tearDown(() async {
    await cubit.close();
    await book.close();
    await repos.books.dispose();
    await repos.close();
  });

  group('price prefill', () {
    late Product cup;

    setUp(() async {
      cup = await product('Cup');
      await repos.purchases.add(
        PurchaseDraft(
          productId: cup.id,
          quantity: 10,
          unitPrice: m(10000),
          date: d(2026, 12, 1),
        ),
      );
      await repos.sell(cup.id, 1, m(15000), d(2026, 12, 2));
      await until((d) => d.catalog.lastSalePrice(cup.id) != null);
    });

    test('Sold takes the last sale price, Bought the last purchase price', () {
      cubit.pickProduct(cup);
      expect(cubit.state.price, '15\u00A0000');
      expect(cubit.state.priceEdited, isFalse);
      cubit.setKind(EntryKind.bought);
      expect(cubit.state.price, '10\u00A0000');
    });

    test('a typed price stays when the product or the type changes', () {
      cubit
        ..typePrice('12 000')
        ..pickProduct(cup);
      expect(cubit.state.price, '12 000');
      cubit.setKind(EntryKind.bought);
      expect(cubit.state.price, '12 000');
    });

    test('clearing the product clears a prefilled price only', () {
      cubit
        ..pickProduct(cup)
        ..clearProduct();
      expect(cubit.state.price, '');
      cubit
        ..typePrice('500')
        ..pickProduct(cup)
        ..clearProduct();
      expect(cubit.state.price, '500');
    });

    test('every prefill bumps the form revision (the sheet re-syncs)', () {
      final before = cubit.state.formRevision;
      cubit.pickProduct(cup);
      expect(cubit.state.formRevision, greaterThan(before));
    });

    test('fractions use the language decimal mark', () async {
      await repos.settings.setCurrency(AppCurrency.usd, r'$');
      await until((d) => d.currency == AppCurrency.usd);
      await repos.sell(cup.id, 1, const Money(1250), d(2026, 12, 3));
      await until((d) => d.catalog.lastSalePrice(cup.id) == const Money(1250));
      cubit.pickProduct(cup);
      expect(cubit.state.price, '12,50');
    });

    test('a fraction is not prefilled in a whole-number currency', () async {
      await repos.sell(cup.id, 1, const Money(1250), d(2026, 12, 3));
      await until((d) => d.catalog.lastSalePrice(cup.id) == const Money(1250));
      cubit.pickProduct(cup);
      expect(cubit.state.price, '');
    });
  });

  group('issues', () {
    test('product and price are required; the price must parse', () {
      expect(cubit.issues(), [
        QuickAddIssue.productMissing,
        QuickAddIssue.priceMissing,
      ]);
      cubit.typePrice('12,5');
      // UZS is whole so'm.
      expect(cubit.issues(), contains(QuickAddIssue.priceInvalid));
      cubit.typePrice('0');
      expect(cubit.issues(), [QuickAddIssue.productMissing]);
    });

    test('owed: customer, due date and paid-now rules', () async {
      final cup = await product('Cup');
      cubit
        ..pickProduct(cup)
        ..typePrice('10 000')
        ..setQuantity(2)
        ..setOwed(owed: true);
      expect(cubit.issues(), [QuickAddIssue.customerMissing]);
      cubit
        ..typeCustomer('  Ali ')
        ..setDueDate(d(2026, 12, 6));
      expect(cubit.issues(), [QuickAddIssue.dueBeforeSale]);
      cubit
        ..setDueDate(d(2026, 12, 20))
        ..typePaidNow('0');
      expect(cubit.issues(), [QuickAddIssue.paidNowInvalid]);
      cubit.typePaidNow('20 001');
      expect(cubit.issues(), [QuickAddIssue.paidNowTooLarge]);
      cubit.typePaidNow('20 000');
      expect(cubit.issues(), isEmpty);
      // Not owed: the owed fields are ignored.
      cubit
        ..typeCustomer('')
        ..setOwed(owed: false);
      expect(cubit.issues(), isEmpty);
    });

    test(
      'a failed save shows the problems and opens "More" for its fields',
      () async {
        final cup = await product('Cup');
        cubit
          ..pickProduct(cup)
          ..typePrice('1')
          ..setOwed(owed: true);
        expect(await cubit.save(), isNull);
        expect(cubit.state.showErrors, isTrue);
        expect(cubit.state.moreOpen, isTrue);
      },
    );
  });

  group('save', () {
    late Product cup;

    setUp(() async => cup = await product('Cup'));

    test(
      'a sale with today\'s date, then a fresh form of the same type',
      () async {
        cubit
          ..setKind(EntryKind.sold)
          ..pickProduct(cup)
          ..setQuantity(3)
          ..typePrice('15 000')
          ..typeChannel('Instagram')
          ..typeNote('blue');
        final entry = await cubit.save();
        expect(entry, isA<SavedSale>());
        final sale = (entry! as SavedSale).sale;
        expect(sale.quantity, 3);
        expect(sale.unitPrice, m(15000));
        expect(sale.date, d(2026, 12, 7));
        expect(sale.channel, 'Instagram');
        expect(sale.note, 'blue');
        expect(sale.paymentStatus, PaymentStatus.paid);
        expect(entry.productName, 'Cup');
        expect(cubit.state.productId, isNull);
        expect(cubit.state.price, '');
        expect(cubit.state.channel, '');
        expect(cubit.state.kind, EntryKind.sold);
      },
    );

    test('an owed sale with paid now and a due date', () async {
      cubit
        ..pickProduct(cup)
        ..typePrice('10 000')
        ..setQuantity(2)
        ..setOwed(owed: true)
        ..typeCustomer('Ali')
        ..setDueDate(d(2026, 12, 20))
        ..typePaidNow('5 000');
      final sale = (await cubit.save())! as SavedSale;
      expect(sale.sale.isOwed, isTrue);
      expect(sale.sale.customerName, 'Ali');
      expect(sale.sale.dueDate, d(2026, 12, 20));
      final data = await until((d) => d.book.payments.isNotEmpty);
      expect(data.book.payments.single.amount, m(5000));
      expect(data.book.payments.single.date, d(2026, 12, 7));
    });

    test('a purchase as opening stock on a picked date', () async {
      cubit
        ..setKind(EntryKind.bought)
        ..pickProduct(cup)
        ..setQuantity(5)
        ..typePrice('8 000')
        ..setOpeningStock(opening: true)
        ..typeSupplier('Bozor')
        ..setDate(d(2026, 12, 1));
      final saved = (await cubit.save())! as SavedPurchase;
      expect(saved.purchase.isOpeningStock, isTrue);
      expect(saved.purchase.supplier, 'Bozor');
      expect(saved.purchase.date, d(2026, 12, 1));
      expect(cubit.state.kind, EntryKind.bought);
      expect(cubit.state.date, isNull);
      expect(cubit.state.openingStock, isFalse);
    });

    test('"Add another" keeps type, date, channel and opening stock', () async {
      cubit
        ..setKind(EntryKind.bought)
        ..setDate(d(2026, 12, 2))
        ..pickProduct(cup)
        ..setQuantity(4)
        ..typePrice('100')
        ..setOpeningStock(opening: true)
        ..typeSupplier('Bozor')
        ..typeNote('first');
      final entry = await cubit.save(addAnother: true);
      final s = cubit.state;
      expect(s.lastSaved, entry);
      expect(s.kind, EntryKind.bought);
      expect(s.date, d(2026, 12, 2));
      expect(s.openingStock, isTrue);
      expect(s.supplier, 'Bozor');
      expect(s.productId, isNull);
      expect(s.quantity, 1);
      expect(s.price, '');
      expect(s.note, '');
    });

    test('picking today stores no date (the draft never sticks to a day)', () {
      cubit.setDate(d(2026, 12, 7));
      expect(cubit.state.date, isNull);
      expect(cubit.date, d(2026, 12, 7));
    });

    test('a refused write is explained and nothing is saved', () async {
      await repos.products.setArchived(cup.id, archived: true);
      cubit
        ..pickProduct(cup)
        ..typePrice('1');
      expect(await cubit.save(), isNull);
      expect(cubit.state.rejection, WriteRejection.productArchived);
      expect(cubit.state.saving, isFalse);
      expect((await repos.books.loadBook()).sales, isEmpty);
      // Any edit clears the message.
      cubit.setQuantity(2);
      expect(cubit.state.rejection, isNull);
    });

    test('undo deletes the record (with its paid-now payment)', () async {
      cubit
        ..pickProduct(cup)
        ..typePrice('10')
        ..setOwed(owed: true)
        ..typeCustomer('Ali')
        ..typePaidNow('5');
      final entry = (await cubit.save())!;
      expect(await cubit.undo(entry), UndoResult.undone);
      final data = await repos.books.loadBook();
      expect(data.sales, isEmpty);
      expect(data.payments, isEmpty);
      // Twice is harmless.
      expect(await cubit.undo(entry), UndoResult.undone);
    });

    test('undo is refused once the month closed; the record stays', () async {
      repos.clock.time = DateTime(2026, 12, 7, 10);
      cubit
        ..pickProduct(cup)
        ..typePrice('10')
        ..setDate(d(2026, 11, 30));
      // November is already closed on the 7th: the save is refused.
      expect(await cubit.save(), isNull);
      expect(cubit.state.rejection, WriteRejection.monthLocked);

      // Saved on 5 December (grace period), undone on the 6th.
      repos.clock.time = DateTime(2026, 12, 5, 23, 59);
      final entry = (await cubit.save())!;
      repos.clock.time = DateTime(2026, 12, 6, 0, 1);
      expect(await cubit.undo(entry), UndoResult.monthClosed);
      expect((await repos.books.loadBook()).sales, hasLength(1));
    });
  });

  group('creating products inside the form', () {
    test('a new name creates the product and picks it', () async {
      await cubit.createProduct('  Ruchka   koʻk ');
      expect(cubit.state.productName, 'Ruchka koʻk');
      final data = await until((d) => d.catalog.activeProducts.isNotEmpty);
      expect(data.catalog.activeProducts.single.id, cubit.state.productId);
    });

    test('an existing name picks that product (no duplicate)', () async {
      final cup = await product('Cup');
      await cubit.createProduct('CUP');
      expect(cubit.state.productId, cup.id);
      expect((await repos.books.loadBook()).products, hasLength(1));
    });

    test('an archived name restores and picks it', () async {
      final cup = await product('Cup');
      await repos.products.setArchived(cup.id, archived: true);
      await until((d) => d.catalog.product(cup.id)!.isArchived);
      await cubit.createProduct('cup');
      expect(cubit.state.productId, cup.id);
      final data = await until((d) => !d.catalog.product(cup.id)!.isArchived);
      expect(data.catalog.activeProducts.single.id, cup.id);
    });
  });

  group('reopening the sheet', () {
    test('keeps the draft', () async {
      final cup = await product('Cup');
      cubit
        ..pickProduct(cup)
        ..setQuantity(4)
        ..typePrice('99')
        ..open(decimalSeparator: ',');
      expect(cubit.state.productId, cup.id);
      expect(cubit.state.quantity, 4);
      expect(cubit.state.price, '99');
    });

    test('drops a product archived meanwhile', () async {
      final cup = await product('Cup');
      cubit.pickProduct(cup);
      await repos.products.setArchived(cup.id, archived: true);
      await until((d) => d.catalog.product(cup.id)!.isArchived);
      cubit.open(decimalSeparator: ',');
      expect(cubit.state.productId, isNull);
    });

    test('picks up a rename', () async {
      final cup = await product('Cup');
      cubit.pickProduct(cup);
      await repos.products.update(cup.id, const ProductDraft(name: 'Mug'));
      await until((d) => d.catalog.product(cup.id)!.name == 'Mug');
      cubit.open(decimalSeparator: ',');
      expect(cubit.state.productName, 'Mug');
    });

    test('drops a date whose month closed meanwhile', () async {
      repos.clock.time = DateTime(2026, 12, 5, 10);
      cubit.setDate(d(2026, 11, 20));
      expect(cubit.isSelectableDate(d(2026, 11, 20)), isTrue);
      repos.clock.time = DateTime(2026, 12, 6, 10);
      cubit.open(decimalSeparator: ',');
      expect(cubit.state.date, isNull);
    });

    test('clears the messages of the last visit', () async {
      expect(await cubit.save(), isNull);
      expect(cubit.state.showErrors, isTrue);
      cubit.open(decimalSeparator: ',');
      expect(cubit.state.showErrors, isFalse);
    });
  });
}
