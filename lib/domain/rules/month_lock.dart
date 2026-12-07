import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';

/// Days of the next month during which a month still accepts late entries
/// (spec §4.7.7).
const int lockGraceDays = 5;

/// The last day [month] takes records without being reopened: the
/// [lockGraceDays]th of the next month. It locks the day after.
CalendarDate lastOpenDay(YearMonth month) {
  final next = month.next;
  return CalendarDate(next.year, next.month, lockGraceDays);
}

/// A month locks automatically after the [lockGraceDays]th day of the next
/// month, unless it is the one [reopenedMonth].
bool isMonthLocked(
  YearMonth month,
  CalendarDate today, {
  YearMonth? reopenedMonth,
}) {
  if (month == reopenedMonth) return false;
  return today.isAfter(lastOpenDay(month));
}

/// Records dated [date] are read-only.
bool isDateLocked(
  CalendarDate date,
  CalendarDate today, {
  YearMonth? reopenedMonth,
}) => isMonthLocked(date.yearMonth, today, reopenedMonth: reopenedMonth);

/// Whether a record (sale, purchase, return, …) may be dated [date]: not in
/// the future and not in a locked month. Date pickers disable other dates.
bool isSelectableRecordDate(
  CalendarDate date,
  CalendarDate today, {
  YearMonth? reopenedMonth,
}) =>
    !date.isAfter(today) &&
    !isDateLocked(date, today, reopenedMonth: reopenedMonth);

/// The months a user can reopen are exactly the locked ones. Reopening one
/// closes any other reopened month (only one at a time).
bool canReopen(
  YearMonth month,
  CalendarDate today, {
  YearMonth? reopenedMonth,
}) => isMonthLocked(month, today, reopenedMonth: reopenedMonth);

/// How a month's lock looks to the user (spec §4.7.7).
enum MonthLockStatus {
  /// Today's month (or a later one, if the device clock went back).
  current,

  /// A past month inside its grace days: open until [lastOpenDay].
  grace,

  /// Locked automatically; it can be reopened with a confirmation.
  closed,

  /// A locked month the user reopened; open until they close it again.
  reopened,
}

MonthLockStatus monthLockStatus(
  YearMonth month,
  CalendarDate today, {
  YearMonth? reopenedMonth,
}) {
  if (!month.isBefore(today.yearMonth)) return MonthLockStatus.current;
  if (!isMonthLocked(month, today)) return MonthLockStatus.grace;
  return month == reopenedMonth
      ? MonthLockStatus.reopened
      : MonthLockStatus.closed;
}
