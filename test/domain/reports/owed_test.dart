import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/domain/reports/debts.dart';
import 'package:sotuv_daftari/domain/reports/owed.dart';

import '../fixtures.dart';

void main() {
  late Fx fx;
  setUp(() => fx = Fx());
  final today = d(2026, 12, 10);

  test('one customer per name: totals, since, newest spelling', () {
    final first = fx.sell(
      1,
      2,
      m(100),
      d(2026, 12, 1),
      owed: true,
      customer: 'ali',
    );
    final second = fx.sell(
      1,
      1,
      m(50),
      d(2026, 12, 3),
      owed: true,
      customer: 'Ali ',
    );
    final debts = computeDebts(
      sales: [first, second],
      today: today,
      payments: [fx.pay(first, m(200), d(2026, 12, 2))],
    );
    final customers = owedCustomers(debts);
    final ali = customers.single;
    expect(ali.key, 'ali');
    expect(ali.name, 'Ali ');
    expect(ali.outstanding, m(50));
    expect(ali.overpaid, Money.zero);
    // The fully paid first sale is no longer "owed since".
    expect(ali.since, d(2026, 12, 3));
    expect(ali.open.map((x) => x.sale.id), [second.id]);
    expect(ali.isOverdue, isFalse);
    expect(ali.overdueSince, isNull);
    expect(ali.nextDue, isNull);
  });

  test('fully paid customers drop out; overpaid ones stay', () {
    final paid = fx.sell(
      1,
      1,
      m(100),
      d(2026, 12, 1),
      owed: true,
      customer: 'Vali',
    );
    final returned = fx.sell(
      1,
      2,
      m(100),
      d(2026, 12, 1),
      owed: true,
      customer: 'Sami',
    );
    final debts = computeDebts(
      sales: [paid, returned],
      today: today,
      payments: [
        fx.pay(paid, m(100), d(2026, 12, 2)),
        fx.pay(returned, m(200), d(2026, 12, 2)),
      ],
      returns: [fx.ret(returned, 1, d(2026, 12, 3))],
    );
    final customers = owedCustomers(debts);
    expect(customers.map((c) => c.key), ['sami']);
    final sami = customers.single;
    expect(sami.outstanding, Money.zero);
    expect(sami.overpaid, m(100));
    expect(sami.since, isNull);
    expect(customerDebt(debts, 'vali'), isNull);
    expect(customerDebt(debts, 'sami'), sami);
  });

  test('order: overdue longest first, then oldest debt, then overpaid', () {
    final late1 = fx.sell(
      1,
      1,
      m(10),
      d(2026, 11, 20),
      owed: true,
      customer: 'B',
      due: d(2026, 12, 5),
    );
    final late2 = fx.sell(
      1,
      1,
      m(10),
      d(2026, 12, 1),
      owed: true,
      customer: 'A',
      due: d(2026, 12, 2),
    );
    final old = fx.sell(
      1,
      1,
      m(10),
      d(2026, 11, 1),
      owed: true,
      customer: 'C',
      due: d(2026, 12, 20),
    );
    final recent = fx.sell(
      1,
      1,
      m(10),
      d(2026, 12, 8),
      owed: true,
      customer: 'D',
    );
    final sameDay = fx.sell(
      1,
      1,
      m(10),
      d(2026, 12, 8),
      owed: true,
      customer: 'E',
    );
    final over = fx.sell(
      1,
      1,
      m(10),
      d(2026, 10, 1),
      owed: true,
      customer: 'F',
    );
    final debts = computeDebts(
      sales: [late1, late2, old, recent, sameDay, over],
      today: today,
      payments: [fx.pay(over, m(20), d(2026, 10, 2))],
    );
    final customers = owedCustomers(debts);
    expect(customers.map((c) => c.key), ['a', 'b', 'c', 'd', 'e', 'f']);
    expect(customers[0].isOverdue, isTrue);
    expect(customers[0].overdueSince, d(2026, 12, 2));
    expect(customers[2].nextDue, d(2026, 12, 20));
    expect(customers[2].overdueSince, isNull);
  });

  test('overdue since: the earliest missed due date; next due: the earliest '
      'ahead', () {
    final a = fx.sell(
      1,
      1,
      m(10),
      d(2026, 11, 1),
      owed: true,
      customer: 'Ali',
      due: d(2026, 12, 8),
    );
    final b = fx.sell(
      1,
      1,
      m(10),
      d(2026, 11, 2),
      owed: true,
      customer: 'Ali',
      due: d(2026, 12, 4),
    );
    final c = fx.sell(
      1,
      1,
      m(10),
      d(2026, 11, 3),
      owed: true,
      customer: 'Ali',
      due: d(2026, 12, 15),
    );
    final e = fx.sell(
      1,
      1,
      m(10),
      d(2026, 11, 4),
      owed: true,
      customer: 'Ali',
      due: today,
    );
    final debts = computeDebts(sales: [a, b, c, e], today: today);
    final ali = owedCustomers(debts).single;
    expect(ali.overdueSince, d(2026, 12, 4));
    expect(ali.nextDue, today);
    expect(ali.outstanding, m(40));
  });
}
