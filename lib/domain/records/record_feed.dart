import 'package:equatable/equatable.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/core/text/name_key.dart';
import 'package:sotuv_daftari/domain/entities/book.dart';
import 'package:sotuv_daftari/domain/entities/debt_payment.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/entities/product.dart';
import 'package:sotuv_daftari/domain/entities/purchase.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/sale_return.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';
import 'package:sotuv_daftari/domain/ledger/ledger.dart';

/// The type of a dated record (History filter, row icon).
enum RecordKind { sale, purchase, saleReturn, adjustment, payment, expense }

/// One dated record as History and the dashboard list it. Wraps the entity
/// with what a row needs from the rest of the book (the sale of a return or
/// payment, the ledger's cost, the expense category).
sealed class RecordEntry {
  RecordEntry();

  RecordKind get kind;
  int get id;
  CalendarDate get date;

  /// UTC; orders records of the same date.
  DateTime get createdAt;

  /// The product the record moves (a payment: its sale's product; an
  /// expense: none).
  int? get productId;

  /// What the row shows on the right: a sale's or purchase's total, the
  /// refunded value of a return, an adjustment's value at cost (negative =
  /// loss), a payment or expense amount.
  Money get amount;

  /// Free-text fields search looks at, besides product and category names.
  Iterable<String?> get searchTexts;

  /// Normalized [searchTexts], built on the first search only. Fields are
  /// joined with a character nobody types, so a query never matches across
  /// two fields.
  late final String searchKey = searchTexts
      .whereType<String>()
      .map(nameKey)
      .join('\u0000');

  /// Stable identity across snapshots (list keys).
  String get key => '${kind.name}:$id';
}

final class SaleEntry extends RecordEntry {
  SaleEntry(this.sale, {required this.cost, required this.returnedQuantity});

  final Sale sale;

  /// From the ledger; `null` only for a sale the ledger never saw.
  final SaleCost? cost;

  /// Pieces returned so far (the sale's quantity can't go below this).
  final int returnedQuantity;

  bool get needsReview => cost?.needsReview ?? false;

  @override
  RecordKind get kind => RecordKind.sale;
  @override
  int get id => sale.id;
  @override
  CalendarDate get date => sale.date;
  @override
  DateTime get createdAt => sale.createdAt;
  @override
  int get productId => sale.productId;
  @override
  Money get amount => sale.total;
  @override
  Iterable<String?> get searchTexts => [
    sale.customerName,
    sale.channel,
    sale.note,
  ];
}

final class PurchaseEntry extends RecordEntry {
  PurchaseEntry(this.purchase);

  final Purchase purchase;

  @override
  RecordKind get kind => RecordKind.purchase;
  @override
  int get id => purchase.id;
  @override
  CalendarDate get date => purchase.date;
  @override
  DateTime get createdAt => purchase.createdAt;
  @override
  int get productId => purchase.productId;
  @override
  Money get amount => purchase.total;
  @override
  Iterable<String?> get searchTexts => [purchase.supplier, purchase.note];
}

final class ReturnEntry extends RecordEntry {
  ReturnEntry(this.saleReturn, this.sale);

  final SaleReturn saleReturn;
  final Sale sale;

  @override
  RecordKind get kind => RecordKind.saleReturn;
  @override
  int get id => saleReturn.id;
  @override
  CalendarDate get date => saleReturn.date;
  @override
  DateTime get createdAt => saleReturn.createdAt;
  @override
  int get productId => sale.productId;

  /// The sale value given back.
  @override
  Money get amount => sale.unitPrice * saleReturn.quantity;
  @override
  Iterable<String?> get searchTexts => [saleReturn.note, sale.customerName];
}

final class AdjustmentEntry extends RecordEntry {
  AdjustmentEntry(this.adjustment, {required this.value});

  final StockAdjustment adjustment;

  /// Value change at cost; negative = loss.
  final Money value;

  @override
  RecordKind get kind => RecordKind.adjustment;
  @override
  int get id => adjustment.id;
  @override
  CalendarDate get date => adjustment.date;
  @override
  DateTime get createdAt => adjustment.createdAt;
  @override
  int get productId => adjustment.productId;
  @override
  Money get amount => value;
  @override
  Iterable<String?> get searchTexts => [adjustment.note];
}

final class PaymentEntry extends RecordEntry {
  PaymentEntry(this.payment, this.sale);

  final DebtPayment payment;
  final Sale sale;

  @override
  RecordKind get kind => RecordKind.payment;
  @override
  int get id => payment.id;
  @override
  CalendarDate get date => payment.date;
  @override
  DateTime get createdAt => payment.createdAt;
  @override
  int get productId => sale.productId;
  @override
  Money get amount => payment.amount;
  @override
  Iterable<String?> get searchTexts => [sale.customerName];
}

final class ExpenseEntry extends RecordEntry {
  ExpenseEntry(this.expense, this.category);

  final Expense expense;

  /// `null` only for a category the book doesn't have.
  final ExpenseCategory? category;

  @override
  RecordKind get kind => RecordKind.expense;
  @override
  int get id => expense.id;
  @override
  CalendarDate get date => expense.date;
  @override
  DateTime get createdAt => expense.createdAt;
  @override
  int? get productId => null;
  @override
  Money get amount => expense.amount;
  @override
  Iterable<String?> get searchTexts => [expense.note];
}

/// Every dated record of one book snapshot, newest first (date, then entry
/// order). Built once per snapshot, on first use.
final class RecordFeed {
  RecordFeed._(this.entries);

