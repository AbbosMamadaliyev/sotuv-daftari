import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/app_format.dart';
import 'package:sotuv_daftari/app/today/today_cubit.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/text/name_key.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/records/record_feed.dart';
import 'package:sotuv_daftari/domain/reports/debts.dart';
import 'package:sotuv_daftari/domain/reports/owed.dart';
import 'package:sotuv_daftari/features/owed/presentation/owed_sheets.dart';
import 'package:sotuv_daftari/features/records/presentation/record_list.dart';
import 'package:sotuv_daftari/features/records/presentation/record_text.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// One customer (spec §5.6): what they owe and since when, "Record
/// payment" (spread over their oldest sales first), each owed sale with
/// what is left on it (tap → pay that sale), and their payments (tap to
/// edit, swipe to delete with Undo).
class CustomerDebtScreen extends StatelessWidget {
  const CustomerDebtScreen({required this.customerKey, super.key});

  /// `nameKey` of the customer.
  final String customerKey;

  @override
  Widget build(BuildContext context) {
    final data = context.watch<BookCubit>().state.data;
    final today = context.watch<TodayCubit>().state;
    return Scaffold(
      appBar: AppBar(),
      body: data == null
          ? const SizedBox.shrink()
          : _Body(data: data, today: today, customerKey: customerKey),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.data,
    required this.today,
    required this.customerKey,
  });

  final BookData data;
  final CalendarDate today;
  final String customerKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = AppFormat.of(context, data);
    final customer = customerDebt(data.debtsOf(today), customerKey);
    final payments = [
      for (final e in data.records.entries)
        if (e is PaymentEntry &&
            nameKey(e.sale.customerName ?? '') == customerKey)
          e,
    ];
    final name = customer?.name ?? _nameFromPayments(payments);
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: ScreenHeader(name)),
        if (customer == null)
          SliverToBoxAdapter(
            child: EmptyState(
              icon: AppIcons.paid,
              title: l10n.customerPaidUpTitle,
              message: l10n.customerPaidUpBody,
            ),
          )
        else
          ..._debts(context, l10n, format, customer),
        if (payments.isNotEmpty) ...[
          SliverToBoxAdapter(child: ListHeader(l10n.customerPaymentsHeader)),
          // One customer's payments: titled "Payment", with the product.
          RecordSliverList(
            entries: payments,
            data: data,
            dateHeaders: true,
            forProduct: true,
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s32)),
      ],
    );
  }

  String _nameFromPayments(List<PaymentEntry> payments) =>
      payments.firstOrNull?.sale.customerName ?? '';

  List<Widget> _debts(
    BuildContext context,
    AppLocalizations l10n,
    AppFormat format,
    CustomerDebt customer,
  ) {
    final overdue = customer.overdueSince;
    final debts = customer.debts;
    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
        sliver: SliverList.list(
          children: [
            StatPanel(
              rows: [
                [
                  StatTile(
                    label: l10n.customerOwes,
                    value: format.money(customer.outstanding),
                    tone: overdue == null
                        ? AmountTone.neutral
                        : AmountTone.warning,
                    detail: customer.since == null
                        ? null
                        : format.owedSince(customer.since!, today),
                  ),
                  if (!customer.overpaid.isZero)
                    StatTile(
                      label: l10n.statOverpaid,
                      value: format.money(customer.overpaid),
                      detail: l10n.overpaidHint,
                    ),
                ],
              ],
            ),
            if (overdue != null) ...[
              const SizedBox(height: AppSpacing.s12),
              AppBanner(
                tone: BannerTone.warning,
                icon: AppIcons.overdue,
                message: l10n.owedOverdueSince(format.date(overdue, today)),
              ),
            ],
            if (!customer.outstanding.isZero) ...[
              const SizedBox(height: AppSpacing.s16),
              AppButton(
                label: l10n.recordPaymentAction,
                icon: AppIcons.payment,
                onPressed: () => openLumpSumSheet(context, customerKey),
              ),
            ],
          ],
        ),
      ),
      SliverToBoxAdapter(child: ListHeader(l10n.customerSalesHeader)),
      SliverList.builder(
        itemCount: debts.length,
        itemBuilder: (context, i) => _DebtRow(
          debt: debts[i],
          data: data,
          format: format,
          today: today,
          divider: i < debts.length - 1,
        ),
      ),
    ];
  }
}

/// An owed sale: product, quantity × price · date · pay by, what is left of
/// its total; overdue / overpaid in words. Tap → a payment on it.
class _DebtRow extends StatelessWidget {
  const _DebtRow({
    required this.debt,
    required this.data,
    required this.format,
    required this.today,
    required this.divider,
  });

  final DebtStatus debt;
  final BookData data;
  final AppFormat format;
  final CalendarDate today;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final l10n = format.l10n;
    final sale = debt.sale;
    final (title, details) = describeSale(sale, data, format, today);
    final due = sale.dueDate;
    return RecordRow(
      icon: AppIcons.sold,
      title: title,
      subtitle: [
        details,
        if (debt.returnedQuantity > 0)
          l10n.saleReturnedCount(format.pieces(debt.returnedQuantity)),
        if (due != null && !debt.isOverdue && !debt.isFullyPaid)
          l10n.owedPayBy(format.date(due, today)),
      ].join(' · '),
      amount: format.money(debt.outstanding),
      amountTone: debt.isOverdue ? AmountTone.warning : AmountTone.neutral,
      amountDetail: l10n.owedOfTotal(format.money(debt.total)),
      warning: debt.isOverdue
          ? l10n.owedOverdueSince(format.date(due!, today))
          : !debt.overpaid.isZero
          ? l10n.owedOverpaid(format.money(debt.overpaid))
          : null,
      divider: divider,
      onTap: debt.isFullyPaid
          ? null
          : () => openPaymentSheet(context, saleId: sale.id),
    );
  }
}
