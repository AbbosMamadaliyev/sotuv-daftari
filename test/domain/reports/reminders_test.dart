import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/domain/reports/debts.dart';
import 'package:sotuv_daftari/domain/reports/reminders.dart';

import '../fixtures.dart';

void main() {
  late Fx fx;
  setUp(() => fx = Fx());
  final today = d(2026, 12, 10);
  final now = DateTime(2026, 12, 10, 10);

  test('09:00 the day before and on the due date; past times skipped', () {
    final sale = fx.sell(
      1,
      2,
      m(100),
      d(2026, 12, 1),
      owed: true,
      customer: 'Ali',
      due: d(2026, 12, 12),
    );
    final tomorrow = fx.sell(
      1,
      1,
      m(30),
      d(2026, 12, 1),
      owed: true,
      customer: 'Vali',
      due: d(2026, 12, 11),
    );
    final debts = computeDebts(
      sales: [sale, tomorrow],
      today: today,
      payments: [fx.pay(sale, m(50), d(2026, 12, 2))],
    );
    final plan = planReminders(debts, now: now);
    expect(plan, [
      DebtReminder(
        id: sale.id * 2,
        kind: ReminderKind.dayBefore,
        customerKey: 'ali',
        customerName: 'Ali',
        dueDate: d(2026, 12, 12),
        at: DateTime(2026, 12, 11, reminderHour),
        amount: m(150),
      ),
      DebtReminder(
        id: tomorrow.id * 2 + 1,
        kind: ReminderKind.dueDay,
        customerKey: 'vali',
        customerName: 'Vali',
        dueDate: d(2026, 12, 11),
        at: DateTime(2026, 12, 11, reminderHour),
        amount: m(30),
      ),
      DebtReminder(
        id: sale.id * 2 + 1,
        kind: ReminderKind.dueDay,
        customerKey: 'ali',
        customerName: 'Ali',
        dueDate: d(2026, 12, 12),
        at: DateTime(2026, 12, 12, reminderHour),
        amount: m(150),
      ),
    ]);
    // Vali's "day before" (today 09:00) has passed.
    expect(plan.where((r) => r.customerKey == 'vali'), hasLength(1));
  });

  test('no reminders for paid sales, sales without a due date, or past due '
      'dates', () {
    final paid = fx.sell(
      1,
      1,
      m(10),
      d(2026, 12, 1),
      owed: true,
      customer: 'A',
      due: d(2026, 12, 20),
    );
    final noDue = fx.sell(
      1,
      1,
      m(10),
      d(2026, 12, 1),
      owed: true,
      customer: 'B',
    );
    final overdue = fx.sell(
      1,
      1,
      m(10),
      d(2026, 12, 1),
      owed: true,
      customer: 'C',
      due: d(2026, 12, 9),
    );
    final todayDue = fx.sell(
      1,
      1,
      m(10),
      d(2026, 12, 1),
      owed: true,
      customer: 'D',
      due: today,
    );
    final debts = computeDebts(
      sales: [paid, noDue, overdue, todayDue],
      today: today,
      payments: [fx.pay(paid, m(10), d(2026, 12, 2))],
    );
    expect(planReminders(debts, now: now), isEmpty);
    // Before 09:00 the due-day reminder of today is still ahead.
    expect(
      planReminders(debts, now: DateTime(2026, 12, 10, 8, 59)).map((r) => r.id),
      [todayDue.id * 2 + 1],
    );
  });

  test("one customer's sales due the same day share a reminder", () {
    final a = fx.sell(
      1,
      1,
      m(10),
      d(2026, 12, 1),
      owed: true,
      customer: 'ali',
      due: d(2026, 12, 20),
    );
    final b = fx.sell(
      1,
      2,
      m(10),
      d(2026, 12, 3),
      owed: true,
      customer: 'Ali',
      due: d(2026, 12, 20),
    );
    final other = fx.sell(
      1,
      1,
      m(5),
      d(2026, 12, 2),
      owed: true,
      customer: 'Ali',
      due: d(2026, 12, 21),
    );
    final debts = computeDebts(sales: [b, other, a], today: today);
    final plan = planReminders(debts, now: now);
    expect(plan.map((r) => (r.id, r.amount, r.customerName)), [
      (a.id * 2, m(30), 'Ali'),
      (a.id * 2 + 1, m(30), 'Ali'),
      (other.id * 2, m(5), 'Ali'),
      (other.id * 2 + 1, m(5), 'Ali'),
    ]);
  });

  test('soonest first, at most the limit (iOS keeps 64)', () {
    final sales = [
      for (var i = 0; i < 40; i++)
        fx.sell(
          1,
          1,
          m(10),
          d(2026, 12, 1),
          owed: true,
          customer: 'C$i',
          due: d(2026, 12, 12).addDays(i),
        ),
    ];
    final debts = computeDebts(sales: sales, today: today);
    final plan = planReminders(debts, now: now);
    expect(plan, hasLength(maxPendingReminders));
    expect(plan.first.at, DateTime(2026, 12, 11, reminderHour));
    for (var i = 1; i < plan.length; i++) {
      expect(plan[i].at.isBefore(plan[i - 1].at), isFalse);
    }
    expect(planReminders(debts, now: now, limit: 3), hasLength(3));
    expect(plan.map((r) => r.id).toSet(), hasLength(plan.length));
  });
}
