import 'package:equatable/equatable.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/domain/reports/debts.dart';

/// When a debt reminder comes (spec §4.7.9).
enum ReminderKind { dayBefore, dueDay }

/// Local time of every reminder.
const int reminderHour = 9;

/// iOS keeps only 64 pending local notifications per app; the plan keeps the
/// soonest ones and is made again on every change and app start.
const int maxPendingReminders = 60;

/// One reminder: a customer's unpaid sales due on one date, at
/// [reminderHour] on the day before or on the due date.
final class DebtReminder extends Equatable {
  const DebtReminder({
    required this.id,
    required this.kind,
    required this.customerKey,
    required this.customerName,
    required this.dueDate,
    required this.at,
    required this.amount,
  });

  /// Stable notification id: the smallest sale id of the group × 2 + kind.
  /// Groups never share a sale, so ids never clash.
  final int id;
  final ReminderKind kind;
  final String customerKey;
  final String customerName;
  final CalendarDate dueDate;

  /// Wall-clock local time (no time zone): [reminderHour] o'clock.
  final DateTime at;

  /// Still owed on the sales of the group.
  final Money amount;

  @override
  List<Object?> get props => [
    id,
    kind,
    customerKey,
    customerName,
    dueDate,
    at,
    amount,
  ];
}

/// The reminders to have pending at local time [now] (spec §4.7.9): for
/// every unpaid sale with a due date, 09:00 on the day before and on the
/// due date; times already past are skipped. One customer's sales due on
/// the same date share one reminder. Soonest first, at most [limit].
List<DebtReminder> planReminders(
  Iterable<DebtStatus> debts, {
  required DateTime now,
  int limit = maxPendingReminders,
}) {
  final groups = <(String, CalendarDate), List<DebtStatus>>{};
  for (final debt in debts) {
    final due = debt.sale.dueDate;
    if (due == null || debt.isFullyPaid) continue;
    (groups[(debt.customerKey, due)] ??= []).add(debt);
  }
  final reminders = <DebtReminder>[];
  for (final MapEntry(key: (customerKey, due), value: group)
      in groups.entries) {
    group.sort((a, b) => compareOldestFirst(a.sale, b.sale));
    var firstId = group.first.sale.id;
    for (final debt in group) {
      if (debt.sale.id < firstId) firstId = debt.sale.id;
    }
    final amount = Money.sum(group.map((d) => d.outstanding));
    final name = group.last.sale.customerName ?? '';
    for (final kind in ReminderKind.values) {
      final day = kind == ReminderKind.dayBefore ? due.addDays(-1) : due;
      final at = DateTime(day.year, day.month, day.day, reminderHour);
      if (!at.isAfter(now)) continue;
      reminders.add(
        DebtReminder(
          id: firstId * 2 + kind.index,
          kind: kind,
          customerKey: customerKey,
          customerName: name,
          dueDate: due,
          at: at,
          amount: amount,
        ),
      );
    }
  }
  reminders.sort((a, b) {
    final c = a.at.compareTo(b.at);
    return c != 0 ? c : a.id.compareTo(b.id);
  });
  return reminders.length > limit ? reminders.sublist(0, limit) : reminders;
}
