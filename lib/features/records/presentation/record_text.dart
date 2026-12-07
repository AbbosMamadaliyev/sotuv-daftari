import 'package:flutter/widgets.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/app_format.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';
import 'package:sotuv_daftari/domain/records/record_feed.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// What a record row shows (History, the dashboard list).
final class RecordRowText {
  const RecordRowText({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.amount,
    this.tone = AmountTone.neutral,
    this.needsReview = false,
  });

  final IconData icon;

  /// The product, the paying customer or the expense category.
  final String title;

  /// Type and details: "Sold · 2 pcs × 15 000 · On credit: Ali".
  final String subtitle;
  final String amount;
  final AmountTone tone;
  final bool needsReview;

  /// "Cup · 30 000 soʻm" — for "Deleted: …".
  String get summary => '$title · $amount';
}

/// Row texts of [entry] in the app language and currency. Rows name the
/// product (or the paying customer, or the expense category) and start the
/// detail line with the type; with [forProduct] (the product's own history)
/// the type is the title instead.
RecordRowText describeRecord(
  RecordEntry entry,
  BookData data,
  AppFormat format, {
  bool forProduct = false,
}) {
  final l10n = format.l10n;
  String productName(int id) => data.catalog.product(id)?.name ?? '—';
  String times(int quantity, String price) =>
      '${format.pieces(quantity)} × $price';

  final (icon, type, name, details) = switch (entry) {
    SaleEntry(:final sale) => (
      AppIcons.sold,
      l10n.recordSold,
      productName(sale.productId),
      [
        times(sale.quantity, format.moneyNumber(sale.unitPrice)),
        if (sale.isOwed) l10n.recordOwedBy(sale.customerName ?? ''),
      ],
    ),
    PurchaseEntry(:final purchase) => (
      AppIcons.bought,
      purchase.isOpeningStock ? l10n.fieldOpeningStock : l10n.recordBought,
      productName(purchase.productId),
      [
        times(purchase.quantity, format.moneyNumber(purchase.unitPrice)),
        purchase.supplier,
      ],
    ),
    ReturnEntry(:final saleReturn, :final sale) => (
      AppIcons.saleReturn,
      l10n.historyReturn,
      productName(sale.productId),
      [format.pieces(saleReturn.quantity), sale.customerName],
    ),
    AdjustmentEntry(:final adjustment) => (
      AppIcons.adjustment,
      [
        l10n.historyAdjustment,
        adjustmentReasonText(l10n, adjustment.reason),
      ].join(': '),
      productName(adjustment.productId),
      [format.piecesDelta(adjustment.quantityDelta)],
    ),
    PaymentEntry(:final sale) => (
      AppIcons.payment,
      l10n.recordPayment,
      sale.customerName ?? productName(sale.productId),
      [productName(sale.productId)],
    ),
    ExpenseEntry(:final expense, :final category) => (
      AppIcons.expense,
      l10n.recordExpense,
      category == null
          ? l10n.recordExpense
          : expenseCategoryName(l10n, category),
      [expense.note],
    ),
  };
  final withProduct = forProduct && entry.productId != null;
  return RecordRowText(
    icon: icon,
    title: withProduct ? type : name,
    subtitle: [
      if (!withProduct) type,
      ...details,
    ].whereType<String>().where((p) => p.isNotEmpty).join(' · '),
    amount: format.money(entry.amount),
    tone: entry is AdjustmentEntry && entry.amount.isNegative
        ? AmountTone.negative
        : AmountTone.neutral,
    needsReview: entry is SaleEntry && entry.needsReview,
  );
}

/// The name a category shows: the user's own, or the localized default.
String expenseCategoryName(AppLocalizations l10n, ExpenseCategory category) {
  final custom = category.customName;
  if (custom != null) return custom;
  return switch (category.systemKey) {
    ExpenseCategoryKey.delivery => l10n.categoryDelivery,
    ExpenseCategoryKey.packaging => l10n.categoryPackaging,
    ExpenseCategoryKey.ads => l10n.categoryAds,
    ExpenseCategoryKey.marketplaceFee => l10n.categoryMarketplaceFee,
    ExpenseCategoryKey.rent => l10n.categoryRent,
    ExpenseCategoryKey.other || null => l10n.categoryOther,
  };
}

/// Plain words for an adjustment reason.
String adjustmentReasonText(AppLocalizations l10n, AdjustmentReason reason) =>
    switch (reason) {
      AdjustmentReason.countCorrection => l10n.reasonCountCorrection,
      AdjustmentReason.damaged => l10n.reasonDamaged,
      AdjustmentReason.lost => l10n.reasonLost,
      AdjustmentReason.gift => l10n.reasonGift,
      AdjustmentReason.other => l10n.reasonOther,
    };

/// The type's name (History type filter).
String recordKindLabel(AppLocalizations l10n, RecordKind kind) =>
    switch (kind) {
      RecordKind.sale => l10n.recordSold,
      RecordKind.purchase => l10n.recordBought,
      RecordKind.saleReturn => l10n.historyReturn,
      RecordKind.adjustment => l10n.historyAdjustment,
      RecordKind.payment => l10n.recordPayment,
      RecordKind.expense => l10n.recordExpense,
    };

IconData recordKindIcon(RecordKind kind) => switch (kind) {
  RecordKind.sale => AppIcons.sold,
  RecordKind.purchase => AppIcons.bought,
  RecordKind.saleReturn => AppIcons.saleReturn,
  RecordKind.adjustment => AppIcons.adjustment,
  RecordKind.payment => AppIcons.payment,
  RecordKind.expense => AppIcons.expense,
};

/// "Daftar" and "2 pcs × 15 000 · 3 December" — a sale as forms and the
/// Owed pages name it.
(String title, String details) describeSale(
  Sale sale,
  BookData data,
  AppFormat format,
  CalendarDate today,
) => (
  data.catalog.product(sale.productId)?.name ?? '—',
  [
    '${format.pieces(sale.quantity)} × ${format.moneyNumber(sale.unitPrice)}',
    format.date(sale.date, today),
  ].join(' · '),
);
