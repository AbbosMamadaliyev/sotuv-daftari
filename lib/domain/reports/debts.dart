import 'package:equatable/equatable.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/core/text/name_key.dart';
import 'package:sotuv_daftari/domain/entities/debt_payment.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/sale_return.dart';

/// Debt state of one owed sale (spec §4.7.6).
final class DebtStatus extends Equatable {
  const DebtStatus({
    required this.sale,
    required this.returnedQuantity,
    required this.paid,
    required this.today,
  });

  final Sale sale;
  final int returnedQuantity;
  final Money paid;
  final CalendarDate today;

  /// (qty − returned) × unit price: a return reduces the debt.
  Money get total => sale.unitPrice * (sale.quantity - returnedQuantity);

  Money get outstanding => Money.max(total - paid, Money.zero);

  /// Paid more than the (reduced) total; refunded outside the app.
  Money get overpaid => Money.max(paid - total, Money.zero);

  bool get isFullyPaid => outstanding.isZero;

  bool get isOverdue =>
      !isFullyPaid && sale.dueDate != null && today.isAfter(sale.dueDate!);

  /// Grouping key for "who owes" (case/apostrophe-insensitive).
  String get customerKey => nameKey(sale.customerName ?? '');

  @override
  List<Object?> get props => [sale, returnedQuantity, paid, today];
}

/// Debt status of every owed sale, oldest first (date, then entry order).
List<DebtStatus> computeDebts({
  required Iterable<Sale> sales,
  required CalendarDate today,
  Iterable<SaleReturn> returns = const [],
  Iterable<DebtPayment> payments = const [],
}) {
  final returned = <int, int>{};
  for (final r in returns) {
    returned[r.saleId] = (returned[r.saleId] ?? 0) + r.quantity;
  }
  final paid = <int, int>{};
  for (final p in payments) {
    paid[p.saleId] = (paid[p.saleId] ?? 0) + p.amount.minorUnits;
  }
  final owed = sales.where((s) => s.isOwed).toList()..sort(compareOldestFirst);
  return [
    for (final sale in owed)
      DebtStatus(
        sale: sale,
        returnedQuantity: returned[sale.id] ?? 0,
        paid: Money(paid[sale.id] ?? 0),
        today: today,
      ),
  ];
}

/// Date, then creation time, then id.
int compareOldestFirst(Sale a, Sale b) {
  var c = a.date.compareTo(b.date);
  if (c != 0) return c;
  c = a.createdAt.compareTo(b.createdAt);
  if (c != 0) return c;
  return a.id.compareTo(b.id);
}

/// "Owed to me": the sum of unpaid parts.
Money totalOutstanding(Iterable<DebtStatus> debts) =>
    Money.sum(debts.map((d) => d.outstanding));

/// Debts grouped by customer key, each group oldest first.
Map<String, List<DebtStatus>> groupByCustomer(Iterable<DebtStatus> debts) {
  final groups = <String, List<DebtStatus>>{};
  for (final debt in debts) {
    (groups[debt.customerKey] ??= []).add(debt);
  }
  return groups;
}

/// One payment row created by a lump-sum payment.
final class PaymentAllocation extends Equatable {
  const PaymentAllocation({required this.saleId, required this.amount});

  final int saleId;
  final Money amount;

  @override
  List<Object?> get props => [saleId, amount];
}

final class LumpSumAllocation extends Equatable {
  const LumpSumAllocation({required this.allocations, required this.unapplied});

  final List<PaymentAllocation> allocations;

  /// The part above the customer's total outstanding — not recorded; the UI
  /// caps the amount and says so.
  final Money unapplied;

  Money get applied => Money.sum(allocations.map((a) => a.amount));

  @override
  List<Object?> get props => [allocations, unapplied];
}

/// Splits a customer's lump-sum [amount] over their [debts], oldest first,
/// one payment per sale, capped at the total outstanding (spec §4.7.6).
LumpSumAllocation allocateLumpSum(Money amount, Iterable<DebtStatus> debts) {
  final ordered = debts.toList()
    ..sort((a, b) => compareOldestFirst(a.sale, b.sale));
  var remaining = Money.max(amount, Money.zero);
  final allocations = <PaymentAllocation>[];
  for (final debt in ordered) {
    if (remaining.isZero) break;
    final outstanding = debt.outstanding;
    if (outstanding.isZero) continue;
    final part = Money.min(remaining, outstanding);
    allocations.add(PaymentAllocation(saleId: debt.sale.id, amount: part));
    remaining -= part;
  }
  return LumpSumAllocation(allocations: allocations, unapplied: remaining);
}

enum PaidNowProblem { notPositive, exceedsTotal }

/// "Paid now" on a new owed sale creates a same-day payment (spec §4.7.6).
/// Returns `null` when [amount] is acceptable.
PaidNowProblem? checkPaidNow(Money amount, Money saleTotal) {
  if (!amount.isPositive) return PaidNowProblem.notPositive;
  if (amount > saleTotal) return PaidNowProblem.exceedsTotal;
  return null;
}
