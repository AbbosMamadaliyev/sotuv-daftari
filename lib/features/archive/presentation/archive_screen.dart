import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/app_format.dart';
import 'package:sotuv_daftari/app/routes.dart';
import 'package:sotuv_daftari/app/today/today_cubit.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/format/month_title.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/reports/archive.dart';
import 'package:sotuv_daftari/domain/rules/month_lock.dart';
import 'package:sotuv_daftari/features/dashboard/presentation/month_lock_actions.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// The Archive tab (spec §5.7): past months, newest first, as cards with
/// Profit, Net profit, Sales and Stock left and the month's lock status.
/// A card opens the month's dashboard. Summaries are computed only for the
/// cards on screen and kept per book snapshot.
class ArchiveScreen extends StatelessWidget {
  const ArchiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = context.watch<BookCubit>().state.data;
    final today = context.watch<TodayCubit>().state;
    final months = data == null
        ? const <YearMonth>[]
        : archiveMonths(
            current: today.yearMonth,
            firstRecordMonth: data.records.firstDate?.yearMonth,
            reopenedMonth: data.settings.reopenedMonth,
          );
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: ScreenHeader(l10n.tabArchive)),
            if (data == null)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: AppLoading(),
              ),
            if (data != null && months.isEmpty)
              SliverToBoxAdapter(
                child: EmptyState(
                  icon: AppIcons.archive,
                  title: l10n.archiveEmptyTitle,
                  message: l10n.archiveEmptyBody,
                ),
              ),
            if (data != null && months.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.s8,
                  AppSpacing.gutter,
                  AppSpacing.s32,
                ),
                sliver: SliverList.separated(
                  itemCount: months.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.s12),
                  itemBuilder: (context, i) =>
                      _ArchiveCard(data: data, month: months[i], today: today),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ArchiveCard extends StatelessWidget {
  const _ArchiveCard({
    required this.data,
    required this.month,
    required this.today,
  });

  final BookData data;
  final YearMonth month;
  final CalendarDate today;

  @override
  Widget build(BuildContext context) {
    final format = AppFormat.of(context, data);
    final l10n = format.l10n;
    final summary = data.summaryOf(month, today);
    final status = monthStatusLine(
      format,
      month,
      monthLockStatus(month, today, reopenedMonth: data.settings.reopenedMonth),
    );
    final profit = summary.profit;
    final net = summary.netProfit;
    return MonthCard(
      title: formatMonthTitle(month, l10n.localeName),
      status: status?.label,
      statusIcon: status?.icon,
      onTap: () => context.go(AppRoutes.archiveMonth(month)),
      rows: [
        [
          StatTile(
            label: l10n.statProfit,
            value: format.money(profit),
            tone: profit.isNegative ? AmountTone.negative : AmountTone.neutral,
          ),
          StatTile(
            label: l10n.statNetProfit,
            value: format.money(net),
            tone: net.isNegative ? AmountTone.negative : AmountTone.neutral,
          ),
        ],
        [
          StatTile(label: l10n.statSales, value: format.money(summary.sales)),
          StatTile(
            label: l10n.statStockLeft,
            value: format.money(summary.stockLeft.value),
            detail: format.pieces(summary.stockLeft.quantity),
          ),
        ],
      ],
    );
  }
}
