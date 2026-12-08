import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/app_format.dart';
import 'package:sotuv_daftari/app/routes.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/records/record_feed.dart';
import 'package:sotuv_daftari/domain/reports/backup_nudge.dart';
import 'package:sotuv_daftari/domain/reports/debts.dart';
import 'package:sotuv_daftari/domain/reports/month_summary.dart';
import 'package:sotuv_daftari/domain/rules/month_lock.dart';
import 'package:sotuv_daftari/features/backup/presentation/backup_actions.dart';
import 'package:sotuv_daftari/features/dashboard/presentation/month_lock_actions.dart';
import 'package:sotuv_daftari/features/quick_add/presentation/quick_add_sheet.dart';
import 'package:sotuv_daftari/features/records/presentation/record_list.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// A History route inside the current tab (`AppRoutes.history` on Home,
/// `AppRoutes.archiveHistory` in the Archive).
typedef HistoryRoute = String Function({YearMonth? month, bool needsReview});

/// One month's dashboard (spec §5.1, §5.7): its lock state with the
/// reopen / close action, the hero Profit, the month's numbers (Bought and
/// Stock left right under Profit, so it's clear why profit isn't sales −
/// purchases), "N sales need checking", and its records with tap-to-edit and
/// swipe-to-delete (closed months: read-only). Home shows it under ‹ month ›;
/// the Archive shows a past month under its title.
class MonthDashboard extends StatelessWidget {
  const MonthDashboard({
    required this.data,
    required this.month,
    required this.today,
    required this.header,
    required this.historyRoute,
    this.home = false,
    super.key,
  });

  final BookData data;
  final YearMonth month;
  final CalendarDate today;

  /// Top of the page: ‹ month › on Home, the month's title in the Archive.
  final Widget header;

  /// Where "See all" and the needs-checking banner lead.
  final HistoryRoute historyRoute;

  /// Home: today's records on the current month, the all-time "need
  /// checking" count, and the empty-notebook state. Elsewhere: the month's
  /// own records and count.
  final bool home;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = AppFormat.of(context, data);
    final isCurrent = month == today.yearMonth;
    final summary = data.summaryOf(month, today);
    final lock = monthLockStatus(
      month,
      today,
      reopenedMonth: data.settings.reopenedMonth,
    );
    final needsReview = home
        ? data.ledger.needsReviewSaleIds.length
        : summary.needsReviewCount;
    final records = data.records;
    final todayOnly = home && isCurrent;
    final entries = todayOnly ? records.on(today) : records.inMonth(month);
    final nudge = home
        ? backupNudge(
            activity: data.activity,
            lastBackupAt: data.settings.lastBackupAt,
            today: today,
          )
        : null;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s8,
            AppSpacing.s8,
            AppSpacing.s8,
            0,
          ),
          sliver: SliverToBoxAdapter(child: header),
        ),
        // One slot whose height eases between "Open month", the close
        // banner and nothing, so the page below doesn't jump.
        SliverToBoxAdapter(
          child: _LockControl(
            lock: lock,
            onReopen: () => reopenMonth(context, month),
            onClose: () => closeReopenedMonth(context),
          ),
        ),
        // No backup for 30 days (spec §10): one tap saves one.
        if (nudge != null)
          _banner(
            AppBanner(
              icon: AppIcons.backup,
              message: switch (nudge.daysSinceBackup) {
                null => l10n.backupNudgeNever,
                final days => l10n.backupNudgeDays(days),
              },
              actionLabel: l10n.backupSave,
              onTap: () => saveBackup(context),
            ),
          ),
        if (needsReview > 0)
          _banner(
            AppBanner(
              tone: BannerTone.warning,
              message: l10n.needsReviewBanner(needsReview),
              onTap: () => context.go(
                historyRoute(month: home ? null : month, needsReview: true),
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
                owed: isCurrent ? _owedToMe() : null,
              ),
            ],
          ),
        ),
        ..._records(context, l10n, entries, todayOnly: todayOnly),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s32)),
      ],
    );
  }

  Widget _banner(Widget banner) => SliverPadding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.gutter,
      AppSpacing.s12,
      AppSpacing.gutter,
      0,
    ),
    sliver: SliverToBoxAdapter(child: banner),
  );

  /// "Owed to me" (all-time, spec §4.3) — shown on the current month only.
  Money _owedToMe() => totalOutstanding(data.debtsOf(today));

  List<Widget> _records(
    BuildContext context,
    AppLocalizations l10n,
    List<RecordEntry> entries, {
    required bool todayOnly,
  }) {
    if (home && data.book.recordCount == 0) {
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
        todayOnly ? l10n.dateToday : l10n.sectionMonthRecords,
        trailing: AppButton.text(
          label: l10n.actionSeeAll,
          onPressed: () => context.go(historyRoute(month: month)),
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
              todayOnly ? l10n.todayEmpty : l10n.monthEmpty,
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
      RecordSliverList(entries: entries, data: data, dateHeaders: !todayOnly),
    ];
  }
}

/// "Open month" under a closed month's title, or the "Close month" banner
/// on a reopened month; nothing otherwise.
class _LockControl extends StatelessWidget {
  const _LockControl({
    required this.lock,
    required this.onReopen,
    required this.onClose,
  });

  final MonthLockStatus lock;
  final VoidCallback onReopen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final duration = AppMotion.of(context, AppMotion.base);
    final Widget child = switch (lock) {
      MonthLockStatus.closed => Center(
        key: const ValueKey('reopen'),
        child: AppButton.text(
          label: l10n.reopenMonthConfirm,
          icon: AppIcons.unlocked,
          onPressed: onReopen,
        ),
      ),
      MonthLockStatus.reopened => Padding(
        key: const ValueKey('close'),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.s12,
          AppSpacing.gutter,
          0,
        ),
        child: AppBanner(
          icon: AppIcons.unlocked,
          message: l10n.monthReopenedBanner,
          actionLabel: l10n.closeMonthAction,
          onTap: onClose,
        ),
      ),
      _ => const SizedBox(key: ValueKey('none'), width: double.infinity),
    };
    return AnimatedSize(
      duration: duration,
      curve: AppMotion.enter,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: duration,
        // The new child sets the height; the old one fades out on top of
        // it, clipped by AnimatedSize, and takes no taps.
        layoutBuilder: (current, previous) => Stack(
          clipBehavior: Clip.none,
          children: [
            for (final old in previous)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: IgnorePointer(child: old),
              ),
            ?current,
          ],
        ),
        child: child,
      ),
    );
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
      tone: _amountTone(profit),
      caption: caption,
    );
  }
}

/// Positive green with "+", negative red with "−", zero neutral.
AmountTone _amountTone(Money amount) => amount.isPositive
    ? AmountTone.positive
    : amount.isNegative
    ? AmountTone.negative
    : AmountTone.neutral;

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
            StatTile(
              label: l10n.statOwedToMe,
              value: format.money(owed),
              onTap: () => context.go(AppRoutes.owed),
            ),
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
