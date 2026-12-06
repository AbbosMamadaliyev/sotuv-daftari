/// Integer helpers for money math. No floating point anywhere.
library;

// Largest |x| for which x * x still fits in a 64-bit signed int.
const int _safeFactor = 3037000499;

/// `round(numerator / denominator)`, halves rounded away from zero.
/// [denominator] must be > 0.
int divRound(int numerator, int denominator) {
  assert(denominator > 0, 'denominator must be positive');
  final quotient = numerator ~/ denominator;
  final remainder = numerator.remainder(denominator).abs();
  if (remainder * 2 >= denominator) {
    return numerator >= 0 ? quotient + 1 : quotient - 1;
  }
  return quotient;
}

/// `round(a * b / c)` without overflow (falls back to [BigInt] for large
/// operands), halves rounded away from zero. [c] must be > 0.
int mulDivRound(int a, int b, int c) {
  assert(c > 0, 'divisor must be positive');
  if (a.abs() <= _safeFactor && b.abs() <= _safeFactor) {
    return divRound(a * b, c);
  }
  final product = BigInt.from(a) * BigInt.from(b);
  final divisor = BigInt.from(c);
  final quotient = product ~/ divisor;
  final remainder = product.remainder(divisor).abs();
  if (remainder * BigInt.two >= divisor) {
    return (product.isNegative ? quotient - BigInt.one : quotient + BigInt.one)
        .toInt();
  }
  return quotient.toInt();
}
