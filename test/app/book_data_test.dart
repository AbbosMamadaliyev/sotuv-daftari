import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/domain/entities/app_settings.dart';
import 'package:sotuv_daftari/domain/entities/book.dart';
import 'package:sotuv_daftari/domain/reports/month_summary.dart';

import '../domain/fixtures.dart';

void main() {
  const settings = AppSettings(currencyCode: 'UZS', currencySymbol: 'soʻm');
  final nov = YearMonth(2026, 11);
  final dec = YearMonth(2026, 12);

  late BookData data;

  setUp(() {
    final fx = Fx();
    data = BookData(
      book: Book(
        products: const [],
        purchases: [
          fx.buy(1, 10, m(10000), d(2026, 11, 20)),
          fx.buy(1, 5, m(13000), d(2026, 12, 2)),
        ],
        sales: [
          fx.sell(1, 2, m(15000), d(2026, 11, 25)),
          fx.sell(1, 4, m(16000), d(2026, 12, 6)),
        ],
        returns: const [],
        adjustments: const [],
        payments: const [],
        expenseCategories: const [],
        expenses: const [],
      ),
      settings: settings,
    );
  });

  MonthSummary expected(YearMonth month, CalendarDate today) => summarizeMonth(
    month: month,
    today: today,
    ledger: data.ledger,
    sales: data.book.sales,
    purchases: data.book.purchases,
  );

  test('summaryOf equals summarizeMonth for past and current months', () {
    final today = d(2026, 12, 7);
    expect(data.summaryOf(nov, today), expected(nov, today));
    expect(data.summaryOf(dec, today), expected(dec, today));
    expect(data.summaryOf(nov, today).profit, m(10000));
  });

  test('a past month is computed once per book; settings keep it', () {
    final today = d(2026, 12, 7);
    final first = data.summaryOf(nov, today);
    expect(identical(data.summaryOf(nov, d(2027, 3, 1)), first), isTrue);
    final renamed = data.withSettings(
      const AppSettings(currencyCode: 'UZS', currencySymbol: 'сум'),
    );
    expect(identical(renamed.summaryOf(nov, today), first), isTrue);
  });

  test('the current month follows today (stock as of today)', () {
    final early = data.summaryOf(dec, d(2026, 12, 3));
    final later = data.summaryOf(dec, d(2026, 12, 7));
    expect(early.stockAsOf, d(2026, 12, 3));
    expect(later.stockAsOf, d(2026, 12, 7));
    // Before the sale on the 6th: 8 + 5 pieces; after it: 9.
    expect(early.stockLeft.quantity, 13);
    expect(later.stockLeft.quantity, 9);
  });
}
