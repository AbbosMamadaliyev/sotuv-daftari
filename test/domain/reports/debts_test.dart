import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/reports/debts.dart';

import '../fixtures.dart';

void main() {
  late Fx fx;
  setUp(() => fx = Fx());
  final today = d(2026, 12, 10);

  test('partial payments, outstanding, overdue', () {
    final sale = fx.sell(
      1,
      2,
      m(500),
      d(2026, 12, 1),
      owed: true,
      customer: 'Ali',
      due: d(2026, 12, 9),
    );
    final debts = computeDebts(
      sales: [sale],
      today: today,
      payments: [fx.pay(sale, m(300), d(2026, 12, 2))],
    );
    final debt = debts.single;
    expect(debt.total, m(1000));
    expect(debt.paid, m(300));
    expect(debt.outstanding, m(700));
    expect(debt.overpaid, Money.zero);
    expect(debt.isFullyPaid, isFalse);
    expect(debt.isOverdue, isTrue);
    expect(totalOutstanding(debts), m(700));
  });

  test('not overdue on the due date itself, nor without a due date', () {
    final onDue = fx.sell(1, 1, m(10), d(2026, 12, 1), owed: true, due: today);
    final noDue = fx.sell(1, 1, m(10), d(2026, 12, 1), owed: true);
    final debts = computeDebts(sales: [onDue, noDue], today: today);
    expect(debts.map((x) => x.isOverdue), [false, false]);
  });

  test('fully paid is never overdue', () {
    final sale = fx.sell(
      1,
      1,
      m(10),
      d(2026, 11, 1),
      owed: true,
      due: d(2026, 11, 2),
    );
    final debt = computeDebts(
      sales: [sale],
      today: today,
      payments: [fx.pay(sale, m(10), d(2026, 11, 5))],
    ).single;
    expect(debt.isFullyPaid, isTrue);
    expect(debt.isOverdue, isFalse);
  });

  test('a return reduces the debt and can make it overpaid', () {
    final sale = fx.sell(1, 3, m(100), d(2026, 12, 1), owed: true);
    final debt = computeDebts(
      sales: [sale],
      today: today,
      returns: [fx.ret(sale, 2, d(2026, 12, 3))],
      payments: [fx.pay(sale, m(250), d(2026, 12, 2))],
    ).single;
    expect(debt.total, m(100));
    expect(debt.outstanding, Money.zero);
    expect(debt.overpaid, m(150));
  });

  test('only owed sales, oldest first (date, then entry order)', () {
    final newer = fx.sell(1, 1, m(10), d(2026, 12, 5), owed: true);
    final paid = fx.sell(1, 1, m(10), d(2026, 12, 1));
    final older = fx.sell(1, 1, m(10), d(2026, 12, 2), owed: true);
    final sameDayLater = fx.sell(1, 1, m(10), d(2026, 12, 2), owed: true);
    final debts = computeDebts(
      sales: [newer, paid, sameDayLater, older],
      today: today,
    );
    expect(debts.map((x) => x.sale.id), [older.id, sameDayLater.id, newer.id]);
  });

  test('id breaks ties when date and entry time are equal', () {
    final created = DateTime.utc(2026);
    Sale sale(int id) => Sale(
      id: id,
      productId: 1,
      quantity: 1,
      unitPrice: m(10),
      date: d(2026, 12, 2),
      paymentStatus: PaymentStatus.owed,
      createdAt: created,
      updatedAt: created,
    );
    final debts = computeDebts(
      sales: [sale(9), sale(3), sale(7)],
      today: today,
    );
    expect(debts.map((x) => x.sale.id), [3, 7, 9]);
    expect(compareOldestFirst(sale(3), sale(3)), 0);
  });

  test('customers are grouped by normalized name', () {
    final debts = computeDebts(
      sales: [
        fx.sell(1, 1, m(10), d(2026, 12, 1), owed: true, customer: 'Ali '),
        fx.sell(1, 1, m(10), d(2026, 12, 2), owed: true, customer: 'ali'),
        fx.sell(1, 1, m(10), d(2026, 12, 3), owed: true, customer: 'Vali'),
        fx.sell(1, 1, m(10), d(2026, 12, 4), owed: true),
      ],
      today: today,
    );
    final groups = groupByCustomer(debts);
    expect(groups.keys, unorderedEquals(['ali', 'vali', '']));
    expect(groups['ali'], hasLength(2));
  });

  group('lump-sum payment', () {
    test('oldest first, one payment per sale, capped', () {
      final s1 = fx.sell(
        1,
        1,
        m(300),
        d(2026, 12, 1),
        owed: true,
        customer: 'A',
      );
      final s2 = fx.sell(
        1,
        1,
        m(500),
        d(2026, 12, 2),
        owed: true,
        customer: 'A',
      );
      final s3 = fx.sell(
        1,
        1,
        m(200),
        d(2026, 12, 3),
        owed: true,
        customer: 'A',
      );
      final debts = computeDebts(
        sales: [s3, s1, s2],
        today: today,
        payments: [fx.pay(s1, m(300), d(2026, 12, 4))],
      );
      final result = allocateLumpSum(m(600), debts.reversed);
      expect(result.allocations, [
        PaymentAllocation(saleId: s2.id, amount: m(500)),
        PaymentAllocation(saleId: s3.id, amount: m(100)),
      ]);
      expect(result.applied, m(600));
      expect(result.unapplied, Money.zero);
    });

    test('the part above the total outstanding is not applied', () {
      final s1 = fx.sell(1, 1, m(300), d(2026, 12, 1), owed: true);
      final debts = computeDebts(sales: [s1], today: today);
      final result = allocateLumpSum(m(1000), debts);
      expect(result.applied, m(300));
      expect(result.unapplied, m(700));
    });

    test('zero or negative amounts allocate nothing', () {
      final debts = computeDebts(
        sales: [fx.sell(1, 1, m(300), d(2026, 12, 1), owed: true)],
        today: today,
      );
      expect(allocateLumpSum(Money.zero, debts).allocations, isEmpty);
      expect(allocateLumpSum(m(-5), debts).unapplied, Money.zero);
    });
  });

  test('paid now must be positive and at most the sale total', () {
    expect(checkPaidNow(m(100), m(500)), isNull);
    expect(checkPaidNow(m(500), m(500)), isNull);
    expect(checkPaidNow(Money.zero, m(500)), PaidNowProblem.notPositive);
    expect(checkPaidNow(m(501), m(500)), PaidNowProblem.exceedsTotal);
  });
}
