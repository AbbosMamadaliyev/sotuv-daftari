import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/app_format.dart';
import 'package:sotuv_daftari/app/routes.dart';
import 'package:sotuv_daftari/app/today/today_cubit.dart';
import 'package:sotuv_daftari/core/format/month_title.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/records/record_feed.dart';
import 'package:sotuv_daftari/domain/rules/month_lock.dart';
import 'package:sotuv_daftari/features/dashboard/presentation/home_cubit.dart';
import 'package:sotuv_daftari/features/expenses/presentation/expense_sheet.dart';
import 'package:sotuv_daftari/features/records/presentation/record_list.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Expenses (spec §5.5): ‹ month ›, the month's total and its expenses under
/// date headers (tap to edit, swipe to delete with Undo); "+" adds one;
/// "Categories" edits the list.
class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => HomeCubit(), child: const _ExpensesView());
}

class _ExpensesView extends StatelessWidget {
  const _ExpensesView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = context.watch<BookCubit>().state.data;
    return Scaffold(
      appBar: AppBar(),
      body: data == null
          ? const SizedBox.shrink()
          : _Body(data: data, l10n: l10n),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.data, required this.l10n});

  final BookData data;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final today = context.watch<TodayCubit>().state;
    final current = today.yearMonth;
    final cubit = context.read<HomeCubit>();
    final month = context.watch<HomeCubit>().state.shown(current);
    final format = AppFormat.of(context, data);
    final all = [
      for (final e in data.records.entries)
        if (e is ExpenseEntry) e,
    ];
    // Newest first: the last one is the oldest expense.
    final oldest = all.lastOrNull?.date.yearMonth;
    final earliest = oldest != null && oldest.isBefore(current)
        ? oldest
        : current;
    final entries = [
      for (final e in all)
        if (month.contains(e.date)) e,
    ];
    final closed = isMonthLocked(
      month,
      today,
      reopenedMonth: data.settings.reopenedMonth,
    );
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: ScreenHeader(
            l10n.sectionExpenses,
            actions: [
              AppButton.text(
                label: l10n.expenseCategoriesAction,
                onPressed: () => context.go(AppRoutes.moreExpenseCategories),
              ),
              IconButton(
                tooltip: l10n.expenseAddAction,
                onPressed: () => openExpenseSheet(context),
                icon: Icon(AppIcons.add, color: context.colors.accent),
              ),
            ],
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
          sliver: SliverToBoxAdapter(
            child: MonthSwitcher(
              title: formatMonthTitle(month, l10n.localeName),
              closed: closed,
              onPrevious: month.isAfter(earliest)
                  ? () => cubit.show(month.previous, current: current)
                  : null,
              onNext: month.isBefore(current)
                  ? () => cubit.show(month.next, current: current)
                  : null,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.s12,
            AppSpacing.gutter,
            0,
          ),
          sliver: SliverToBoxAdapter(
            child: StatPanel(
              rows: [
                [
                  StatTile(
                    label: l10n.expensesMonthTotal,
                    value: format.money(
                      Money.sum(entries.map((e) => e.amount)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (entries.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              icon: AppIcons.expense,
              title: l10n.expensesEmptyTitle,
              message: l10n.expensesEmptyBody,
              actionLabel: closed ? null : l10n.expenseAddAction,
              onAction: closed ? null : () => openExpenseSheet(context),
            ),
          )
        else
          RecordSliverList(entries: entries, data: data, dateHeaders: true),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s32)),
      ],
    );
  }
}
