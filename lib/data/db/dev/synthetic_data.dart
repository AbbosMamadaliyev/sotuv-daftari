import 'dart:math';

import 'package:drift/drift.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/core/text/name_key.dart';
import 'package:sotuv_daftari/data/db/app_database.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';

/// DEV TOOL (PLAN.md 3.5): fills an empty [db] with [records] realistic
/// synthetic records spread over the two years before [today] — for
/// performance measurements and manual testing, never for user data.
///
/// Mix: 20 % purchases, 66 % sales (15 % of them owed), 2 % returns,
/// 2 % stock adjustments, 4 % debt payments, 6 % expenses; 300 products,
/// 40 customers. Deterministic for a given [seed].
Future<void> seedSyntheticData(
  AppDatabase db, {
  required int records,
  required CalendarDate today,
  int seed = 7,
}) async {
  final random = Random(seed);
  const productCount = 300;
  const customerCount = 40;
  const spanDays = 730;
  final start = today.addDays(-spanDays);
  final baseTime = DateTime.utc(today.year - 2);

  final basePrice = [
    for (var i = 0; i < productCount; i++)
      Money.major(1000 * (1 + random.nextInt(500))),
  ];
  final products = [
    for (var i = 0; i < productCount; i++)
      ProductsCompanion.insert(
        id: Value(i + 1),
        name: 'Item ${(i + 1).toString().padLeft(3, '0')}',
        nameKey: nameKey('Item ${(i + 1).toString().padLeft(3, '0')}'),
        minStock: Value(i.isEven ? 5 : null),
        createdAt: baseTime,
      ),
  ];

  final purchases = <PurchasesCompanion>[];
  final sales = <SalesCompanion>[];
  final returns = <SaleReturnsCompanion>[];
  final adjustments = <StockAdjustmentsCompanion>[];
  final payments = <DebtPaymentsCompanion>[];
  final expenses = <ExpensesCompanion>[];

  // Sales that can still take a return / a payment.
  final soldQty = <int, int>{};
  final saleDates = <int, CalendarDate>{};
  final salePrice = <int, Money>{};
  final owedSaleIds = <int>[];

  for (var i = 0; i < records; i++) {
    final date = start.addDays(i * spanDays ~/ records);
    final created = baseTime.add(Duration(milliseconds: i));
    // The first [productCount] records are every product's opening stock.
    final opening = i < productCount;
    final product = opening ? i + 1 : 1 + random.nextInt(productCount);
    final roll = random.nextInt(100);
    if (opening || roll < 20) {
      purchases.add(
        PurchasesCompanion.insert(
          productId: product,
          quantity: 5 + random.nextInt(30),
          unitPrice: basePrice[product - 1],
          date: date,
          isOpeningStock: Value(opening),
          createdAt: created,
          updatedAt: created,
        ),
      );
    } else if (roll < 86) {
      final id = sales.length + 1;
      final qty = 1 + random.nextInt(3);
      final price = Money(basePrice[product - 1].minorUnits * 3 ~/ 2);
      final owed = random.nextInt(100) < 15;
      sales.add(
        SalesCompanion.insert(
          id: Value(id),
          productId: product,
          quantity: qty,
          unitPrice: price,
          date: date,
          paymentStatus: owed ? PaymentStatus.owed : PaymentStatus.paid,
          channel: Value(const ['Instagram', 'Telegram', 'Shop'][id % 3]),
          customerName: Value(
            owed ? 'Customer ${1 + random.nextInt(customerCount)}' : null,
          ),
          dueDate: Value(owed ? date.addDays(14) : null),
          createdAt: created,
          updatedAt: created,
        ),
      );
      soldQty[id] = qty;
      saleDates[id] = date;
      salePrice[id] = price;
      if (owed) owedSaleIds.add(id);
    } else if (roll < 88 && sales.isNotEmpty) {
      final saleId = 1 + random.nextInt(sales.length);
      final left = soldQty[saleId]!;
      if (left > 0) {
        returns.add(
          SaleReturnsCompanion.insert(
            saleId: saleId,
            quantity: 1,
            date: CalendarDate.max(saleDates[saleId]!, date),
            createdAt: created,
          ),
        );
        soldQty[saleId] = left - 1;
      }
    } else if (roll < 90) {
      adjustments.add(
        StockAdjustmentsCompanion.insert(
          productId: product,
          quantityDelta: random.nextBool() ? -1 : 1,
          reason: AdjustmentReason
              .values[random.nextInt(AdjustmentReason.values.length)],
          date: date,
          createdAt: created,
        ),
      );
    } else if (roll < 94 && owedSaleIds.isNotEmpty) {
      final saleId = owedSaleIds[random.nextInt(owedSaleIds.length)];
      payments.add(
        DebtPaymentsCompanion.insert(
          saleId: saleId,
          amount: salePrice[saleId]!,
          date: CalendarDate.max(saleDates[saleId]!, date),
          createdAt: created,
        ),
      );
    } else {
      expenses.add(
        ExpensesCompanion.insert(
          amount: Money.major(5000 * (1 + random.nextInt(40))),
          categoryId: 1 + random.nextInt(6),
          date: date,
          createdAt: created,
          updatedAt: created,
        ),
      );
    }
  }

  await db.batch((b) {
    b
      ..insertAll(db.products, products)
      ..insertAll(db.purchases, purchases)
      ..insertAll(db.sales, sales)
      ..insertAll(db.saleReturns, returns)
      ..insertAll(db.stockAdjustments, adjustments)
      ..insertAll(db.debtPayments, payments)
      ..insertAll(db.expenses, expenses);
  });
}
