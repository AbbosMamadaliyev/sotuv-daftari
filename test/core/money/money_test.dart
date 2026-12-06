import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/money/money.dart';

void main() {
  test('construction and arithmetic stay in integer minor units', () {
    expect(const Money.major(1500).minorUnits, 150000);
    expect(const Money(150) + const Money(250), const Money(400));
    expect(const Money(150) - const Money(250), const Money(-100));
    expect(-const Money(5), const Money(-5));
    expect(const Money(1250) * 3, const Money(3750));
    expect(const Money(-7).abs(), const Money(7));
    expect(const Money(7).abs(), const Money(7));
  });

  test('predicates and comparison', () {
    expect(Money.zero.isZero, isTrue);
    expect(const Money(-1).isNegative, isTrue);
    expect(const Money(1).isPositive, isTrue);
    expect(const Money(1) < const Money(2), isTrue);
    expect(const Money(2) <= const Money(2), isTrue);
    expect(const Money(3) > const Money(2), isTrue);
    expect(const Money(2) >= const Money(3), isFalse);
    expect(const Money(1).compareTo(const Money(2)), -1);
    expect(Money.min(const Money(1), const Money(2)), const Money(1));
    expect(Money.max(const Money(1), const Money(2)), const Money(2));
    expect(Money.sum(const [Money(1), Money(2), Money(3)]), const Money(6));
    expect(Money.sum(const []), Money.zero);
  });

  test('equality and toString', () {
    expect(const Money(5), const Money(5));
    expect(const Money(5).hashCode, const Money(5).hashCode);
    expect(const Money(5) == const Money(6), isFalse);
    expect(const Money(150005).toString(), 'Money(1500.05)');
    expect(const Money(-250).toString(), 'Money(-2.50)');
  });
}
