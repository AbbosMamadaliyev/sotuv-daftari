import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/app_format.dart';
import 'package:sotuv_daftari/app/routes.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/format/month_title.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/records/record_feed.dart';
import 'package:sotuv_daftari/domain/reports/debts.dart';
import 'package:sotuv_daftari/domain/reports/month_summary.dart';
import 'package:sotuv_daftari/domain/rules/month_lock.dart';
import 'package:sotuv_daftari/features/dashboard/presentation/home_cubit.dart';
import 'package:sotuv_daftari/features/quick_add/presentation/quick_add_sheet.dart';
import 'package:sotuv_daftari/features/records/presentation/record_list.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Home (spec §5.1): ‹ month ›, the hero Profit, the month's numbers (Bought
/// and Stock left right under Profit, so it's clear why profit isn't sales
/// − purchases), "N sales need checking", and the records — today's for the
/// current month, all of them for a past one — with tap-to-edit and swipe
/// to delete.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => HomeCubit(), child: const _HomeView());
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final data = context.watch<BookCubit>().state.data;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: data == null ? const SizedBox.shrink() : _Dashboard(data: data),
      ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({required this.data});

  final BookData data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = AppFormat.of(context, data);
    final today = CalendarDate.fromDateTime(context.read<Clock>().now());
    final current = today.yearMonth;
    final cubit = context.read<HomeCubit>();
    final month = context.watch<HomeCubit>().state.shown(current);
    final records = data.records;
    final earliest = records.firstDate?.yearMonth ?? current;
    final book = data.book;
    final isCurrent = month == current;
    final summary = summarizeMonth(
      month: month,
      today: today,
      ledger: data.ledger,
      sales: book.sales,
      purchases: book.purchases,
      returns: book.returns,
      adjustments: book.adjustments,
      expenses: book.expenses,
    );
    final needsReview = data.ledger.needsReviewSaleIds.length;
    final entries = isCurrent ? records.on(today) : records.inMonth(month);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s8,
            AppSpacing.s8,
            AppSpacing.s8,
            0,
          ),
          sliver: SliverToBoxAdapter(
            child: MonthSwitcher(
              title: formatMonthTitle(month, l10n.localeName),
              closed: isMonthLocked(
                month,
                today,
                reopenedMonth: data.settings.reopenedMonth,
              ),
              onPrevious: month.isAfter(earliest)
                  ? () => cubit.show(month.previous, current: current)
                  : null,
              onNext: month.isBefore(current)
                  ? () => cubit.show(month.next, current: current)
                  : null,
            ),
          ),
        ),
        // Phase 9 adds the stale-backup nudge here.
        if (needsReview > 0)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.s12,
              AppSpacing.gutter,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: AppBanner(
                tone: BannerTone.warning,
                message: l10n.needsReviewBanner(needsReview),
                onTap: () => context.go(AppRoutes.history(needsReview: true)),
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.s16,
            AppSpacing.gutter,
            0,
          ),
          sliver: SliverList.list(
            children: [
              _ProfitHero(summary: summary, format: format),
              const SizedBox(height: AppSpacing.s16),
              _SummaryPanel(
                summary: summary,
                format: format,
                owed: isCurrent ? _owedToMe(today) : null,
              ),
            ],
          ),
        ),
        ..._records(context, l10n, month, entries, isCurrent: isCurrent),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s32)),
      ],
    );
  }

  /// "Owed to me" (all-time, spec §4.3) — shown on the current month only.
  Money _owedToMe(CalendarDate today) => totalOutstanding(
    computeDebts(
      sales: data.book.sales,
      today: today,
      returns: data.book.returns,
      payments: data.book.payments,
    ),
  );

  List<Widget> _records(
    BuildContext context,
    AppLocalizations l10n,
    YearMonth month,
    List<RecordEntry> entries, {
    required bool isCurrent,
  }) {
    if (data.book.recordCount == 0) {
      return [
        SliverToBoxAdapter(
          child: EmptyState(
            icon: AppIcons.history,
            title: l10n.homeEmptyTitle,
            message: l10n.homeEmptyBody,
            actionLabel: l10n.actionAddRecord,
            onAction: () => openQuickAdd(context),
          ),
        ),
      ];
    }
    final header = SliverToBoxAdapter(
      child: ListHeader(
        isCurrent ? l10n.dateToday : l10n.sectionMonthRecords,
        trailing: AppButton.text(
          label: l10n.actionSeeAll,
          onPressed: () => context.go(AppRoutes.history(month: month)),
        ),
      ),
    );
    if (entries.isEmpty) {
      return [
        header,
        SliverPadding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutter,
            vertical: AppSpacing.s12,
          ),
          sliver: SliverToBoxAdapter(
            child: Text(
              isCurrent ? l10n.todayEmpty : l10n.monthEmpty,
              style: context.type.callout.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ),
        ),
      ];
    }
    return [
      header,
      RecordSliverList(entries: entries, data: data, dateHeaders: !isCurrent),
    ];
  }
}

/// The hero number: the month's profit with sign and icon, and a caption
/// that says what it is.
class _ProfitHero extends StatelessWidget {
  const _ProfitHero({required this.summary, required this.format});

  final MonthSummary summary;
  final AppFormat format;

  @override
  Widget build(BuildContext context) {
    final l10n = format.l10n;
    final profit = summary.profit;
    final corrections = -summary.netLosses;
    final String caption;
    if (corrections.isZero) {
      caption = l10n.homeProfitCaption;
    } else {
      final amount = format.money(corrections);
      caption = l10n.homeProfitCaptionCorrections(
        corrections.isPositive ? '+$amount' : amount,
      );
    }
    return HeroNumber(
      label: l10n.statProfit,
      value: format.moneyNumber(profit),
      unit: format.currencySymbol.isEmpty ? null : format.currencySymbol,
      tone: profit.isPositive
          ? AmountTone.positive
          : profit.isNegative
          ? AmountTone.negative
          : AmountTone.neutral,
      caption: caption,
    );
  }
}

/// Sales | Bought · Stock left | Owed to me · Expenses | Net profit.
class _SummaryPanel extends StatelessWidget {
  const _SummaryPanel({
    required this.summary,
    required this.format,
    required this.owed,
  });

  final MonthSummary summary;
  final AppFormat format;

  /// `null` hides the tile (past months).
  final Money? owed;

  @override
  Widget build(BuildContext context) {
    final l10n = format.l10n;
    final net = summary.netProfit;
    final owed = this.owed;
    return StatPanel(
      rows: [
        [
          StatTile(
            label: l10n.statSales,
            value: format.money(summary.sales),
            detail: summary.returns.isZero
                ? null
                : l10n.statSalesReturns(format.money(summary.returns)),
          ),
          StatTile(label: l10n.statBought, value: format.money(summary.bought)),
        ],
        [
          StatTile(
            label: l10n.statStockLeft,
            value: format.money(summary.stockLeft.value),
            detail: format.pieces(summary.stockLeft.quantity),
          ),
          if (owed != null)
            StatTile(label: l10n.statOwedToMe, value: format.money(owed)),
        ],
        [
          StatTile(
            label: l10n.statExpenses,
            value: format.money(summary.expenses),
          ),
          StatTile(
            label: l10n.statNetProfit,
            value: format.money(net),
            tone: net.isNegative ? AmountTone.negative : AmountTone.neutral,
          ),
        ],
      ],
    );
  }
}
