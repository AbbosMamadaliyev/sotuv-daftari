import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/entities/product.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/ledger/ledger.dart';
import 'package:sotuv_daftari/domain/records/record_feed.dart';
import 'package:sotuv_daftari/domain/reports/month_summary.dart';

/// Words of the month CSV in the app language.
final class MonthCsvLabels {
  const MonthCsvLabels({
    required this.title,
    required this.sales,
    required this.costOfSold,
    required this.stockCorrections,
    required this.profit,
    required this.expenses,
    required this.netProfit,
    required this.bought,
    required this.stockLeft,
    required this.date,
    required this.type,
    required this.product,
    required this.code,
    required this.quantity,
    required this.price,
    required this.amount,
    required this.cost,
    required this.customerOrSupplier,
    required this.channel,
    required this.payment,
    required this.dueDate,
    required this.category,
    required this.note,
    required this.paid,
    required this.owed,
    required this.typeOf,
    required this.categoryName,
  });

  /// First line: "Sotuv daftari — Dekabr 2026 (soʻm)".
  final String title;

  // The month's numbers (spec §4.3).
  final String sales;
  final String costOfSold;
  final String stockCorrections;

  /// Also the per-record profit column.
  final String profit;
  final String expenses;
  final String netProfit;
  final String bought;
  final String stockLeft;

  // Column headers.
  final String date;
  final String type;
  final String product;
  final String code;
  final String quantity;
  final String price;
  final String amount;
  final String cost;
  final String customerOrSupplier;
  final String channel;
  final String payment;
  final String dueDate;
  final String category;
  final String note;

  // Values.
  final String paid;
  final String owed;

  /// "Sold", "Opening stock", "Stock correction: damaged", …
  final String Function(RecordEntry entry) typeOf;
  final String Function(ExpenseCategory category) categoryName;
}

/// A month's records as a CSV table for Excel in uz/ru locales (spec
/// §4.7.10): UTF-8 with BOM, `;` between fields, decimal comma, no thousands
/// separators, CRLF line ends.
///
/// The file starts with the month's numbers, then an empty line, then one
/// row per record, oldest first. Amounts are signed the way they move the
/// month: returns are negative (sales given back), a stock correction's
/// amount is its value at cost (a loss is negative). The profit column adds
/// up to the month's profit; expenses then give the net profit.
String buildMonthCsv({
  required List<RecordEntry> entries,
  required MonthSummary summary,
  required Ledger ledger,
  required Product? Function(int id) productOf,
  required MonthCsvLabels labels,
}) {
  final lines = <List<String>>[
    [_text(labels.title)],
    [_text(labels.sales), _money(summary.sales)],
    [_text(labels.costOfSold), _money(summary.costOfSold)],
    if (!summary.netLosses.isZero)
      [_text(labels.stockCorrections), _money(-summary.netLosses)],
    [_text(labels.profit), _money(summary.profit)],
    [_text(labels.expenses), _money(summary.expenses)],
    [_text(labels.netProfit), _money(summary.netProfit)],
    [_text(labels.bought), _money(summary.bought)],
    [_text(labels.stockLeft), _money(summary.stockLeft.value)],
    [],
    [
      labels.date,
      labels.type,
      labels.product,
      labels.code,
      labels.quantity,
      labels.price,
      labels.amount,
      labels.cost,
      labels.profit,
      labels.customerOrSupplier,
      labels.channel,
      labels.payment,
      labels.dueDate,
      labels.category,
      labels.note,
    ].map(_text).toList(),
  ];

  // Oldest first, as a paper notebook reads.
  for (final entry in entries.reversed) {
    final product = entry.productId == null
        ? null
        : productOf(entry.productId!);
    final row = _Row(
      date: entry.date,
      type: labels.typeOf(entry),
      product: product?.name,
      code: product?.sku,
    );
    switch (entry) {
      case SaleEntry(:final sale, :final cost):
        row
          ..quantity = sale.quantity
          ..price = sale.unitPrice
          ..amount = sale.total
          ..cost = cost?.cost
          ..profit = cost == null ? null : sale.total - cost.cost
          ..party = sale.customerName
          ..channel = sale.channel
          ..payment = sale.paymentStatus == PaymentStatus.owed
              ? labels.owed
              : labels.paid
          ..dueDate = sale.dueDate
          ..note = sale.note;
      case PurchaseEntry(:final purchase):
        row
          ..quantity = purchase.quantity
          ..price = purchase.unitPrice
          ..amount = purchase.total
          ..party = purchase.supplier
          ..note = purchase.note;
      case ReturnEntry(:final saleReturn, :final sale):
        final value = sale.unitPrice * saleReturn.quantity;
        final restored = ledger.returnCost(saleReturn.id);
        row
          ..quantity = saleReturn.quantity
          ..price = sale.unitPrice
          ..amount = -value
          ..cost = -restored
          ..profit = restored - value
          ..party = sale.customerName
          ..note = saleReturn.note;
      case AdjustmentEntry(:final adjustment, :final value):
        row
          ..quantity = adjustment.quantityDelta
          ..amount = value
          ..profit = value
          ..note = adjustment.note;
      case PaymentEntry(:final payment, :final sale):
        row
          ..amount = payment.amount
          ..party = sale.customerName;
      case ExpenseEntry(:final expense, :final category):
        row
          ..amount = expense.amount
          ..category = category == null ? null : labels.categoryName(category)
          ..note = expense.note;
    }
    lines.add(row.fields());
  }

  final body = lines.map((fields) => fields.join(';')).join('\r\n');
  return '﻿$body\r\n';
}

final class _Row {
  _Row({required this.date, required this.type, this.product, this.code});

  final CalendarDate date;
  final String type;
  final String? product;
  final String? code;
  int? quantity;
  Money? price;
  Money? amount;
  Money? cost;
  Money? profit;
  String? party;
  String? channel;
  String? payment;
  CalendarDate? dueDate;
  String? category;
  String? note;

  List<String> fields() => [
    _date(date),
    _text(type),
    _text(product),
    _text(code),
    quantity?.toString() ?? '',
    _money(price),
    _money(amount),
    _money(cost),
    _money(profit),
    _text(party),
    _text(channel),
    _text(payment),
    _date(dueDate),
    _text(category),
    _text(note),
  ];
}

/// "08.12.2026" — Excel reads it as a date in uz/ru locales.
String _date(CalendarDate? date) {
  if (date == null) return '';
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(date.day)}.${two(date.month)}.${date.year}';
}

/// "1500000", "12,50", "-3,25" — decimals only when there is a fraction,
/// an ASCII minus (Excel doesn't read "−").
String _money(Money? amount) {
  if (amount == null) return '';
  final minor = amount.minorUnits;
  final abs = minor.abs();
  final whole = abs ~/ Money.minorPerMajor;
  final fraction = abs % Money.minorPerMajor;
  final sign = minor < 0 ? '-' : '';
  if (fraction == 0) return '$sign$whole';
  return '$sign$whole,${fraction.toString().padLeft(2, '0')}';
}

/// Free text as one CSV field: quoted when it holds `;`, a quote or a line
/// break; text Excel would run as a formula (starting with = + - @) gets a
/// leading apostrophe.
String _text(String? value) {
  if (value == null || value.isEmpty) return '';
  var text = value;
  if (_formulaStart.hasMatch(text)) text = "'$text";
  if (_needsQuotes.hasMatch(text)) {
    text = '"${text.replaceAll('"', '""')}"';
  }
  return text;
}

final RegExp _formulaStart = RegExp(r'^[=+\-@\t\r]');
final RegExp _needsQuotes = RegExp(r'[;"\r\n]|^\s|\s$');
