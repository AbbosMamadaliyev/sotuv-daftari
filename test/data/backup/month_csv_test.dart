import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/data/backup/month_csv.dart';
import 'package:sotuv_daftari/domain/entities/book.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/entities/product.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';
import 'package:sotuv_daftari/domain/ledger/ledger.dart';
import 'package:sotuv_daftari/domain/records/record_feed.dart';
import 'package:sotuv_daftari/domain/reports/month_summary.dart';

import '../../domain/fixtures.dart';

final MonthCsvLabels labels = MonthCsvLabels(
  title: 'Sotuv daftari — December 2026 (soʻm)',
  sales: 'Sales',
  costOfSold: 'Cost of goods sold',
  stockCorrections: 'Stock corrections',
  profit: 'Profit',
  expenses: 'Expenses',
  netProfit: 'Net profit',
  bought: 'Bought',
  stockLeft: 'Stock left',
  date: 'Date',
  type: 'Type',
  product: 'Product',
  code: 'Code',
  quantity: 'Quantity',
  price: 'Price',
  amount: 'Amount',
  cost: 'Cost',
  customerOrSupplier: 'Customer / supplier',
  channel: 'Where sold',
  payment: 'Payment',
  dueDate: 'Pay by',
  category: 'Category',
  note: 'Note',
  paid: 'Paid',
  owed: 'On credit',
  typeOf: (entry) => switch (entry) {
    PurchaseEntry(:final purchase) when purchase.isOpeningStock =>
      'Opening stock',
    AdjustmentEntry(:final adjustment) =>
      'Stock correction: ${adjustment.reason.name}',
    _ => entry.kind.name,
  },
  categoryName: (c) => c.customName ?? c.systemKey!.name,
);

