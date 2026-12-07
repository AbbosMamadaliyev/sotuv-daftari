import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/app_format.dart';
import 'package:sotuv_daftari/app/routes.dart';
import 'package:sotuv_daftari/app/today/today_cubit.dart';
import 'package:sotuv_daftari/core/format/month_title.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/reports/archive.dart';
import 'package:sotuv_daftari/domain/rules/month_lock.dart';
import 'package:sotuv_daftari/features/dashboard/presentation/home_cubit.dart';
import 'package:sotuv_daftari/features/dashboard/presentation/month_dashboard.dart';
import 'package:sotuv_daftari/features/dashboard/presentation/month_lock_actions.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Home (spec §5.1): ‹ month › over the month's dashboard — the current
/// month with today's records, or a past month with all of its records.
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
        child: data == null ? const SizedBox.shrink() : _Home(data: data),
      ),
    );
  }
}

class _Home extends StatelessWidget {
  const _Home({required this.data});

  final BookData data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = context.watch<TodayCubit>().state;
    final current = today.yearMonth;
    final cubit = context.read<HomeCubit>();
    final month = context.watch<HomeCubit>().state.shown(current);
    final reopened = data.settings.reopenedMonth;
    final earliest = earliestMonth(
      current: current,
      firstRecordMonth: data.records.firstDate?.yearMonth,
      reopenedMonth: reopened,
    );
    final lock = monthLockStatus(month, today, reopenedMonth: reopened);
    final status = monthStatusLine(AppFormat.of(context, data), month, lock);
    return MonthDashboard(
      data: data,
      month: month,
      today: today,
      home: true,
      historyRoute: AppRoutes.history,
      header: MonthSwitcher(
        title: formatMonthTitle(month, l10n.localeName),
        status: status?.label,
        statusIcon: status?.icon,
        onPrevious: month.isAfter(earliest)
            ? () => cubit.show(month.previous, current: current)
            : null,
        onNext: month.isBefore(current)
            ? () => cubit.show(month.next, current: current)
            : null,
      ),
    );
  }
}
