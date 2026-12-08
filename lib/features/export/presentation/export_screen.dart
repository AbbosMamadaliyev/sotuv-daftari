import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/backup/backup_controller.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/today/today_cubit.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/format/month_title.dart';
import 'package:sotuv_daftari/data/backup/month_csv.dart';
import 'package:sotuv_daftari/data/platform/device_files.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/records/record_feed.dart';
import 'package:sotuv_daftari/features/records/presentation/record_text.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Export to Excel (spec §5.8, §4.7.10), from More: every month that has
/// records, newest first; tapping one shares its CSV.
class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  /// One share sheet at a time.
  bool _sharing = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = context.watch<BookCubit>().state.data;
    final c = context.colors;
    final counts = <YearMonth, int>{};
    for (final entry in data?.records.entries ?? const <RecordEntry>[]) {
      final month = entry.date.yearMonth;
      counts[month] = (counts[month] ?? 0) + 1;
    }
    final months = counts.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        children: [
          ScreenHeader(l10n.sectionExport),
          if (data != null && months.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s32),
              child: EmptyState(
                icon: AppIcons.csv,
                title: l10n.exportEmptyTitle,
                message: l10n.exportEmptyBody,
              ),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                0,
                AppSpacing.gutter,
                AppSpacing.s8,
              ),
              child: Text(
                l10n.exportIntro,
                style: context.type.callout.copyWith(color: c.textSecondary),
              ),
            ),
            for (final (i, month) in months.indexed)
              AppListRow(
                icon: AppIcons.csv,
                label: formatMonthTitle(month, l10n.localeName),
                value: l10n.exportRecordCount(counts[month]!),
                trailingIcon: AppIcons.share,
                divider: i < months.length - 1,
                onTap: data == null ? null : () => _share(data, month),
              ),
          ],
          const SizedBox(height: AppSpacing.s32),
        ],
      ),
    );
  }

  Future<void> _share(BookData data, YearMonth month) async {
    if (_sharing) return;
    _sharing = true;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final files = context.read<DeviceFiles>();
    final today = context.read<TodayCubit>().state;
    final title = formatMonthTitle(month, l10n.localeName);
    try {
      final csv = buildMonthCsv(
        entries: data.records.inMonth(month),
        summary: data.summaryOf(month, today),
        ledger: data.ledger,
        productOf: data.catalog.product,
        labels: monthCsvLabels(
          l10n,
          title: l10n.csvTitle(title, data.settings.currencySymbol),
        ),
      );
      await files.share(
        fileName: monthCsvFileName(month.year, month.month),
        mimeType: 'text/csv',
        bytes: utf8.encode(csv),
        title: l10n.exportShareTitle(title),
      );
    } on Object catch (error, stack) {
      debugPrint('[export] CSV failed: $error\n$stack');
      showMessageSnackBarOn(messenger, l10n.exportFailed);
    } finally {
      _sharing = false;
    }
  }
}

/// The month CSV's words in the app language.
MonthCsvLabels monthCsvLabels(AppLocalizations l10n, {required String title}) =>
    MonthCsvLabels(
      title: title,
      sales: l10n.statSales,
      costOfSold: l10n.csvCostOfSold,
      stockCorrections: l10n.csvStockCorrections,
      profit: l10n.statProfit,
      expenses: l10n.statExpenses,
      netProfit: l10n.statNetProfit,
      bought: l10n.statBought,
      stockLeft: l10n.statStockLeft,
      date: l10n.fieldDate,
      type: l10n.csvType,
      product: l10n.fieldProduct,
      code: l10n.csvCode,
      quantity: l10n.fieldQuantity,
      price: l10n.csvPrice,
      amount: l10n.fieldAmount,
      cost: l10n.csvCost,
      customerOrSupplier: l10n.csvCustomerOrSupplier,
      channel: l10n.fieldChannel,
      payment: l10n.csvPayment,
      dueDate: l10n.fieldDueDate,
      category: l10n.fieldCategory,
      note: l10n.fieldNote,
      paid: l10n.csvPaid,
      owed: l10n.fieldOwed,
      typeOf: (entry) => switch (entry) {
        PurchaseEntry(:final purchase) when purchase.isOpeningStock =>
          l10n.fieldOpeningStock,
        AdjustmentEntry(:final adjustment) => [
          l10n.historyAdjustment,
          adjustmentReasonText(l10n, adjustment.reason),
        ].join(': '),
        _ => recordKindLabel(l10n, entry.kind),
      },
      categoryName: (category) => expenseCategoryName(l10n, category),
    );
