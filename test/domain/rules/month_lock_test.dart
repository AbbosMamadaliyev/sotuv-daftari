import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/domain/rules/month_lock.dart';

import '../fixtures.dart';

void main() {
  final nov = YearMonth(2026, 11);
  final dec = YearMonth(2026, 12);

  test('a month stays open through the 5th of the next month', () {
    expect(isMonthLocked(nov, d(2026, 12, 5)), isFalse);
    expect(isMonthLocked(nov, d(2026, 12, 6)), isTrue);
    expect(isMonthLocked(nov, d(2027, 3, 1)), isTrue);
  });

  test('the grace period crosses the year', () {
    expect(isMonthLocked(dec, d(2027, 1, 5)), isFalse);
    expect(isMonthLocked(dec, d(2027, 1, 6)), isTrue);
  });

  test('current and future months are never locked', () {
    expect(isMonthLocked(dec, d(2026, 12, 31)), isFalse);
    expect(isMonthLocked(YearMonth(2027, 1), d(2026, 12, 31)), isFalse);
  });

  test('the reopened month is editable, others stay locked', () {
    expect(isMonthLocked(nov, d(2027, 2, 1), reopenedMonth: nov), isFalse);
    expect(isMonthLocked(dec, d(2027, 2, 1), reopenedMonth: nov), isTrue);
    expect(canReopen(dec, d(2027, 2, 1), reopenedMonth: nov), isTrue);
    expect(canReopen(nov, d(2027, 2, 1), reopenedMonth: nov), isFalse);
    expect(canReopen(dec, d(2026, 12, 20)), isFalse);
  });

  test('record dates: not in the future, not in a locked month', () {
    final today = d(2026, 12, 7);
    expect(isSelectableRecordDate(today, today), isTrue);
    expect(isSelectableRecordDate(d(2026, 12, 8), today), isFalse);
    expect(isSelectableRecordDate(d(2026, 11, 30), today), isFalse);
    expect(isSelectableRecordDate(d(2026, 11, 30), d(2026, 12, 5)), isTrue);
    expect(
      isSelectableRecordDate(
        d(2026, 10, 3),
        today,
        reopenedMonth: YearMonth(2026, 10),
      ),
      isTrue,
    );
    expect(isDateLocked(d(2026, 11, 30), today), isTrue);
  });

  test('last open day is the 5th of the next month, across the year', () {
    expect(lastOpenDay(nov), d(2026, 12, 5));
    expect(lastOpenDay(dec), d(2027, 1, 5));
  });

  group('month lock status', () {
    test('current, then grace through the 5th, closed from the 6th', () {
      expect(monthLockStatus(dec, d(2026, 12, 1)), MonthLockStatus.current);
      expect(monthLockStatus(dec, d(2026, 12, 31)), MonthLockStatus.current);
      expect(monthLockStatus(nov, d(2026, 12, 1)), MonthLockStatus.grace);
      expect(monthLockStatus(nov, d(2026, 12, 5)), MonthLockStatus.grace);
      expect(monthLockStatus(nov, d(2026, 12, 6)), MonthLockStatus.closed);
      expect(monthLockStatus(dec, d(2027, 1, 5)), MonthLockStatus.grace);
      expect(monthLockStatus(dec, d(2027, 1, 6)), MonthLockStatus.closed);
      // Two months back is closed even on the 1st.
      expect(
        monthLockStatus(YearMonth(2026, 10), d(2026, 12, 1)),
        MonthLockStatus.closed,
      );
    });

    test('the reopened month shows as reopened only while it is past', () {
      final today = d(2027, 2, 1);
      expect(
        monthLockStatus(nov, today, reopenedMonth: nov),
        MonthLockStatus.reopened,
      );
      expect(
        monthLockStatus(dec, today, reopenedMonth: nov),
        MonthLockStatus.closed,
      );
      // Clock went back: a "reopened" grace or current month is just that.
      expect(
        monthLockStatus(nov, d(2026, 12, 3), reopenedMonth: nov),
        MonthLockStatus.grace,
      );
      expect(
        monthLockStatus(dec, d(2026, 12, 3), reopenedMonth: dec),
        MonthLockStatus.current,
      );
    });

    test('a later month (clock went back) counts as current', () {
      expect(
        monthLockStatus(YearMonth(2027, 1), d(2026, 12, 7)),
        MonthLockStatus.current,
      );
    });
  });
}
