import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/domain/rules/sale_rules.dart';

import '../fixtures.dart';

void main() {
  late Fx fx;
  setUp(() => fx = Fx());

  test('returnable quantity and minimum sale quantity', () {
    final sale = fx.sell(1, 5, m(10), d(2026, 12, 1));
    final other = fx.sell(1, 5, m(10), d(2026, 12, 1));
    final r1 = fx.ret(sale, 2, d(2026, 12, 2));
    final r2 = fx.ret(sale, 1, d(2026, 12, 3));
    final foreign = fx.ret(other, 4, d(2026, 12, 3));
    final returns = [r1, r2, foreign];

    expect(returnableQuantity(sale, returns), 2);
    expect(returnableQuantity(sale, returns, excludingReturnId: r1.id), 4);
    expect(minimumSaleQuantity(sale.id, returns), 3);
    expect(minimumSaleQuantity(sale.id, const []), 1);

    final over = fx.ret(sale, 9, d(2026, 12, 4));
    expect(returnableQuantity(sale, [over]), 0);
  });

  test('return dates and how far a sale date can move', () {
    final sale = fx.sell(1, 5, m(10), d(2026, 12, 3));
    final today = d(2026, 12, 7);
    expect(isValidReturnDate(sale, d(2026, 12, 3), today), isTrue);
    expect(isValidReturnDate(sale, d(2026, 12, 2), today), isFalse);
    expect(isValidReturnDate(sale, d(2026, 12, 8), today), isFalse);

    expect(latestSaleDateAllowed(sale.id, const []), isNull);
    final returns = [
      fx.ret(sale, 1, d(2026, 12, 6)),
      fx.ret(sale, 1, d(2026, 12, 4)),
      fx.ret(fx.sell(1, 1, m(1), d(2026, 12, 1)), 1, d(2026, 12, 1)),
    ];
    expect(latestSaleDateAllowed(sale.id, returns), d(2026, 12, 4));
  });
}
