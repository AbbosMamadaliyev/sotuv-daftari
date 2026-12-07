import 'package:equatable/equatable.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/domain/reports/debts.dart';

/// What one customer owes (spec §5.6): their owed sales that still have
/// something unpaid or were overpaid, oldest first. Fully paid sales are left
/// out (they live in History).
final class CustomerDebt extends Equatable {
  CustomerDebt({required this.key, required List<DebtStatus> debts})
    : debts = List.unmodifiable(debts);

  /// `nameKey` of the customer: the same person typed as "Ali" and "ali "
  /// is one customer.
  final String key;

  /// Oldest first.
  final List<DebtStatus> debts;

  /// The name as typed on the newest of [debts].
  String get name {
    var newest = debts.first;
    for (final debt in debts) {
      if (compareOldestFirst(debt.sale, newest.sale) > 0) newest = debt;
    }
    return newest.sale.customerName ?? '';
  }

  /// Sales with something still unpaid, oldest first.
  List<DebtStatus> get open => [
    for (final debt in debts)
      if (!debt.isFullyPaid) debt,
  ];

  Money get outstanding => Money.sum(debts.map((d) => d.outstanding));

  /// Paid more than the (returned-reduced) totals; refunded outside the app.
  Money get overpaid => Money.sum(debts.map((d) => d.overpaid));

  /// Date of the oldest sale with something unpaid.
  CalendarDate? get since {
    for (final debt in debts) {
      if (!debt.isFullyPaid) return debt.sale.date;
    }
    return null;
  }

  bool get isOverdue => debts.any((d) => d.isOverdue);

  /// The earliest due date that has passed on an unpaid sale.
  CalendarDate? get overdueSince => _earliestDue((d) => d.isOverdue);

  /// The earliest due date still ahead (or today) on an unpaid sale.
  CalendarDate? get nextDue =>
      _earliestDue((d) => !d.isFullyPaid && !d.isOverdue);

  CalendarDate? _earliestDue(bool Function(DebtStatus debt) where) {
    CalendarDate? earliest;
    for (final debt in debts) {
      final due = debt.sale.dueDate;
      if (due == null || !where(debt)) continue;
      if (earliest == null || due.isBefore(earliest)) earliest = due;
    }
    return earliest;
  }

  @override
  List<Object?> get props => [key, debts];
}

/// The "Owed" list: customers who still owe something, or were overpaid.
/// Overdue customers first (longest overdue first), then the ones who owe
/// the longest, then the overpaid-only ones; ties by name.
List<CustomerDebt> owedCustomers(Iterable<DebtStatus> debts) {
  final customers = [
    for (final MapEntry(:key, :value) in groupByCustomer(
      debts.where((d) => !d.outstanding.isZero || !d.overpaid.isZero),
    ).entries)
      CustomerDebt(key: key, debts: value),
  ];
  int rank(CustomerDebt c) => c.isOverdue
      ? 0
      : c.since != null
      ? 1
      : 2;
  customers.sort((a, b) {
    var c = rank(a).compareTo(rank(b));
    if (c != 0) return c;
    final first = a.overdueSince ?? a.since;
    final second = b.overdueSince ?? b.since;
    if (first != null && second != null) {
      c = first.compareTo(second);
      if (c != 0) return c;
    }
    return a.key.compareTo(b.key);
  });
  return customers;
}

/// One customer's entry of [owedCustomers], or `null` when they owe nothing
/// and were not overpaid.
CustomerDebt? customerDebt(Iterable<DebtStatus> debts, String key) {
  final own = [
    for (final debt in debts)
      if (debt.customerKey == key &&
          (!debt.outstanding.isZero || !debt.overpaid.isZero))
        debt,
  ];
  return own.isEmpty ? null : CustomerDebt(key: key, debts: own);
}
