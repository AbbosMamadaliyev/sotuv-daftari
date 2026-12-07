import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/app_format.dart';
import 'package:sotuv_daftari/app/routes.dart';
import 'package:sotuv_daftari/app/today/today_cubit.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/format/month_title.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/rules/month_lock.dart';
import 'package:sotuv_daftari/features/dashboard/presentation/month_dashboard.dart';
import 'package:sotuv_daftari/features/dashboard/presentation/month_lock_actions.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// A past month from the Archive (spec §5.7): the same dashboard as Home,
/// with all of the month's records. A closed month is read-only and offers
/// "Open month"; a reopened one offers "Close month".
class ArchiveMonthScreen extends StatelessWidget {
  const ArchiveMonthScreen({required this.month, super.key});

  /// `null` for a broken link.
  final YearMonth? month;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = context.watch<BookCubit>().state.data;
    final today = context.watch<TodayCubit>().state;
    final month = this.month;
    final Widget body;
    if (data == null) {
      body = const SizedBox.shrink();
    } else if (month == null) {
      body = EmptyState(icon: AppIcons.archive, title: l10n.errorNotFound);
    } else {
      final status = monthStatusLine(
        AppFormat.of(context, data),
        month,
        monthLockStatus(
          month,
          today,
          reopenedMonth: data.settings.reopenedMonth,
        ),
      );
      body = MonthDashboard(
        data: data,
        month: month,
        today: today,
        historyRoute: AppRoutes.archiveHistory,
        header: MonthTitle(
          title: formatMonthTitle(month, l10n.localeName),
          status: status?.label,
          statusIcon: status?.icon,
        ),
      );
    }
    return Scaffold(appBar: AppBar(), body: body);
  }
}
