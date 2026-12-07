import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/app_format.dart';
import 'package:sotuv_daftari/app/today/today_cubit.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/reports/owed.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Owed (spec §5.6): who owes how much and since when, overdue customers
/// first and marked in words; tap → the customer's sales and payments.
class OwedScreen extends StatelessWidget {
  const OwedScreen({required this.customerRoute, super.key});

  /// The customer page inside the current tab.
  final String Function(String customerKey) customerRoute;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = context.watch<BookCubit>().state.data;
    final today = context.watch<TodayCubit>().state;
    return Scaffold(
      appBar: AppBar(),
      body: data == null
          ? const SizedBox.shrink()
          : _Body(
              data: data,
              today: today,
              l10n: l10n,
              customerRoute: customerRoute,
            ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.data,
    required this.today,
    required this.l10n,
    required this.customerRoute,
  });

  final BookData data;
  final CalendarDate today;
  final AppLocalizations l10n;
  final String Function(String customerKey) customerRoute;

  @override
  Widget build(BuildContext context) {
    final format = AppFormat.of(context, data);
    final customers = owedCustomers(data.debtsOf(today));
    final owed = Money.sum(customers.map((c) => c.outstanding));
    final overdue = Money.sum([
      for (final c in customers)
        for (final d in c.debts)
          if (d.isOverdue) d.outstanding,
    ]);
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: ScreenHeader(l10n.sectionOwed)),
        if (customers.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              icon: AppIcons.customer,
              title: l10n.owedEmptyTitle,
              message: l10n.owedEmptyBody,
            ),
          )
        else ...[
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
            sliver: SliverToBoxAdapter(
              child: StatPanel(
                rows: [
                  [
                    StatTile(
                      label: l10n.statOwedToMe,
                      value: format.money(owed),
                    ),
                    if (!overdue.isZero)
                      StatTile(
                        label: l10n.statOverdue,
                        value: format.money(overdue),
                        tone: AmountTone.warning,
                      ),
                  ],
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(child: ListHeader(l10n.owedCustomersHeader)),
          SliverList.builder(
            itemCount: customers.length,
            itemBuilder: (context, i) {
              final c = customers[i];
              return CustomerRow(
                customer: c,
                format: format,
                today: today,
                divider: i < customers.length - 1,
                onTap: () => context.go(customerRoute(c.key)),
              );
            },
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s32)),
      ],
    );
  }
}

/// A customer in the Owed list: name, since when / pay by, what they owe;
/// "Overdue since …" in words; an overpayment under the amount.
class CustomerRow extends StatelessWidget {
  const CustomerRow({
    required this.customer,
    required this.format,
    required this.today,
    required this.onTap,
    this.divider = true,
    super.key,
  });

  final CustomerDebt customer;
  final AppFormat format;
  final CalendarDate today;
  final VoidCallback onTap;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final l10n = format.l10n;
    final c = customer;
    final since = c.since;
    final due = c.nextDue;
    final overdue = c.overdueSince;
    return RecordRow(
      icon: AppIcons.customer,
      title: c.name,
      subtitle: [
        if (since != null) format.owedSince(since, today),
        if (due != null) l10n.owedPayBy(format.date(due, today)),
      ].join(' · '),
      amount: format.money(c.outstanding),
      amountTone: overdue != null ? AmountTone.warning : AmountTone.neutral,
      amountDetail: c.overpaid.isZero
          ? null
          : l10n.owedOverpaid(format.money(c.overpaid)),
      warning: overdue == null
          ? null
          : l10n.owedOverdueSince(format.date(overdue, today)),
      divider: divider,
      onTap: onTap,
    );
  }
}
