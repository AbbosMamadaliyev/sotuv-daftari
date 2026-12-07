import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/core/money/money_input.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';
import 'package:sotuv_daftari/domain/reports/debts.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';

import '../fixtures.dart';

void main() {
  final context = WriteContext(today: d(2026, 12, 7));

  group('text cleaning', () {
    test('cleanLine trims and collapses; empty → null', () {
      expect(cleanLine('  a \t b\n c '), 'a b c');
      expect(cleanLine('   '), isNull);
      expect(cleanLine(null), isNull);
    });

    test('cleanNote trims but keeps line breaks', () {
      expect(cleanNote('  one\n two  '), 'one\n two');
      expect(cleanNote('\n '), isNull);
      expect(cleanNote(null), isNull);
    });
  });

  group('WriteContext', () {
    test('new dates: not future, not in a closed month', () {
      expect(context.checkNewDate(d(2026, 12, 7)), isNull);
      expect(context.checkNewDate(d(2026, 12, 8)), WriteRejection.futureDate);
      expect(context.checkNewDate(d(2026, 11, 30)), WriteRejection.monthLocked);
      final reopened = WriteContext(
        today: d(2026, 12, 7),
        reopenedMonth: YearMonth(2026, 11),
      );
      expect(reopened.checkNewDate(d(2026, 11, 30)), isNull);
    });

    test('existing dates: only the lock matters', () {
      expect(context.checkExistingDate(d(2026, 12, 9)), isNull);
      expect(
        context.checkExistingDate(d(2026, 10, 1)),
        WriteRejection.monthLocked,
      );
    });
  });

  test('throwIfRejected', () {
    expect(() => throwIfRejected(null), returnsNormally);
    expect(
      () => throwIfRejected(WriteRejection.notFound),
      throwsA(
        isA<WriteRejected>()
            .having((e) => e.reason, 'reason', WriteRejection.notFound)
            .having((e) => '$e', 'text', 'WriteRejected(notFound)'),
      ),
    );
  });

  group('drafts', () {
    SaleDraft sale({
      int qty = 2,
      PaymentStatus status = PaymentStatus.paid,
      String? customer,
      int dueDay = 0,
      String? note,
    }) => SaleDraft(
      productId: 1,
      quantity: qty,
      unitPrice: m(100),
      date: d(2026, 12, 5),
      paymentStatus: status,
      customerName: customer,
      dueDate: dueDay == 0 ? null : d(2026, 12, dueDay),
      note: note,
    );

    test('validateProductDraft', () {
      expect(validateProductDraft(const ProductDraft(name: 'A')), isNull);
      expect(
        validateProductDraft(const ProductDraft(name: ' ')),
        WriteRejection.nameEmpty,
      );
      expect(
        validateProductDraft(ProductDraft(name: 'A', sku: 's' * 101)),
        WriteRejection.textTooLong,
      );
      expect(
        validateProductDraft(
          const ProductDraft(name: 'A', minStock: InputLimits.maxQuantity + 1),
        ),
        WriteRejection.invalidQuantity,
      );
    });

    test('validateSaleDraft', () {
      expect(validateSaleDraft(sale(), context), isNull);
      expect(
        validateSaleDraft(sale(status: PaymentStatus.owed), context),
        WriteRejection.customerRequired,
      );
      expect(
        validateSaleDraft(
          sale(status: PaymentStatus.owed, customer: 'A', dueDay: 5),
          context,
        ),
        isNull,
      );
      expect(
        validateSaleDraft(sale(note: 'n' * 1001), context),
        WriteRejection.textTooLong,
      );
      final fx = Fx();
      final existing = fx.sell(1, 3, m(100), d(2026, 12, 1), owed: true);
      expect(
        validateSaleDraft(
          sale(qty: 1),
          context,
          returns: [fx.ret(existing, 2, d(2026, 12, 6))],
        ),
        WriteRejection.saleBelowReturned,
      );
      expect(
        validateSaleDraft(
          sale(),
          context,
          returns: [fx.ret(existing, 1, d(2026, 12, 4))],
        ),
        WriteRejection.saleAfterLinkedRecord,
      );
      expect(
        validateSaleDraft(
          sale(),
          context,
          payments: [fx.pay(existing, m(10), d(2026, 12, 4))],
        ),
        WriteRejection.saleAfterLinkedRecord,
      );
    });

    test('validatePaidNow', () {
      final owed = sale(status: PaymentStatus.owed, customer: 'A');
      expect(validatePaidNow(owed, null), isNull);
      expect(validatePaidNow(owed, m(200)), isNull);
      expect(validatePaidNow(owed, m(201)), WriteRejection.paidNowInvalid);
      expect(validatePaidNow(sale(), m(1)), WriteRejection.paidNowInvalid);
    });

    test('validateReturnDraft', () {
      final fx = Fx();
      final s = fx.sell(1, 3, m(100), d(2026, 12, 5));
      SaleReturnDraft ret(int qty, int day) =>
          SaleReturnDraft(saleId: s.id, quantity: qty, date: d(2026, 12, day));
      expect(validateReturnDraft(ret(3, 5), s, const [], context), isNull);
      expect(
        validateReturnDraft(ret(0, 5), s, const [], context),
        WriteRejection.invalidQuantity,
      );
      expect(
        validateReturnDraft(ret(1, 4), s, const [], context),
        WriteRejection.returnBeforeSale,
      );
      final earlier = fx.ret(s, 2, d(2026, 12, 6));
      expect(
        validateReturnDraft(ret(2, 6), s, [earlier], context),
        WriteRejection.returnTooMany,
      );
      expect(
        validateReturnDraft(
          ret(3, 6),
          s,
          [earlier],
          context,
          editingReturnId: earlier.id,
        ),
        isNull,
      );
    });

    test('validateAdjustmentDraft and validateExpenseDraft', () {
      StockAdjustmentDraft adj(int delta) => StockAdjustmentDraft(
        productId: 1,
        quantityDelta: delta,
        reason: AdjustmentReason.lost,
        date: d(2026, 12, 7),
      );
      expect(validateAdjustmentDraft(adj(-3), context), isNull);
      expect(
        validateAdjustmentDraft(adj(0), context),
        WriteRejection.invalidQuantity,
      );
      expect(
        validateExpenseDraft(
          ExpenseDraft(amount: m(5), categoryId: 1, date: d(2026, 12, 7)),
          context,
        ),
        isNull,
      );
      expect(
        validateExpenseDraft(
          ExpenseDraft(
            amount: InputLimits.maxAmount + const Money(1),
            categoryId: 1,
            date: d(2026, 12, 7),
          ),
          context,
        ),
        WriteRejection.invalidAmount,
      );
    });

    test('validateDebtPayment, validateLumpSum, validateCategoryName', () {
      final fx = Fx();
      final owed = fx.sell(1, 2, m(100), d(2026, 12, 5), owed: true);
      final debt = computeDebts(sales: [owed], today: d(2026, 12, 7)).single;
      expect(
        validateDebtPayment(debt, m(200), d(2026, 12, 7), context),
        isNull,
      );
      expect(
        validateDebtPayment(debt, m(201), d(2026, 12, 7), context),
        WriteRejection.paymentTooLarge,
      );
      expect(validateLumpSum(m(1), d(2026, 12, 7), context), isNull);
      expect(
        validateLumpSum(m(1), d(2026, 12, 8), context),
        WriteRejection.futureDate,
      );
      expect(validateCategoryName(' Rent '), isNull);
      expect(validateCategoryName(''), WriteRejection.nameEmpty);
    });

    test('drafts compare by value', () {
      expect(sale(), sale());
      expect(sale(qty: 3), isNot(sale()));
      expect(sale().total, m(200));
      expect(
        const ProductDraft(name: 'A', sku: 'x'),
        const ProductDraft(name: 'A', sku: 'x'),
      );
      final purchase = PurchaseDraft(
        productId: 1,
        quantity: 1,
        unitPrice: m(1),
        date: d(2026, 12, 7),
      );
      expect(
        purchase,
        PurchaseDraft(
          productId: 1,
          quantity: 1,
          unitPrice: m(1),
          date: d(2026, 12, 7),
        ),
      );
      expect(
        SaleReturnDraft(saleId: 1, quantity: 1, date: d(2026, 12, 7)),
        SaleReturnDraft(saleId: 1, quantity: 1, date: d(2026, 12, 7)),
      );
      expect(
        StockAdjustmentDraft(
          productId: 1,
          quantityDelta: 1,
          reason: AdjustmentReason.gift,
          date: d(2026, 12, 7),
        ).props,
        hasLength(5),
      );
      expect(
        ExpenseDraft(amount: m(1), categoryId: 1, date: d(2026, 12, 7)).props,
        hasLength(4),
      );
    });

    test('repository result types compare by value', () {
      final fx = Fx();
      final s = fx.sell(1, 1, m(1), d(2026, 12, 7));
      expect(DeletedSale(sale: s), DeletedSale(sale: s));
      expect(
        const LumpSumResult(payments: [], unapplied: Money.zero),
        const LumpSumResult(payments: [], unapplied: Money.zero),
      );
    });
  });
}
