import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';

void main() {
  group('CalendarDate', () {
    test('validates real dates only', () {
      expect(CalendarDate(2028, 2, 29).day, 29);
      expect(() => CalendarDate(2026, 2, 29), throwsArgumentError);
      expect(() => CalendarDate(2026, 13, 1), throwsArgumentError);
      expect(() => CalendarDate(2026, 4, 31), throwsArgumentError);
      expect(() => CalendarDate(0, 1, 1), throwsArgumentError);
    });

    test('key round-trips and sorts chronologically', () {
      final date = CalendarDate(2026, 12, 7);
      expect(date.key, 20261207);
      expect(CalendarDate.fromKey(20261207), date);
      expect(
        CalendarDate(2026, 12, 31).key < CalendarDate(2027, 1, 1).key,
        isTrue,
      );
    });

    test('day arithmetic across month, year and leap boundaries', () {
      expect(CalendarDate(2026, 12, 31).addDays(1), CalendarDate(2027, 1, 1));
      expect(CalendarDate(2028, 2, 28).addDays(1), CalendarDate(2028, 2, 29));
      expect(CalendarDate(2026, 3, 1).addDays(-1), CalendarDate(2026, 2, 28));
      // Across a DST change (computed in UTC).
      expect(CalendarDate(2026, 3, 28).addDays(2), CalendarDate(2026, 3, 30));
    });

    test('from a local DateTime, comparisons, helpers', () {
      final date = CalendarDate.fromDateTime(DateTime(2026, 12, 7, 23, 59));
      expect(date, CalendarDate(2026, 12, 7));
      expect(date.yearMonth, YearMonth(2026, 12));
      expect(date.toLocalDateTime(), DateTime(2026, 12, 7));
      final later = CalendarDate(2026, 12, 8);
      expect(date.isBefore(later), isTrue);
      expect(later.isAfter(date), isTrue);
      expect(date.compareTo(later), -1);
      expect(CalendarDate.max(date, later), later);
      expect(CalendarDate.min(date, later), date);
      expect(date.hashCode, CalendarDate(2026, 12, 7).hashCode);
      expect(date.toString(), '2026-12-07');
    });
  });

  group('YearMonth', () {
    test('next/previous wrap the year', () {
      expect(YearMonth(2026, 12).next, YearMonth(2027, 1));
      expect(YearMonth(2027, 1).previous, YearMonth(2026, 12));
      expect(YearMonth(2026, 5).next, YearMonth(2026, 6));
      expect(YearMonth(2026, 5).previous, YearMonth(2026, 4));
    });

    test('first and last day, including February', () {
      expect(YearMonth(2028, 2).lastDay, CalendarDate(2028, 2, 29));
      expect(YearMonth(2026, 2).lastDay, CalendarDate(2026, 2, 28));
      expect(YearMonth(2026, 12).lastDay, CalendarDate(2026, 12, 31));
      expect(YearMonth(2026, 12).firstDay, CalendarDate(2026, 12, 1));
    });

    test('contains, key, comparisons, validation', () {
      final month = YearMonth(2026, 12);
      expect(month.contains(CalendarDate(2026, 12, 31)), isTrue);
      expect(month.contains(CalendarDate(2027, 1, 1)), isFalse);
      expect(month.contains(CalendarDate(2025, 12, 1)), isFalse);
      expect(month.key, 202612);
      expect(YearMonth.fromKey(202612), month);
      expect(month.isBefore(month.next), isTrue);
      expect(month.next.isAfter(month), isTrue);
      expect(month.compareTo(month.previous), 1);
      expect(month.hashCode, YearMonth(2026, 12).hashCode);
      expect(month.toString(), '2026-12');
      expect(() => YearMonth(2026, 0), throwsArgumentError);
    });
  });
}
