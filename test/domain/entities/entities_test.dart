import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/domain/entities/app_settings.dart';
import 'package:sotuv_daftari/domain/entities/currency.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/entities/product.dart';

import '../fixtures.dart';

void main() {
  test('currencies: codes, decimals and default symbols', () {
    expect(AppCurrency.values.map((c) => c.code), [
      'UZS',
      'USD',
      'EUR',
      'RUB',
      'KZT',
      'KGS',
      'TJS',
      'TRY',
    ]);
    expect(AppCurrency.fallback, AppCurrency.uzs);
    expect(AppCurrency.fromCode('KZT'), AppCurrency.kzt);
    expect(AppCurrency.fromCode('XXX'), isNull);
    expect(AppCurrency.uzs.allowsDecimals, isFalse);
    expect(AppCurrency.usd.alwaysShowDecimals, isTrue);
    expect(AppCurrency.uzs.defaultSymbol('uz'), 'soʻm');
    expect(AppCurrency.uzs.defaultSymbol('ru'), 'сум');
    for (final c in AppCurrency.values) {
      expect(c.defaultSymbol('uz'), isNotEmpty);
      expect(c.defaultSymbol('ru'), isNotEmpty);
    }
  });

  test('records compare by value and compute totals', () {
    final fx = Fx();
    final sale = fx.sell(1, 3, m(150), d(2026, 12, 1), owed: true);
    expect(sale.total, m(450));
    expect(sale.isOwed, isTrue);
    final purchase = fx.buy(1, 4, const Money(250), d(2026, 12, 1));
    expect(purchase.total, const Money(1000));

    final created = DateTime.utc(2026);
    final a = Product(id: 1, name: 'Daftar', createdAt: created);
    expect(a, Product(id: 1, name: 'Daftar', createdAt: created));
    expect(a.isArchived, isFalse);

    const category = ExpenseCategory(id: 1, systemKey: ExpenseCategoryKey.rent);
    expect(category.props, [1, ExpenseCategoryKey.rent, null, false]);

    final settings = AppSettings(
      currencyCode: 'UZS',
      currencySymbol: 'soʻm',
      reopenedMonth: YearMonth(2026, 11),
    );
    expect(settings.remindersEnabled, isTrue);
    expect(settings.onboardingDone, isFalse);
    expect(settings.props, contains(YearMonth(2026, 11)));

    for (final record in [
      sale,
      purchase,
      fx.ret(sale, 1, d(2026, 12, 2)),
      fx.adj(1, -1, d(2026, 12, 2)),
      fx.pay(sale, m(10), d(2026, 12, 2)),
      fx.expense(m(5), d(2026, 12, 2)),
    ]) {
      expect(record.props, isNotEmpty);
    }
  });
}
