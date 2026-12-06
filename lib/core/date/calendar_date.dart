import 'package:sotuv_daftari/core/date/year_month.dart';

/// A date without time or time zone (records have dates, not timestamps).
/// Stored as `int yyyymmdd`, which sorts chronologically.
final class CalendarDate implements Comparable<CalendarDate> {
  /// Throws [ArgumentError] for impossible dates (e.g. 30 February).
  factory CalendarDate(int year, int month, int day) {
    final normalized = DateTime.utc(year, month, day);
    if (normalized.year != year ||
        normalized.month != month ||
        normalized.day != day ||
        year < 1 ||
        year > 9999) {
      throw ArgumentError('Invalid date: $year-$month-$day');
    }
    return CalendarDate._(year, month, day);
  }

  const CalendarDate._(this.year, this.month, this.day);

  /// The local calendar date of [dateTime].
  factory CalendarDate.fromDateTime(DateTime dateTime) =>
      CalendarDate._(dateTime.year, dateTime.month, dateTime.day);

  /// From the stored `yyyymmdd` form.
  factory CalendarDate.fromKey(int key) =>
      CalendarDate(key ~/ 10000, key ~/ 100 % 100, key % 100);

  final int year;
  final int month;
  final int day;

  /// `yyyymmdd`, e.g. 20261207.
  int get key => year * 10000 + month * 100 + day;

  YearMonth get yearMonth => YearMonth(year, month);

  /// Calendar arithmetic in UTC, so DST never shifts the result.
  CalendarDate addDays(int days) =>
      CalendarDate.fromDateTime(DateTime.utc(year, month, day + days));

  /// Midnight of this date in local time (for formatting and pickers).
  DateTime toLocalDateTime() => DateTime(year, month, day);

  bool isBefore(CalendarDate other) => key < other.key;
  bool isAfter(CalendarDate other) => key > other.key;

  static CalendarDate max(CalendarDate a, CalendarDate b) =>
      a.key >= b.key ? a : b;
  static CalendarDate min(CalendarDate a, CalendarDate b) =>
      a.key <= b.key ? a : b;

  @override
  int compareTo(CalendarDate other) => key.compareTo(other.key);

  @override
  bool operator ==(Object other) => other is CalendarDate && other.key == key;

  @override
  int get hashCode => key.hashCode;

  @override
  String toString() =>
      '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
}
