import 'package:sotuv_daftari/core/date/calendar_date.dart';

/// A calendar month. Months are only a filter over record dates (spec §4.1).
final class YearMonth implements Comparable<YearMonth> {
  factory YearMonth(int year, int month) {
    if (month < 1 || month > 12 || year < 1 || year > 9999) {
      throw ArgumentError('Invalid month: $year-$month');
    }
    return YearMonth._(year, month);
  }

  const YearMonth._(this.year, this.month);

  /// From the stored `yyyymm` form.
  factory YearMonth.fromKey(int key) => YearMonth(key ~/ 100, key % 100);

  final int year;
  final int month;

  /// `yyyymm`, e.g. 202612.
  int get key => year * 100 + month;

  YearMonth get next =>
      month == 12 ? YearMonth._(year + 1, 1) : YearMonth._(year, month + 1);

  YearMonth get previous =>
      month == 1 ? YearMonth._(year - 1, 12) : YearMonth._(year, month - 1);

  CalendarDate get firstDay => CalendarDate(year, month, 1);

  CalendarDate get lastDay => next.firstDay.addDays(-1);

  bool contains(CalendarDate date) => date.year == year && date.month == month;

  bool isBefore(YearMonth other) => key < other.key;
  bool isAfter(YearMonth other) => key > other.key;

  @override
  int compareTo(YearMonth other) => key.compareTo(other.key);

  @override
  bool operator ==(Object other) => other is YearMonth && other.key == key;

  @override
  int get hashCode => key.hashCode;

  @override
  String toString() => '$year-${month.toString().padLeft(2, '0')}';
}
