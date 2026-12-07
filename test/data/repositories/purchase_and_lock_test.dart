import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/core/money/money_input.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';

import '../db_test_utils.dart';

void main() {
  late Repos r;
  late int product;

  PurchaseDraft buy(DateTime date, {int qty = 1, Money? price, String? note}) =>
      PurchaseDraft(
        productId: product,
        quantity: qty,
        unitPrice: price ?? m(100),
        date: d(date.year, date.month, date.day),
        note: note,
      );

  setUp(() async {
    r = Repos.fresh();
    product = await r.product('Item');
  });
  tearDown(() => r.close());

  group('purchases', () {
    test('add, update, delete and undo', () async {
      final added = await r.purchases.add(
        PurchaseDraft(
          productId: product,
          quantity: 3,
          unitPrice: m(100),
          date: d(2026, 12, 1),
          note: '  first\nline  ',
          supplier: '  Bazar  ',
          isOpeningStock: true,
        ),
      );
      expect(added.note, 'first\nline');
      expect(added.supplier, 'Bazar');
      expect(added.isOpeningStock, isTrue);
      expect(added.createdAt, added.updatedAt);

      final updated = await r.purchases.update(
        added.id,
        buy(DateTime(2026, 12, 2), qty: 4),
      );
      expect(updated.quantity, 4);
      expect(updated.note, isNull);
      expect(updated.isOpeningStock, isFalse);
      expect(updated.createdAt, added.createdAt);
      expect(updated.updatedAt.isAfter(added.updatedAt), isTrue);

      final deleted = await r.purchases.delete(added.id);
      expect(deleted, updated);
      expect((await r.books.loadBook()).purchases, isEmpty);
      await r.purchases.undoDelete(deleted);
      await r.purchases.undoDelete(deleted);
      expect((await r.books.loadBook()).purchases.single, deleted);
    });

    test('validates quantity, price, text and the product', () async {
      await expectLater(
        r.purchases.add(buy(DateTime(2026, 12, 7), qty: 0)),
        rejects(WriteRejection.invalidQuantity),
      );
      await expectLater(
        r.purchases.add(
          buy(DateTime(2026, 12, 7), qty: InputLimits.maxQuantity + 1),
        ),
        rejects(WriteRejection.invalidQuantity),
      );
      await expectLater(
        r.purchases.add(buy(DateTime(2026, 12, 7), price: const Money(-1))),
        rejects(WriteRejection.invalidAmount),
      );
      await expectLater(
        r.purchases.add(
          buy(
            DateTime(2026, 12, 7),
            price: InputLimits.maxAmount + const Money(1),
          ),
        ),
        rejects(WriteRejection.invalidAmount),
      );
      await expectLater(
        r.purchases.add(
          buy(DateTime(2026, 12, 7), note: 'n' * (TextLimits.note + 1)),
        ),
        rejects(WriteRejection.textTooLong),
      );
      // Zero price is fine (spec: price ≥ 0).
      await r.purchases.add(buy(DateTime(2026, 12, 7), price: Money.zero));
      await expectLater(
        r.purchases.add(
          PurchaseDraft(
            productId: 999,
            quantity: 1,
            unitPrice: m(1),
            date: d(2026, 12, 7),
          ),
        ),
        rejects(WriteRejection.notFound),
      );
      await expectLater(
        r.purchases.delete(999),
        rejects(WriteRejection.notFound),
      );
    });
  });

  group('month lock (today 2026-12-07)', () {
    test('no future dates', () async {
      await expectLater(
        r.purchases.add(buy(DateTime(2026, 12, 8))),
        rejects(WriteRejection.futureDate),
      );
    });

    test('November is closed after 5 December', () async {
      await expectLater(
        r.purchases.add(buy(DateTime(2026, 11, 30))),
        rejects(WriteRejection.monthLocked),
      );
    });

    test('grace period: day 5 open, day 6 closed', () async {
      r.clock.time = DateTime(2026, 12, 5, 23, 59);
      final late = await r.purchases.add(buy(DateTime(2026, 11, 30)));
      r.clock.time = DateTime(2026, 12, 6, 0, 1);
      await expectLater(
        r.purchases.update(late.id, buy(DateTime(2026, 11, 30), qty: 2)),
        rejects(WriteRejection.monthLocked),
      );
      await expectLater(
        r.purchases.delete(late.id),
        rejects(WriteRejection.monthLocked),
      );
    });

    test('a record cannot move into or out of a closed month', () async {
      final current = await r.purchases.add(buy(DateTime(2026, 12, 2)));
      await expectLater(
        r.purchases.update(current.id, buy(DateTime(2026, 11, 2))),
        rejects(WriteRejection.monthLocked),
      );
      await r.settings.reopenMonth(YearMonth(2026, 11));
      final old = await r.purchases.add(buy(DateTime(2026, 11, 2)));
      await r.settings.closeReopenedMonth();
      await expectLater(
        r.purchases.update(old.id, buy(DateTime(2026, 12, 2))),
        rejects(WriteRejection.monthLocked),
      );
    });

    test('a reopened month accepts writes until closed again', () async {
      await r.settings.reopenMonth(YearMonth(2026, 10));
      final p = await r.purchases.add(buy(DateTime(2026, 10, 15)));
      await r.purchases.update(p.id, buy(DateTime(2026, 10, 16)));
      await r.settings.closeReopenedMonth();
      await expectLater(
        r.purchases.delete(p.id),
        rejects(WriteRejection.monthLocked),
      );
    });

    test('undo restores even if the month closed meanwhile', () async {
      r.clock.time = DateTime(2026, 12, 5, 23, 59, 58);
      final p = await r.purchases.add(buy(DateTime(2026, 11, 30)));
      final deleted = await r.purchases.delete(p.id);
      r.clock.time = DateTime(2026, 12, 6, 0, 0, 1);
      await r.purchases.undoDelete(deleted);
      expect((await r.books.loadBook()).purchases.single, deleted);
    });
  });

  group('stock adjustments', () {
    test('add, update, delete and undo', () async {
      final a = await r.adjustments.add(
        StockAdjustmentDraft(
          productId: product,
          quantityDelta: -2,
          reason: AdjustmentReason.damaged,
          date: d(2026, 12, 7),
        ),
      );
      final u = await r.adjustments.update(
        a.id,
        StockAdjustmentDraft(
          productId: product,
          quantityDelta: 3,
          reason: AdjustmentReason.countCorrection,
          date: d(2026, 12, 6),
          note: 'recount',
        ),
      );
      expect(u.quantityDelta, 3);
      expect(u.reason, AdjustmentReason.countCorrection);
      expect(u.createdAt, a.createdAt);
      final deleted = await r.adjustments.delete(a.id);
      await r.adjustments.undoDelete(deleted);
      expect((await r.books.loadBook()).adjustments.single, u);
    });

    test('zero or huge deltas and closed months are rejected', () async {
      for (final delta in [0, InputLimits.maxQuantity + 1]) {
        await expectLater(
          r.adjustments.add(
            StockAdjustmentDraft(
              productId: product,
              quantityDelta: delta,
              reason: AdjustmentReason.other,
              date: d(2026, 12, 7),
            ),
          ),
          rejects(WriteRejection.invalidQuantity),
        );
      }
      await expectLater(
        r.adjustments.add(
          StockAdjustmentDraft(
            productId: product,
            quantityDelta: 1,
            reason: AdjustmentReason.other,
            date: d(2026, 11, 7),
          ),
        ),
        rejects(WriteRejection.monthLocked),
      );
    });
  });
}
