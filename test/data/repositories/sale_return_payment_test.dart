import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';

import '../db_test_utils.dart';

void main() {
  late Repos r;
  late int product;

  setUp(() async {
    r = Repos.fresh();
    product = await r.product('Item');
  });
  tearDown(() => r.close());

  SaleDraft draft({
    int qty = 2,
    Money? price,
    int day = 7,
    bool owed = false,
    String? customer,
    int? dueDay,
  }) => SaleDraft(
    productId: product,
    quantity: qty,
    unitPrice: price ?? m(100),
    date: d(2026, 12, day),
    paymentStatus: owed ? PaymentStatus.owed : PaymentStatus.paid,
    customerName: customer,
    dueDate: dueDay == null ? null : d(2026, 12, dueDay),
  );

  group('sales', () {
    test('owed sale with paid now creates a same-day payment', () async {
      final sale = await r.sales.add(
        draft(day: 3, owed: true, customer: ' Ali  aka ', dueDay: 20),
        paidNow: m(50),
      );
      expect(sale.customerName, 'Ali aka');
      expect(sale.dueDate, d(2026, 12, 20));
      final book = await r.books.loadBook();
      expect(book.payments.single.saleId, sale.id);
      expect(book.payments.single.amount, m(50));
      expect(book.payments.single.date, d(2026, 12, 3));
    });

    test('paid now must be > 0, ≤ total and only on owed sales', () async {
      for (final amount in [Money.zero, m(201)]) {
        await expectLater(
          r.sales.add(draft(owed: true, customer: 'Ali'), paidNow: amount),
          rejects(WriteRejection.paidNowInvalid),
        );
      }
      await expectLater(
        r.sales.add(draft(), paidNow: m(10)),
        rejects(WriteRejection.paidNowInvalid),
      );
      await r.sales.add(draft(owed: true, customer: 'Ali'), paidNow: m(200));
      expect((await r.books.loadBook()).sales, hasLength(1));
    });

    test('owed needs a customer; due dates only for owed sales', () async {
      await expectLater(
        r.sales.add(draft(owed: true, customer: '  ')),
        rejects(WriteRejection.customerRequired),
      );
      await expectLater(
        r.sales.add(draft(dueDay: 20)),
        rejects(WriteRejection.dueDateNotOwed),
      );
      await expectLater(
        r.sales.add(draft(owed: true, customer: 'Ali', dueDay: 6)),
        rejects(WriteRejection.dueBeforeSale),
      );
      // A due date may be in the future; the sale date may not.
      await r.sales.add(draft(owed: true, customer: 'Ali', dueDay: 31));
      await expectLater(
        r.sales.add(draft(day: 8)),
        rejects(WriteRejection.futureDate),
      );
    });

    test('quantity can not go below the returned pieces', () async {
      final sale = await r.sales.add(draft(qty: 3));
      await r.returns.add(
        SaleReturnDraft(saleId: sale.id, quantity: 2, date: d(2026, 12, 7)),
      );
      await expectLater(
        r.sales.update(sale.id, draft(qty: 1)),
        rejects(WriteRejection.saleBelowReturned),
      );
      final updated = await r.sales.update(sale.id, draft());
      expect(updated.quantity, 2);
    });

    test('date can not move after its returns or payments', () async {
      final sale = await r.sales.add(draft(day: 2, owed: true, customer: 'A'));
      await r.payments.add(
        saleId: sale.id,
        amount: m(10),
        date: d(2026, 12, 4),
      );
      await expectLater(
        r.sales.update(sale.id, draft(day: 5, owed: true, customer: 'A')),
        rejects(WriteRejection.saleAfterLinkedRecord),
      );
      await r.sales.update(sale.id, draft(day: 4, owed: true, customer: 'A'));
    });

    test(
      'owed → paid keeps payments; back to owed counts them again',
      () async {
        final sale = await r.sales.add(
          draft(owed: true, customer: 'Ali', dueDay: 20),
          paidNow: m(30),
        );
        final paid = await r.sales.update(sale.id, draft());
        expect(paid.isOwed, isFalse);
        expect(paid.dueDate, isNull);
        expect((await r.books.loadBook()).payments, hasLength(1));
        await r.sales.update(sale.id, draft(owed: true, customer: 'Ali'));
        expect((await r.books.loadBook()).payments.single.amount, m(30));
      },
    );

    test(
      'delete takes returns and payments along; undo restores all',
      () async {
        final sale = await r.sales.add(
          draft(qty: 3, day: 1, owed: true, customer: 'Ali'),
          paidNow: m(100),
        );
        await r.returns.add(
          SaleReturnDraft(saleId: sale.id, quantity: 1, date: d(2026, 12, 2)),
        );
        await r.payments.add(
          saleId: sale.id,
          amount: m(50),
          date: d(2026, 12, 3),
        );
        final before = await r.books.loadBook();

        final deleted = await r.sales.delete(sale.id);
        expect(deleted.returns, hasLength(1));
        expect(deleted.payments, hasLength(2));
        final empty = await r.books.loadBook();
        expect(empty.sales, isEmpty);
        expect(empty.returns, isEmpty);
        expect(empty.payments, isEmpty);

        await r.sales.undoDelete(deleted);
        await r.sales.undoDelete(deleted);
        final after = await r.books.loadBook();
        expect(after.sales, before.sales);
        expect(after.returns, before.returns);
        expect(after.payments, before.payments);
      },
    );

    test(
      'delete is refused when a linked record is in a closed month',
      () async {
        await r.settings.reopenMonth(YearMonth(2026, 10));
        final sale = await r.sales.add(
          SaleDraft(
            productId: product,
            quantity: 2,
            unitPrice: m(100),
            date: d(2026, 10, 30),
          ),
        );
        // The return lands in November, which is closed.
        r.clock.time = DateTime(2026, 11, 2, 10);
        await r.returns.add(
          SaleReturnDraft(saleId: sale.id, quantity: 1, date: d(2026, 11, 2)),
        );
        r.clock.time = DateTime(2026, 12, 7, 10);
        await expectLater(
          r.sales.delete(sale.id),
          rejects(WriteRejection.monthLocked),
        );
        expect((await r.books.loadBook()).sales, hasLength(1));
      },
    );
  });

  group('returns', () {
    test('quantity ≤ sold − returned, dated on or after the sale', () async {
      final sale = await r.sales.add(draft(qty: 3, day: 5));
      final first = await r.returns.add(
        SaleReturnDraft(saleId: sale.id, quantity: 2, date: d(2026, 12, 5)),
      );
      await expectLater(
        r.returns.add(
          SaleReturnDraft(saleId: sale.id, quantity: 2, date: d(2026, 12, 6)),
        ),
        rejects(WriteRejection.returnTooMany),
      );
      await expectLater(
        r.returns.add(
          SaleReturnDraft(saleId: sale.id, quantity: 1, date: d(2026, 12, 4)),
        ),
        rejects(WriteRejection.returnBeforeSale),
      );
      // Editing excludes itself from the already-returned count.
      final edited = await r.returns.update(
        first.id,
        SaleReturnDraft(saleId: sale.id, quantity: 3, date: d(2026, 12, 6)),
      );
      expect(edited.quantity, 3);
      expect(edited.createdAt, first.createdAt);
    });

    test('a return cannot move to another sale', () async {
      final a = await r.sales.add(draft());
      final b = await r.sales.add(draft());
      final ret = await r.returns.add(
        SaleReturnDraft(saleId: a.id, quantity: 1, date: d(2026, 12, 7)),
      );
      await expectLater(
        r.returns.update(
          ret.id,
          SaleReturnDraft(saleId: b.id, quantity: 1, date: d(2026, 12, 7)),
        ),
        rejects(WriteRejection.returnSaleChanged),
      );
    });

    test(
      'undo is refused when the pieces were returned again meanwhile',
      () async {
        final sale = await r.sales.add(draft(qty: 1));
        final ret = await r.returns.add(
          SaleReturnDraft(saleId: sale.id, quantity: 1, date: d(2026, 12, 7)),
        );
        final deleted = await r.returns.delete(ret.id);
        await r.returns.add(
          SaleReturnDraft(saleId: sale.id, quantity: 1, date: d(2026, 12, 7)),
        );
        await expectLater(
          r.returns.undoDelete(deleted),
          rejects(WriteRejection.returnTooMany),
        );
      },
    );
  });

  group('debt payments', () {
    test('rules for a single payment', () async {
      final paid = await r.sales.add(draft());
      await expectLater(
        r.payments.add(saleId: paid.id, amount: m(1), date: d(2026, 12, 7)),
        rejects(WriteRejection.saleNotOwed),
      );
      final owed = await r.sales.add(draft(day: 5, owed: true, customer: 'A'));
      await expectLater(
        r.payments.add(saleId: owed.id, amount: m(1), date: d(2026, 12, 4)),
        rejects(WriteRejection.paymentBeforeSale),
      );
      await expectLater(
        r.payments.add(saleId: owed.id, amount: m(201), date: d(2026, 12, 7)),
        rejects(WriteRejection.paymentTooLarge),
      );
      await expectLater(
        r.payments.add(
          saleId: owed.id,
          amount: Money.zero,
          date: d(2026, 12, 7),
        ),
        rejects(WriteRejection.invalidAmount),
      );
      await expectLater(
        r.payments.add(saleId: 999, amount: m(1), date: d(2026, 12, 7)),
        rejects(WriteRejection.notFound),
      );
      // A return shrinks the debt: 2 × 100 − 1 returned = 100 left.
      await r.returns.add(
        SaleReturnDraft(saleId: owed.id, quantity: 1, date: d(2026, 12, 6)),
      );
      await expectLater(
        r.payments.add(saleId: owed.id, amount: m(101), date: d(2026, 12, 7)),
        rejects(WriteRejection.paymentTooLarge),
      );
      await r.payments.add(
        saleId: owed.id,
        amount: m(100),
        date: d(2026, 12, 7),
      );
    });

    test('paying an old debt from a closed month today is fine', () async {
      await r.settings.reopenMonth(YearMonth(2026, 10));
      final owed = await r.sales.add(
        SaleDraft(
          productId: product,
          quantity: 1,
          unitPrice: m(100),
          date: d(2026, 10, 3),
          paymentStatus: PaymentStatus.owed,
          customerName: 'A',
        ),
      );
      await r.settings.closeReopenedMonth();
      await r.payments.add(
        saleId: owed.id,
        amount: m(40),
        date: d(2026, 12, 7),
      );
      await expectLater(
        r.payments.add(saleId: owed.id, amount: m(10), date: d(2026, 10, 9)),
        rejects(WriteRejection.monthLocked),
      );
    });

    test('lump sum: oldest first, one row per sale, capped', () async {
      final s1 = await r.sales.add(
        draft(day: 1, owed: true, customer: "G'ani"),
      );
      final s2 = await r.sales.add(
        draft(day: 2, owed: true, customer: 'gʻani'),
        paidNow: m(150),
      );
      final s3 = await r.sales.add(
        draft(day: 3, owed: true, customer: 'GʼANI'),
      );
      await r.sales.add(draft(day: 1, owed: true, customer: 'Other'));
      // Owed: s1 200, s2 50, s3 200 → 450 in total; pay 500.
      final result = await r.payments.addLumpSum(
        customerKey: "g'ani",
        amount: m(500),
        date: d(2026, 12, 7),
      );
      expect(result.payments.map((p) => (p.saleId, p.amount)), [
        (s1.id, m(200)),
        (s2.id, m(50)),
        (s3.id, m(200)),
      ]);
      expect(result.unapplied, m(50));
      expect(result.payments.every((p) => p.date == d(2026, 12, 7)), isTrue);

      // Undo of the whole lump sum.
      final removed = await r.payments.delete([
        for (final p in result.payments) p.id,
      ]);
      expect(removed, result.payments);
      await r.payments.undoDelete(removed);
      await r.payments.undoDelete(removed);
      final payments = (await r.books.loadBook()).payments;
      expect(payments, hasLength(4)); // paid-now + 3 lump-sum rows
    });

    test('lump sum ignores sales dated after the payment', () async {
      final early = await r.sales.add(draft(day: 1, owed: true, customer: 'A'));
      await r.sales.add(draft(day: 6, owed: true, customer: 'A'));
      final result = await r.payments.addLumpSum(
        customerKey: 'a',
        amount: m(300),
        date: d(2026, 12, 5),
      );
      expect(result.payments.single.saleId, early.id);
      expect(result.unapplied, m(100));
    });

    test('lump sum for a customer who owes nothing records nothing', () async {
      final result = await r.payments.addLumpSum(
        customerKey: 'nobody',
        amount: m(10),
        date: d(2026, 12, 7),
      );
      expect(result.payments, isEmpty);
      expect(result.unapplied, m(10));
      await expectLater(
        r.payments.addLumpSum(
          customerKey: 'a',
          amount: Money.zero,
          date: d(2026, 12, 7),
        ),
        rejects(WriteRejection.invalidAmount),
      );
    });

    test('edit: amount and date, checked without the old amount', () async {
      final owed = await r.sales.add(
        draft(day: 3, owed: true, customer: 'A'),
        paidNow: m(50),
      );
      final first = (await r.books.loadBook()).payments.single;
      await r.payments.add(
        saleId: owed.id,
        amount: m(100),
        date: d(2026, 12, 5),
      );
      // 200 owed; the other payment is 100, so this one can be at most 100.
      final changed = await r.payments.update(
        first.id,
        amount: m(100),
        date: d(2026, 12, 4),
      );
      expect(changed.amount, m(100));
      expect(changed.date, d(2026, 12, 4));
      expect(changed.saleId, owed.id);
      expect(changed.createdAt, first.createdAt);
      final book = await r.books.loadBook();
      expect(
        book.payments.firstWhere((p) => p.id == first.id),
        first.copyWith(amount: m(100), date: d(2026, 12, 4)),
      );
      await expectLater(
        r.payments.update(first.id, amount: m(101), date: d(2026, 12, 4)),
        rejects(WriteRejection.paymentTooLarge),
      );
      await expectLater(
        r.payments.update(first.id, amount: m(10), date: d(2026, 12, 2)),
        rejects(WriteRejection.paymentBeforeSale),
      );
      await expectLater(
        r.payments.update(first.id, amount: m(10), date: d(2026, 12, 8)),
        rejects(WriteRejection.futureDate),
      );
      await expectLater(
        r.payments.update(first.id, amount: Money.zero, date: d(2026, 12, 4)),
        rejects(WriteRejection.invalidAmount),
      );
      await expectLater(
        r.payments.update(999, amount: m(10), date: d(2026, 12, 4)),
        rejects(WriteRejection.notFound),
      );
    });

    test('edit: a payment of a closed month stays as it is', () async {
      await r.settings.reopenMonth(YearMonth(2026, 10));
      final owed = await r.sales.add(
        SaleDraft(
          productId: product,
          quantity: 1,
          unitPrice: m(100),
          date: d(2026, 10, 3),
          paymentStatus: PaymentStatus.owed,
          customerName: 'A',
        ),
      );
      final paid = await r.payments.add(
        saleId: owed.id,
        amount: m(40),
        date: d(2026, 10, 4),
      );
      await r.settings.closeReopenedMonth();
      await expectLater(
        r.payments.update(paid.id, amount: m(30), date: d(2026, 12, 7)),
        rejects(WriteRejection.monthLocked),
      );
      // A payment made today towards the old sale can move within December.
      final today = await r.payments.add(
        saleId: owed.id,
        amount: m(10),
        date: d(2026, 12, 7),
      );
      final moved = await r.payments.update(
        today.id,
        amount: m(60),
        date: d(2026, 12, 1),
      );
      expect(moved.amount, m(60));
      await expectLater(
        r.payments.update(today.id, amount: m(60), date: d(2026, 10, 9)),
        rejects(WriteRejection.monthLocked),
      );
    });

    test('delete needs every id to exist', () async {
      final owed = await r.sales.add(
        draft(owed: true, customer: 'A'),
        paidNow: m(10),
      );
      final id = (await r.books.loadBook()).payments.single.id;
      await expectLater(
        r.payments.delete([id, 999]),
        rejects(WriteRejection.notFound),
      );
      expect((await r.books.loadBook()).payments.single.saleId, owed.id);
    });
  });
}
