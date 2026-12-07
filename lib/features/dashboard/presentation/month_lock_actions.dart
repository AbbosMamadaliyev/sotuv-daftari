import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/app_format.dart';
import 'package:sotuv_daftari/app/today/today_cubit.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/format/month_title.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';
import 'package:sotuv_daftari/domain/rules/month_lock.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// The status line of a past month (spec §4.7.7): "Month closed", "Open
/// until 5 December" (grace days) or "Open for changes" (reopened). `null`
/// for the current month.
({String label, IconData icon})? monthStatusLine(
  AppFormat format,
  YearMonth month,
  MonthLockStatus status,
) {
  final l10n = format.l10n;
  return switch (status) {
    MonthLockStatus.current => null,
    // A calendar, not an open lock: at 16 px the two locks look alike.
    MonthLockStatus.grace => (
      label: l10n.monthOpenUntil(format.dayMonth(lastOpenDay(month))),
      icon: AppIcons.date,
    ),
    MonthLockStatus.closed => (label: l10n.monthClosed, icon: AppIcons.locked),
    MonthLockStatus.reopened => (
      label: l10n.monthReopenedStatus,
      icon: AppIcons.unlocked,
    ),
  };
}

/// Reopens a closed [month] after a confirmation that says later months'
/// numbers may change — and, when another month is open, that it closes
/// (spec §4.7.7, §4.7.12: one reopened month at a time, one confirmation).
Future<void> reopenMonth(BuildContext context, YearMonth month) async {
  final l10n = AppLocalizations.of(context);
  final settings = context.read<SettingsRepository>();
  final messenger = ScaffoldMessenger.of(context);
  final today = context.read<TodayCubit>().refresh();
  final open = context.read<BookCubit>().state.data?.settings.reopenedMonth;
  // The other month closes for real only if it is past its grace days.
  final closesOther =
      open != null && open != month && isMonthLocked(open, today);
  final message = closesOther
      ? '${l10n.reopenMonthBody} '
            '${l10n.reopenMonthClosesOther(formatMonthTitle(open, l10n.localeName))}'
      : l10n.reopenMonthBody;
  final confirmed = await showConfirmDialog(
    context,
    title: l10n.reopenMonthTitle(formatMonthTitle(month, l10n.localeName)),
    message: message,
    confirmLabel: l10n.reopenMonthConfirm,
  );
  if (!confirmed) return;
  try {
    await settings.reopenMonth(month);
    unawaited(AppHaptics.success());
  } on WriteRejected {
    // Not closed any more (the date changed meanwhile): the next snapshot
    // shows the month as it is.
  } on Object catch (error, stack) {
    debugPrint('[lock] reopen failed: $error\n$stack');
    showMessageSnackBarOn(messenger, l10n.errorSaveFailed);
  }
}

/// Closes the reopened month again. Nothing is lost, and it can be reopened
/// any time, so there is no confirmation.
Future<void> closeReopenedMonth(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final settings = context.read<SettingsRepository>();
  final messenger = ScaffoldMessenger.of(context);
  try {
    await settings.closeReopenedMonth();
    unawaited(AppHaptics.success());
  } on Object catch (error, stack) {
    debugPrint('[lock] close failed: $error\n$stack');
    showMessageSnackBarOn(messenger, l10n.errorSaveFailed);
  }
}
