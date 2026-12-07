import 'package:drift/drift.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/money/money.dart';

/// Money as `INTEGER` minor units (fixed scale 2, spec §4.6).
final class MoneyConverter extends TypeConverter<Money, int> {
  const MoneyConverter();

  @override
  Money fromSql(int fromDb) => Money(fromDb);

  @override
  int toSql(Money value) => value.minorUnits;
}

/// A record date as `INTEGER yyyymmdd` (sortable, readable in backups).
final class CalendarDateConverter extends TypeConverter<CalendarDate, int> {
  const CalendarDateConverter();

  @override
  CalendarDate fromSql(int fromDb) => CalendarDate.fromKey(fromDb);

  @override
  int toSql(CalendarDate value) => value.key;
}

/// A month as `INTEGER yyyymm`.
final class YearMonthConverter extends TypeConverter<YearMonth, int> {
  const YearMonthConverter();

  @override
  YearMonth fromSql(int fromDb) => YearMonth.fromKey(fromDb);

  @override
  int toSql(YearMonth value) => value.key;
}

/// A UTC instant as `INTEGER` milliseconds since the epoch. Millisecond
/// precision keeps the entry order of records saved within one second
/// (`createdAt` breaks same-date ties, spec §4.7.1); Drift's own `DateTime`
/// column stores whole seconds.
final class UtcMillisConverter extends TypeConverter<DateTime, int> {
  const UtcMillisConverter();

  @override
  DateTime fromSql(int fromDb) =>
      DateTime.fromMillisecondsSinceEpoch(fromDb, isUtc: true);

  @override
  int toSql(DateTime value) => value.toUtc().millisecondsSinceEpoch;
}