  factory RecordFeed.build(Book book, Ledger ledger) {
    final sales = {for (final s in book.sales) s.id: s};
    final returned = <int, int>{};
    for (final r in book.returns) {
      returned[r.saleId] = (returned[r.saleId] ?? 0) + r.quantity;
    }
    final categories = {for (final c in book.expenseCategories) c.id: c};
    final entries = <RecordEntry>[
      for (final s in book.sales)
        SaleEntry(
          s,
          cost: ledger.saleCost(s.id),
          returnedQuantity: returned[s.id] ?? 0,
        ),
      for (final p in book.purchases) PurchaseEntry(p),
      // The database keeps returns and payments tied to an existing sale;
      // an orphan (impossible there) is left out rather than shown wrong.
      for (final r in book.returns)
        if (sales[r.saleId] case final sale?) ReturnEntry(r, sale),
      for (final a in book.adjustments)
        AdjustmentEntry(a, value: ledger.adjustmentValue(a.id)),
      for (final p in book.payments)
        if (sales[p.saleId] case final sale?) PaymentEntry(p, sale),
      for (final e in book.expenses) ExpenseEntry(e, categories[e.categoryId]),
    ]..sort(compareNewestFirst);
    return RecordFeed._(List.unmodifiable(entries));
  }

  static final RecordFeed empty = RecordFeed._(const []);

  /// Newest first.
  final List<RecordEntry> entries;

  /// Date of the oldest record.
  CalendarDate? get firstDate => entries.isEmpty ? null : entries.last.date;

  /// Records dated [date], newest first.
  List<RecordEntry> on(CalendarDate date) => [
    for (final e in entries)
      if (e.date == date) e,
  ];

  /// Records of [month], newest first.
  List<RecordEntry> inMonth(YearMonth month) => [
    for (final e in entries)
      if (month.contains(e.date)) e,
  ];

  /// Months that have records, newest first.
  List<YearMonth> get months {
    final result = <YearMonth>[];
    for (final e in entries) {
      final month = e.date.yearMonth;
      if (result.isEmpty || result.last != month) result.add(month);
    }
    return result;
  }
}

/// Date, then entry time, then kind, then id — all descending. Records with
/// the same entry time were written together (a sale and the payment taken
/// with it): the kind puts the payment after its sale, so it shows above the
/// sale here and below it oldest first (CSV). Ids only order records of one
/// kind (they come from different tables).
int compareNewestFirst(RecordEntry a, RecordEntry b) {
  var c = b.date.compareTo(a.date);
  if (c != 0) return c;
  c = b.createdAt.compareTo(a.createdAt);
  if (c != 0) return c;
  c = b.kind.index.compareTo(a.kind.index);
  return c != 0 ? c : b.id.compareTo(a.id);
}

/// What History shows (spec §5.4: type, product, period, search). Periods
/// are months — months are how the whole app looks at dates (spec §4.1).
final class RecordFilter extends Equatable {
  const RecordFilter({
    this.kind,
    this.productId,
    this.month,
    this.needsReviewOnly = false,
    this.query = '',
  });

  final RecordKind? kind;
  final int? productId;
  final YearMonth? month;

  /// Only sales that need checking (spec §4.7.2).
  final bool needsReviewOnly;
  final String query;

  /// No filter set and nothing typed.
  bool get isEmpty =>
      kind == null &&
      productId == null &&
      month == null &&
      !needsReviewOnly &&
      nameKey(query).isEmpty;

  /// Filters other than the search text are set.
  bool get hasFilters =>
      kind != null || productId != null || month != null || needsReviewOnly;

  RecordFilter copyWith({
    RecordKind? Function()? kind,
    int? Function()? productId,
    YearMonth? Function()? month,
    bool? needsReviewOnly,
    String? query,
  }) => RecordFilter(
    kind: kind == null ? this.kind : kind(),
    productId: productId == null ? this.productId : productId(),
    month: month == null ? this.month : month(),
    needsReviewOnly: needsReviewOnly ?? this.needsReviewOnly,
    query: query ?? this.query,
  );

  /// Keeps the search text, clears the rest.
  RecordFilter cleared() => RecordFilter(query: query);

  @override
  List<Object?> get props => [kind, productId, month, needsReviewOnly, query];
}

/// The [entries] matching [filter], in their order. The search text matches
/// (case-, apostrophe- and `ё`-insensitive) the product's name or code, the
/// customer, supplier, channel or note, and the expense category's name as
/// [categoryName] shows it.
List<RecordEntry> filterRecords(
  List<RecordEntry> entries,
  RecordFilter filter, {
  required Iterable<Product> products,
  required Iterable<ExpenseCategory> categories,
  required String Function(ExpenseCategory category) categoryName,
}) {
  if (filter.isEmpty) return entries;
  final query = nameKey(filter.query);
  final productHits = <int>{};
  final categoryHits = <int>{};
  if (query.isNotEmpty) {
    for (final p in products) {
      if (nameKey(p.name).contains(query) ||
          (p.sku != null && nameKey(p.sku!).contains(query))) {
        productHits.add(p.id);
      }
    }
    for (final c in categories) {
      if (nameKey(categoryName(c)).contains(query)) categoryHits.add(c.id);
    }
  }

  bool matches(RecordEntry e) {
    if (filter.kind != null && e.kind != filter.kind) return false;
    if (filter.productId != null && e.productId != filter.productId) {
      return false;
    }
    if (filter.month != null && !filter.month!.contains(e.date)) return false;
    if (filter.needsReviewOnly && !(e is SaleEntry && e.needsReview)) {
      return false;
    }
    if (query.isEmpty) return true;
    if (productHits.contains(e.productId)) return true;
    if (e is ExpenseEntry && categoryHits.contains(e.expense.categoryId)) {
      return true;
    }
    return e.searchKey.contains(query);
  }

  return [
    for (final e in entries)
      if (matches(e)) e,
  ];
}
