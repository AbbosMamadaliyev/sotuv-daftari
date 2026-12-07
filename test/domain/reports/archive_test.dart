import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/domain/reports/archive.dart';

void main() {
  final dec = YearMonth(2026, 12);

  test('no records or only this month: nothing to archive', () {
    expect(archiveMonths(current: dec), isEmpty);
    expect(archiveMonths(current: dec, firstRecordMonth: dec), isEmpty);
  });

  test('past months newest first, gaps included, across the year', () {
    expect(
      archiveMonths(
        current: YearMonth(2027, 2),
        firstRecordMonth: YearMonth(2026, 10),
      ),
      [
        YearMonth(2027, 1),
        YearMonth(2026, 12),
        YearMonth(2026, 11),
        YearMonth(2026, 10),
      ],
    );
  });

  test('the reopened month is listed even before the first record', () {
    expect(
      archiveMonths(
        current: dec,
        firstRecordMonth: YearMonth(2026, 11),
        reopenedMonth: YearMonth(2026, 9),
      ),
      [YearMonth(2026, 11), YearMonth(2026, 10), YearMonth(2026, 9)],
    );
    expect(archiveMonths(current: dec, reopenedMonth: YearMonth(2026, 10)), [
      YearMonth(2026, 11),
      YearMonth(2026, 10),
    ]);
  });

  test('records after today (clock went back) add no months', () {
    expect(
      archiveMonths(current: dec, firstRecordMonth: YearMonth(2027, 1)),
      isEmpty,
    );
    expect(
      earliestMonth(current: dec, firstRecordMonth: YearMonth(2027, 1)),
      dec,
    );
  });

  test('earliest month is the earlier of the first record and reopened', () {
    expect(earliestMonth(current: dec), dec);
    expect(
      earliestMonth(current: dec, firstRecordMonth: YearMonth(2026, 8)),
      YearMonth(2026, 8),
    );
    expect(
      earliestMonth(
        current: dec,
        firstRecordMonth: YearMonth(2026, 8),
        reopenedMonth: YearMonth(2026, 3),
      ),
      YearMonth(2026, 3),
    );
  });
}
