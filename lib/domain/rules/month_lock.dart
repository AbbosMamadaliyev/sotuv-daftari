import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';

/// Days of the next month during which a month still accepts late entries
/// (spec §4.7.7).
const int lockGraceDays = 5;

/// A month locks automatically after the [lockGraceDays]th day of the next
/// month, unless it is the one [reopenedMonth].
bool isMonthLocked(
  YearMonth month,
  CalendarDate today, {
  YearMonth? reopenedMonth,
}) {
  if (month == reopenedMonth) return false;
  final next = month.next;
  final graceEnd = CalendarDate(next.year, next.month, lockGraceDays);
  return today.isAfter(graceEnd);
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
