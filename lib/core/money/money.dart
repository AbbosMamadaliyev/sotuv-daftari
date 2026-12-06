/// An amount of money in minor units with one fixed scale of 2 (×100) for
/// every currency (spec §4.6), so a symbol-only currency change never alters
/// a stored number. Never use `double` for money.
final class Money implements Comparable<Money> {
  const Money(this.minorUnits);

  /// [major] whole units, e.g. `Money.major(1500)` = 1 500.00.
  const Money.major(int major) : minorUnits = major * minorPerMajor;

  static const int minorPerMajor = 100;
  static const Money zero = Money(0);

  final int minorUnits;

  bool get isZero => minorUnits == 0;
  bool get isNegative => minorUnits < 0;
  bool get isPositive => minorUnits > 0;

  Money operator +(Money other) => Money(minorUnits + other.minorUnits);
  Money operator -(Money other) => Money(minorUnits - other.minorUnits);
  Money operator -() => Money(-minorUnits);

  /// Unit price × quantity.
  Money operator *(int factor) => Money(minorUnits * factor);

  bool operator <(Money other) => minorUnits < other.minorUnits;
  bool operator <=(Money other) => minorUnits <= other.minorUnits;
  bool operator >(Money other) => minorUnits > other.minorUnits;
  bool operator >=(Money other) => minorUnits >= other.minorUnits;

  Money abs() => minorUnits < 0 ? Money(-minorUnits) : this;

  static Money min(Money a, Money b) => a <= b ? a : b;
  static Money max(Money a, Money b) => a >= b ? a : b;

  static Money sum(Iterable<Money> values) {
    var total = 0;
    for (final value in values) {
      total += value.minorUnits;
    }
    return Money(total);
  }

  @override
  int compareTo(Money other) => minorUnits.compareTo(other.minorUnits);

  @override
  bool operator ==(Object other) =>
      other is Money && other.minorUnits == minorUnits;

  @override
  int get hashCode => minorUnits.hashCode;

  @override
  String toString() {
    final sign = minorUnits < 0 ? '-' : '';
    final abs = minorUnits.abs();
    final fraction = (abs % minorPerMajor).toString().padLeft(2, '0');
    return 'Money($sign${abs ~/ minorPerMajor}.$fraction)';
  }
}
