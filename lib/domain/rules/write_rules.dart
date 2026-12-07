import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/core/money/money_input.dart';
import 'package:sotuv_daftari/core/text/name_key.dart';
import 'package:sotuv_daftari/domain/entities/debt_payment.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/sale_return.dart';
import 'package:sotuv_daftari/domain/reports/debts.dart';
import 'package:sotuv_daftari/domain/rules/month_lock.dart';
import 'package:sotuv_daftari/domain/rules/sale_rules.dart';

/// Why a write was refused. Forms check the same rules first and explain
/// them inline; repositories re-check inside the write transaction so bad
/// data never reaches the database.
enum WriteRejection {
  /// The date (or the record's current date) is in a closed month.
  monthLocked,

  /// Record dates can't be in the future (spec §4.7.12).
  futureDate,
  invalidQuantity,
  invalidAmount,
  textTooLong,
  nameEmpty,

  /// Another product (active or archived) already has this name.
  nameTaken,
  notFound,

  /// New records can't point at an archived product or category.
  productArchived,
  categoryArchived,

  /// Products with history are archived, never deleted (spec §4.5).
  productHasHistory,

  /// An owed sale needs a customer name.
  customerRequired,

  /// Due dates are only for owed sales.
  dueDateNotOwed,
  dueBeforeSale,

  /// "Paid now" must be > 0 and ≤ the sale total (spec §4.7.12).
  paidNowInvalid,

  /// Return quantity > sold − already returned.
  returnTooMany,
  returnBeforeSale,

  /// A return can't move to another sale.
  returnSaleChanged,

  /// A sale's quantity can't go below its returned quantity.
  saleBelowReturned,

  /// A sale can't move after the date of its returns or payments.
  saleAfterLinkedRecord,
  saleNotOwed,
  paymentBeforeSale,

  /// A payment can't exceed what is still owed on the sale.
  paymentTooLarge,

  /// At least one expense category stays active.
  lastActiveCategory,

  /// Only closed months can be reopened.
  monthNotLocked,
  invalidSetting,
}

/// Thrown by repositories when a write breaks a rule. Nothing was written.
final class WriteRejected implements Exception {
  const WriteRejected(this.reason);

  final WriteRejection reason;

  @override
  String toString() => 'WriteRejected(${reason.name})';
}

/// Throws [WriteRejected] when [rejection] is not null.
void throwIfRejected(WriteRejection? rejection) {
  if (rejection != null) throw WriteRejected(rejection);
}

/// Text limits (spec §4.7.12): single-line fields and notes.
abstract final class TextLimits {
  static const int line = 100;
  static const int note = 1000;
}

/// A single-line text as stored: trimmed, inner whitespace collapsed; empty
/// → `null`.
String? cleanLine(String? text) {
  if (text == null) return null;
  final clean = normalizeDisplayName(text);
  return clean.isEmpty ? null : clean;
}

/// A note as stored: trimmed (inner line breaks kept); empty → `null`.
String? cleanNote(String? text) {
  if (text == null) return null;
  final clean = text.trim();
  return clean.isEmpty ? null : clean;
}

/// The context every dated write is checked against.
final class WriteContext {
  const WriteContext({required this.today, this.reopenedMonth});

  final CalendarDate today;
  final YearMonth? reopenedMonth;

  /// A new or changed record may be dated [date].
  WriteRejection? checkNewDate(CalendarDate date) {
    if (date.isAfter(today)) return WriteRejection.futureDate;
    if (isDateLocked(date, today, reopenedMonth: reopenedMonth)) {
      return WriteRejection.monthLocked;
    }
    return null;
  }

  /// An existing record dated [date] may be changed or deleted.
  WriteRejection? checkExistingDate(CalendarDate date) =>
      isDateLocked(date, today, reopenedMonth: reopenedMonth)
      ? WriteRejection.monthLocked
      : null;
}

WriteRejection? _checkLine(String? text) =>
    (cleanLine(text)?.length ?? 0) > TextLimits.line
    ? WriteRejection.textTooLong
    : null;

WriteRejection? _checkNote(String? text) =>
    (cleanNote(text)?.length ?? 0) > TextLimits.note
    ? WriteRejection.textTooLong
    : null;

WriteRejection? _checkQuantity(int quantity) =>
    quantity < 1 || quantity > InputLimits.maxQuantity
    ? WriteRejection.invalidQuantity
    : null;

WriteRejection? _checkPrice(Money price) =>
    price.isNegative || price > InputLimits.maxAmount
    ? WriteRejection.invalidAmount
    : null;

WriteRejection? _checkPositiveAmount(Money amount) =>
    !amount.isPositive || amount > InputLimits.maxAmount
    ? WriteRejection.invalidAmount
    : null;

WriteRejection? _firstOf(Iterable<WriteRejection? Function()> checks) {
  for (final check in checks) {
    final rejection = check();
    if (rejection != null) return rejection;
  }
  return null;
}

