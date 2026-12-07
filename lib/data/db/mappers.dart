import 'package:sotuv_daftari/data/db/app_database.dart';
import 'package:sotuv_daftari/domain/entities/app_settings.dart';
import 'package:sotuv_daftari/domain/entities/debt_payment.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/entities/product.dart';
import 'package:sotuv_daftari/domain/entities/purchase.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/sale_return.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';

// Row ↔ entity mapping. Drift row classes stay inside `data/`; the rest of
// the app only sees domain entities.

extension ProductRowMapping on ProductRow {
  Product toEntity() => Product(
    id: id,
    name: name,
    sku: sku,
    minStock: minStock,
    isArchived: isArchived,
    createdAt: createdAt,
  );
}

extension PurchaseRowMapping on PurchaseRow {
  Purchase toEntity() => Purchase(
    id: id,
    productId: productId,
    quantity: quantity,
    unitPrice: unitPrice,
    date: date,
    note: note,
    supplier: supplier,
    isOpeningStock: isOpeningStock,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

extension SaleRowMapping on SaleRow {
  Sale toEntity() => Sale(
    id: id,
    productId: productId,
    quantity: quantity,
    unitPrice: unitPrice,
    date: date,
    paymentStatus: paymentStatus,
    channel: channel,
    customerName: customerName,
    dueDate: dueDate,
    note: note,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

extension DebtPaymentRowMapping on DebtPaymentRow {
  DebtPayment toEntity() => DebtPayment(
    id: id,
    saleId: saleId,
    amount: amount,
    date: date,
    createdAt: createdAt,
  );
}

extension SaleReturnRowMapping on SaleReturnRow {
  SaleReturn toEntity() => SaleReturn(
    id: id,
    saleId: saleId,
    quantity: quantity,
    date: date,
    note: note,
    createdAt: createdAt,
  );
}

extension StockAdjustmentRowMapping on StockAdjustmentRow {
  StockAdjustment toEntity() => StockAdjustment(
    id: id,
    productId: productId,
    quantityDelta: quantityDelta,
    reason: reason,
    date: date,
    note: note,
    createdAt: createdAt,
  );
}

extension ExpenseCategoryRowMapping on ExpenseCategoryRow {
  ExpenseCategory toEntity() => ExpenseCategory(
    id: id,
    systemKey: systemKey,
    customName: customName,
    isArchived: isArchived,
  );
}

extension ExpenseRowMapping on ExpenseRow {
  Expense toEntity() => Expense(
    id: id,
    amount: amount,
    categoryId: categoryId,
    date: date,
    note: note,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

extension AppSettingsRowMapping on AppSettingsRow {
  AppSettings toEntity() => AppSettings(
    currencyCode: currencyCode,
    currencySymbol: currencySymbol,
    languageCode: languageCode,
    lastBackupAt: lastBackupAt,
    reopenedMonth: reopenedMonth,
    remindersEnabled: remindersEnabled,
    onboardingDone: onboardingDone,
  );
}
