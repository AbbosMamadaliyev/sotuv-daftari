import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/format/month_title.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('uz');
    await initializeDateFormatting('ru');
  });

  test('formats a capitalized stand-alone month title', () {
    expect(formatMonthTitle(YearMonth(2026, 12), 'uz'), 'Dekabr 2026');
    expect(formatMonthTitle(YearMonth(2026, 12), 'ru'), 'Декабрь 2026');
    expect(formatMonthTitle(YearMonth(2027, 1), 'ru'), 'Январь 2027');
    expect(formatMonthTitle(YearMonth(2024, 2), 'uz'), 'Fevral 2024');
  });

  test('capitalizeFirst', () {
    expect(capitalizeFirst(''), '');
    expect(capitalizeFirst('декабрь'), 'Декабрь');
    expect(capitalizeFirst('oʻrik'), 'Oʻrik');
    expect(capitalizeFirst('A'), 'A');
  });
}
