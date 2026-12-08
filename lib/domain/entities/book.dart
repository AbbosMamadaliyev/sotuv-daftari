import 'package:sotuv_daftari/domain/entities/debt_payment.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/entities/product.dart';
import 'package:sotuv_daftari/domain/entities/purchase.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/sale_return.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';

/// Every record of the shop, read in one consistent snapshot. Months are only
/// a filter over dates (spec §4.1), so dashboards, stock and debts are all
/// derived from a [Book] with the pure functions in `domain/`.
///
/// Lists are unmodifiable and ordered by id. Equality is identity: a new
/// snapshot is a new object (comparing 50k records deeply would be wasted
/// work).
final class Book {
  Book({
    required List<Product> products,
    required List<Purchase> purchases,
    required List<Sale> sales,
    required List<SaleReturn> returns,
    required List<StockAdjustment> adjustments,
    required List<DebtPayment> payments,
    required List<ExpenseCategory> expenseCategories,
    required List<Expense> expenses,
  }) : products = List.unmodifiable(products),
       purchases = List.unmodifiable(purchases),
       sales = List.unmodifiable(sales),
       returns = List.unmodifiable(returns),
       adjustments = List.unmodifiable(adjustments),
       payments = List.unmodifiable(payments),
       expenseCategories = List.unmodifiable(expenseCategories),
       expenses = List.unmodifiable(expenses);

  const Book._raw({
    required this.products,
    required this.purchases,
    required this.sales,
    required this.returns,
    required this.adjustments,
    required this.payments,
    required this.expenseCategories,
    required this.expenses,
  });

  static final Book empty = Book(
    products: const [],
    purchases: const [],
    sales: const [],
    returns: const [],
    adjustments: const [],
    payments: const [],
    expenseCategories: const [],
    expenses: const [],
  );

  final List<Product> products;
  final List<Purchase> purchases;
  final List<Sale> sales;
  final List<SaleReturn> returns;
  final List<StockAdjustment> adjustments;
  final List<DebtPayment> payments;
  final List<ExpenseCategory> expenseCategories;
  final List<Expense> expenses;

  /// A new snapshot with the given lists replaced; the others are shared with
  /// this one (they are unmodifiable, so sharing is safe and copy-free).
  Book copyWith({
    List<Product>? products,
    List<Purchase>? purchases,
    List<Sale>? sales,
    List<SaleReturn>? returns,
    List<StockAdjustment>? adjustments,
    List<DebtPayment>? payments,
    List<ExpenseCategory>? expenseCategories,
    List<Expense>? expenses,
  }) => Book._raw(
    products: products == null ? this.products : List.unmodifiable(products),
    purchases: purchases == null
        ? this.purchases
        : List.unmodifiable(purchases),
    sales: sales == null ? this.sales : List.unmodifiable(sales),
    returns: returns == null ? this.returns : List.unmodifiable(returns),
    adjustments: adjustments == null
        ? this.adjustments
        : List.unmodifiable(adjustments),
    payments: payments == null ? this.payments : List.unmodifiable(payments),
    expenseCategories: expenseCategories == null
        ? this.expenseCategories
        : List.unmodifiable(expenseCategories),
    expenses: expenses == null ? this.expenses : List.unmodifiable(expenses),
  );

  /// No products and no records. Expense categories don't count: every book
  /// starts with the default ones.
  bool get isEmpty => products.isEmpty && recordCount == 0;

  /// Number of dated records (everything except products and categories).
  int get recordCount =>
      purchases.length +
      sales.length +
      returns.length +
      adjustments.length +
      payments.length +
      expenses.length;
}