void main() {
  final fx = Fx();
  final products = [
    Product(id: 1, name: 'Daftar', sku: 'D-48', createdAt: DateTime.utc(2026)),
    Product(id: 2, name: '=SUM(A1)', createdAt: DateTime.utc(2026)),
    Product(id: 3, name: '-10% chegirma', createdAt: DateTime.utc(2026)),
  ];
  final opening = fx.buy(1, 3, m(10000), d(2026, 11, 20), opening: true);
  final bought = fx.buy(
    1,
    3,
    m(13000),
    d(2026, 12, 1),
    supplier: 'Chorsu',
    note: 'Narx "yangi"; ikkinchi\nqator',
  );
  final owed = fx.sell(
    1,
    2,
    m(16000),
    d(2026, 12, 2),
    owed: true,
    customer: 'Ali aka',
    due: d(2026, 12, 20),
    channel: 'Telegram',
  );
  final paid = fx.sell(2, 1, const Money(1250), d(2026, 12, 3)); // never bought
  final book = Book.empty.copyWith(
    products: products,
    purchases: [opening, bought, fx.buy(3, 1, m(5), d(2026, 12, 4))],
    sales: [owed, paid],
    returns: [fx.ret(owed, 1, d(2026, 12, 5))],
    adjustments: [
      fx.adj(1, -1, d(2026, 12, 6), reason: AdjustmentReason.damaged),
    ],
    payments: [fx.pay(owed, m(5000), d(2026, 12, 7))],
    expenseCategories: const [
      ExpenseCategory(id: 1, systemKey: ExpenseCategoryKey.delivery),
    ],
    expenses: [fx.expense(m(7000), d(2026, 12, 7), note: 'Taksi')],
  );
  final ledger = Ledger.compute(
    purchases: book.purchases,
    sales: book.sales,
    returns: book.returns,
    adjustments: book.adjustments,
  );
  final summary = summarizeMonth(
    month: YearMonth(2026, 12),
    today: d(2026, 12, 7),
    ledger: ledger,
    sales: book.sales,
    purchases: book.purchases,
    returns: book.returns,
    adjustments: book.adjustments,
    expenses: book.expenses,
  );
  final csv = buildMonthCsv(
    entries: RecordFeed.build(book, ledger).inMonth(YearMonth(2026, 12)),
    summary: summary,
    ledger: ledger,
    productOf: (id) => products.firstWhere((p) => p.id == id),
    labels: labels,
  );

  test('Excel-friendly: BOM, semicolons, CRLF', () {
    expect(csv.startsWith('﻿'), isTrue);
    expect(csv.endsWith('\r\n'), isTrue);
    // Line breaks only as CRLF, except the one inside the quoted note.
    expect(csv.replaceAll('\r\n', '').contains('\r'), isFalse);
    expect('\n'.allMatches(csv).length - '\r\n'.allMatches(csv).length, 1);
  });

  // Fields of each line (the quoted note holds a line break).
  final lines = csv.substring(1).split('\r\n');

  test('the month first: its numbers, then the table', () {
    const header =
        'Date;Type;Product;Code;Quantity;Price;Amount;Cost;Profit;'
        'Customer / supplier;Where sold;Payment;Pay by;Category;Note';
    expect(lines.take(11).toList(), [
      'Sotuv daftari — December 2026 (soʻm)',
      // 32 000 + 12,50 − 16 000 returned.
      'Sales;16012,50',
      // 23 000 (2 of 6 at 69 000) − 11 500 restored by the return.
      'Cost of goods sold;11500',
      // One damaged piece at the average 57 500 ÷ 5.
      'Stock corrections;-11500',
      'Profit;-6987,50',
      'Expenses;7000',
      'Net profit;-13987,50',
      // Opening stock is not "bought".
      'Bought;39005',
      // Daftar 4 × 11 500 + 1 × 5; the oversold product isn't subtracted.
      'Stock left;46005',
      '',
      header,
    ]);
    expect(summary.profit, const Money(-698750));
  });

  test('one row per record, oldest first, signed as it moves the month', () {
    const purchase =
        '01.12.2026;purchase;Daftar;D-48;3;13000;39000;;;Chorsu;;;;;'
        '"Narx ""yangi""; ikkinchi\nqator"';
    const owedSale =
        '02.12.2026;sale;Daftar;D-48;2;16000;32000;23000;9000;Ali aka;'
        'Telegram;On credit;20.12.2026;;';
    const saleReturn =
        '05.12.2026;saleReturn;Daftar;D-48;1;16000;-16000;-11500;-4500;'
        'Ali aka;;;;;';
    expect(lines.skip(11).toList(), [
      purchase,
      owedSale,
      // Never bought: cost 0 (needs checking), the whole price is profit.
      "03.12.2026;sale;'=SUM(A1);;1;12,50;12,50;0;12,50;;;Paid;;;",
      "04.12.2026;purchase;'-10% chegirma;;1;5;5;;;;;;;;",
      saleReturn,
      '06.12.2026;Stock correction: damaged;Daftar;D-48;-1;;-11500;;-11500;;;;;;',
      '07.12.2026;payment;Daftar;D-48;;;5000;;;Ali aka;;;;;',
      '07.12.2026;expense;;;;;7000;;;;;;;delivery;Taksi',
      '',
    ]);
  });

  test('the profit column adds up to the month\'s profit', () {
    var total = 0;
    for (final line in lines.skip(11)) {
      final fields = line.split(';');
      if (fields.length < 9 || fields[8].isEmpty) continue;
      final value = fields[8].replaceAll(',', '.');
      total += (double.parse(value) * 100).round();
    }
    expect(total, summary.profit.minorUnits);
  });

  test('a month without corrections has no corrections line', () {
    final quiet = buildMonthCsv(
      entries: const [],
      summary: summarizeMonth(
        month: YearMonth(2026, 10),
        today: d(2026, 12, 7),
        ledger: ledger,
        sales: book.sales,
        purchases: book.purchases,
        returns: book.returns,
        adjustments: book.adjustments,
        expenses: book.expenses,
      ),
      ledger: ledger,
      productOf: (_) => null,
      labels: labels,
    );
    expect(quiet.contains('Stock corrections'), isFalse);
    // Title + 7 numbers, the blank line, the header, the final line end.
    expect(quiet.split('\r\n'), hasLength(11));
  });
}
