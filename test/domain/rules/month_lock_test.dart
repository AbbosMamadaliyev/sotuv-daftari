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
}
