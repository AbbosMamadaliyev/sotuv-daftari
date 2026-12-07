import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/core/money/money_formatter.dart';
import 'package:sotuv_daftari/core/money/money_input.dart';

void main() {
  group('MoneyFormatter', () {
    test('uz: NBSP grouping, symbol after, whole amounts without decimals', () {
      final f = MoneyFormatter(localeName: 'uz', symbol: 'soʻm');
      expect(
        f.format(const Money.major(1500000)),
        '1\u00A0500\u00A0000\u00A0soʻm',
      );
      expect(f.format(Money.zero), '0\u00A0soʻm');
      expect(f.format(const Money.major(999)), '999\u00A0soʻm');
      expect(f.format(const Money.major(1000)), '1\u00A0000\u00A0soʻm');
    });

    test('fractions are shown when present, with the locale comma', () {
      final f = MoneyFormatter(localeName: 'ru', symbol: '₽');
      expect(f.format(const Money(123456)), '1\u00A0234,56\u00A0₽');
      expect(f.format(const Money(105)), '1,05\u00A0₽');
      expect(f.format(const Money(100)), '1\u00A0₽');
    });

    test('USD/EUR always show two decimals', () {
      final f = MoneyFormatter(
        localeName: 'uz',
        symbol: r'$',
        alwaysShowDecimals: true,
      );
      expect(f.format(const Money.major(12)), '12,00\u00A0\$');
    });

    test('negatives use a real minus sign; empty symbol = number only', () {
      final f = MoneyFormatter(localeName: 'uz', symbol: '');
      expect(f.format(const Money.major(-2500)), '\u22122\u00A0500');
      expect(f.formatNumber(const Money(-5)), '\u22120,05');
    });

    test('UZS: whole so\u02bbm only, rounded half away from zero', () {
      final f = MoneyFormatter(
        localeName: 'uz',
        symbol: 'so\u02bbm',
        wholeUnits: true,
      );
      // An average cost: 44 388,89 \u2192 44 389.
      expect(f.format(const Money(4438889)), '44\u00a0389\u00a0so\u02bbm');
      expect(f.formatNumber(const Money(4438849)), '44\u00a0388');
      expect(f.formatNumber(const Money(50)), '1');
      expect(f.formatNumber(const Money(-1218519)), '\u221212\u00a0185');
      expect(f.formatNumber(const Money(-150)), '\u22122');
      expect(
        f.formatNumber(const Money(99999999950)),
        '1\u00a0000\u00a0000\u00a0000',
      );
      // Rounding to zero never leaves a minus behind.
      expect(f.formatNumber(const Money(-40)), '0');
      expect(f.formatNumber(Money.zero), '0');
    });
  });

  test('groupDigits', () {
    expect(groupDigits('1', ' '), '1');
    expect(groupDigits('123', ' '), '123');
    expect(groupDigits('1234', ' '), '1 234');
    expect(groupDigits('123456', ' '), '123 456');
    expect(groupDigits('1234567', '.'), '1.234.567');
  });

  group('parseMoneyInput', () {
    test('accepts grouping as people type it', () {
      expect(parseMoneyInput('1500000'), const Money.major(1500000));
      expect(parseMoneyInput('1 500 000'), const Money.major(1500000));
      expect(
        parseMoneyInput('1\u00A0500\u00A0000'),
        const Money.major(1500000),
      );
      expect(parseMoneyInput('1\u202F500'), const Money.major(1500));
      expect(parseMoneyInput("1'500"), const Money.major(1500));
      expect(parseMoneyInput('1.500.000'), const Money.major(1500000));
      expect(parseMoneyInput('1,500,000'), const Money.major(1500000));
      expect(parseMoneyInput('1,500'), const Money.major(1500));
      expect(parseMoneyInput('  42 '), const Money.major(42));
      expect(parseMoneyInput('0'), Money.zero);
      expect(parseMoneyInput('007'), const Money.major(7));
    });

    test('a final separator with 1–2 digits is the decimal point', () {
      expect(parseMoneyInput('12,5'), const Money(1250));
      expect(parseMoneyInput('12.05'), const Money(1205));
      expect(parseMoneyInput('1 234,56'), const Money(123456));
      expect(parseMoneyInput('1.234,56'), const Money(123456));
      expect(parseMoneyInput('1,234.56'), const Money(123456));
      expect(parseMoneyInput(',5'), const Money(50));
    });

    test('rejects what it cannot read safely', () {
      expect(parseMoneyInput(''), isNull);
      expect(parseMoneyInput('   '), isNull);
      expect(parseMoneyInput('abc'), isNull);
      expect(parseMoneyInput('-5'), isNull);
      expect(parseMoneyInput('12,345,6'), isNull);
      expect(parseMoneyInput('1,2345'), isNull);
      expect(parseMoneyInput('12,'), isNull);
      expect(parseMoneyInput('1.2.3'), isNull);
      expect(parseMoneyInput('1,234,56'), isNull);
      expect(parseMoneyInput('1.234.5'), isNull);
      expect(parseMoneyInput('12345678901'), isNull); // 11 digits
    });

    test('limits: 10 integer digits', () {
      expect(parseMoneyInput('9999999999,99'), InputLimits.maxAmount);
      expect(parseMoneyInput('0000000000001'), const Money.major(1));
    });

    test('whole-number currencies (UZS) reject a fraction', () {
      expect(parseMoneyInput('1500,50', allowDecimals: false), isNull);
      expect(
        parseMoneyInput('1500,00', allowDecimals: false),
        const Money.major(1500),
      );
      expect(
        parseMoneyInput('1 500', allowDecimals: false),
        const Money.major(1500),
      );
    });
  });

  test('parseQuantityInput', () {
    expect(parseQuantityInput('1'), 1);
    expect(parseQuantityInput(' 12 '), 12);
    expect(parseQuantityInput('1 000'), 1000);
    expect(parseQuantityInput('999999'), InputLimits.maxQuantity);
    expect(parseQuantityInput('1000000'), isNull);
    expect(parseQuantityInput('12345678'), isNull);
    expect(parseQuantityInput('0'), isNull);
    expect(parseQuantityInput(''), isNull);
    expect(parseQuantityInput('1,5'), isNull);
    expect(parseQuantityInput('-1'), isNull);
  });
}