WriteRejection? validateProductDraft(ProductDraft draft) => _firstOf([
  () => cleanLine(draft.name) == null ? WriteRejection.nameEmpty : null,
  () => _checkLine(draft.name),
  () => _checkLine(draft.sku),
  () {
    final min = draft.minStock;
    return min != null && (min < 0 || min > InputLimits.maxQuantity)
        ? WriteRejection.invalidQuantity
        : null;
  },
]);

WriteRejection? validatePurchaseDraft(
  PurchaseDraft draft,
  WriteContext context,
) => _firstOf([
  () => context.checkNewDate(draft.date),
  () => _checkQuantity(draft.quantity),
  () => _checkPrice(draft.unitPrice),
  () => _checkLine(draft.supplier),
  () => _checkNote(draft.note),
]);

/// Field rules of a sale. On an edit, also pass the sale's [returns] and
/// [payments]: the quantity can't go below the returned pieces and the date
/// can't move after its earliest return or payment.
WriteRejection? validateSaleDraft(
  SaleDraft draft,
  WriteContext context, {
  Iterable<SaleReturn> returns = const [],
  Iterable<DebtPayment> payments = const [],
}) => _firstOf([
  () => context.checkNewDate(draft.date),
  () => _checkQuantity(draft.quantity),
  () => _checkPrice(draft.unitPrice),
  () => _checkLine(draft.channel),
  () => _checkLine(draft.customerName),
  () => _checkNote(draft.note),
  () => draft.isOwed && cleanLine(draft.customerName) == null
      ? WriteRejection.customerRequired
      : null,
  () {
    final due = draft.dueDate;
    if (due == null) return null;
    if (!draft.isOwed) return WriteRejection.dueDateNotOwed;
    return due.isBefore(draft.date) ? WriteRejection.dueBeforeSale : null;
  },
  () {
    var returned = 0;
    for (final r in returns) {
      returned += r.quantity;
    }
    return draft.quantity < returned ? WriteRejection.saleBelowReturned : null;
  },
  () {
    for (final r in returns) {
      if (r.date.isBefore(draft.date)) {
        return WriteRejection.saleAfterLinkedRecord;
      }
    }
    for (final p in payments) {
      if (p.date.isBefore(draft.date)) {
        return WriteRejection.saleAfterLinkedRecord;
      }
    }
    return null;
  },
]);

/// "Paid now" on a new owed sale (spec §4.7.6).
WriteRejection? validatePaidNow(SaleDraft draft, Money? paidNow) {
  if (paidNow == null) return null;
  if (!draft.isOwed) return WriteRejection.paidNowInvalid;
  return checkPaidNow(paidNow, draft.total) == null
      ? null
      : WriteRejection.paidNowInvalid;
}

/// A return of [sale]. Pass the sale's other returns ([returnsOfSale]) and,
/// on an edit, the id of the return being edited.
WriteRejection? validateReturnDraft(
  SaleReturnDraft draft,
  Sale sale,
  Iterable<SaleReturn> returnsOfSale,
  WriteContext context, {
  int? editingReturnId,
}) => _firstOf([
  () => context.checkNewDate(draft.date),
  () => isValidReturnDate(sale, draft.date, context.today)
      ? null
      : WriteRejection.returnBeforeSale,
  () => draft.quantity < 1 ? WriteRejection.invalidQuantity : null,
  () =>
      draft.quantity >
          returnableQuantity(
            sale,
            returnsOfSale,
            excludingReturnId: editingReturnId,
          )
      ? WriteRejection.returnTooMany
      : null,
  () => _checkNote(draft.note),
]);

WriteRejection? validateAdjustmentDraft(
  StockAdjustmentDraft draft,
  WriteContext context,
) => _firstOf([
  () => context.checkNewDate(draft.date),
  () =>
      draft.quantityDelta == 0 ||
          draft.quantityDelta.abs() > InputLimits.maxQuantity
      ? WriteRejection.invalidQuantity
      : null,
  () => _checkNote(draft.note),
]);

WriteRejection? validateExpenseDraft(
  ExpenseDraft draft,
  WriteContext context,
) => _firstOf([
  () => context.checkNewDate(draft.date),
  () => _checkPositiveAmount(draft.amount),
  () => _checkNote(draft.note),
]);

/// A payment of [amount] on [date] towards the owed sale of [debt].
WriteRejection? validateDebtPayment(
  DebtStatus debt,
  Money amount,
  CalendarDate date,
  WriteContext context,
) => _firstOf([
  () => debt.sale.isOwed ? null : WriteRejection.saleNotOwed,
  () => context.checkNewDate(date),
  () => date.isBefore(debt.sale.date) ? WriteRejection.paymentBeforeSale : null,
  () => _checkPositiveAmount(amount),
  () => amount > debt.outstanding ? WriteRejection.paymentTooLarge : null,
]);

/// A customer's lump-sum payment (spec §4.7.6) on [date].
WriteRejection? validateLumpSum(
  Money amount,
  CalendarDate date,
  WriteContext context,
) => _firstOf([
  () => context.checkNewDate(date),
  () => _checkPositiveAmount(amount),
]);

/// The name of a user-made expense category.
WriteRejection? validateCategoryName(String name) => _firstOf([
  () => cleanLine(name) == null ? WriteRejection.nameEmpty : null,
  () => _checkLine(name),
]);
