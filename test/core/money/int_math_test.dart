import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/money/int_math.dart';

void main() {
  test('divRound rounds halves away from zero', () {
    expect(divRound(10, 4), 3); // 2.5
    expect(divRound(9, 4), 2); // 2.25
    expect(divRound(11, 4), 3); // 2.75
    expect(divRound(-10, 4), -3);
    expect(divRound(-9, 4), -2);
    expect(divRound(0, 7), 0);
    expect(divRound(10000, 3), 3333);
    expect(divRound(6667, 2), 3334);
  });

  test('mulDivRound uses the fast path for small operands', () {
    expect(mulDivRound(10000, 1, 3), 3333);
    expect(mulDivRound(10000, 2, 3), 6667);
    expect(mulDivRound(-10000, 2, 3), -6667);
  });

  test('mulDivRound survives products beyond 64 bits', () {
    const value = 999998999999000001; // ≈ 1e18
    expect(mulDivRound(value, 999998, 999999), 999997999999000002);
    expect(mulDivRound(value, 1, 999999), 999999999999);
    expect(mulDivRound(-value, 1, 999999), -999999999999);
    // Half-way with big operands: (2^62 * 3) / 2 → exact; (2^62+1)*3/2 → .5
    const big = 4611686018427387904; // 2^62
    expect(mulDivRound(big, 2, 4), big ~/ 2);
    expect(mulDivRound(big + 1, 3, 6), big ~/ 2 + 1);
    expect(mulDivRound(-(big + 1), 3, 6), -(big ~/ 2) - 1);
  });
}
