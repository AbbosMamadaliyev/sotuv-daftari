import 'package:intl/intl.dart';
import 'package:sotuv_daftari/core/money/money.dart';

/// Formats [Money] for display with pure integer arithmetic: locale digit
/// grouping (NBSP in uz/ru), locale decimal separator, the currency symbol
/// after the number, and a real minus sign (U+2212) for negatives.
///
/// Decimals: shown when the amount has a fraction, or always when
/// [alwaysShowDecimals] (USD, EUR). UZS amounts are whole, so they show none.
final class MoneyFormatter {
  factory MoneyFormatter({
    required String localeName,
    required String symbol,
    bool alwaysShowDecimals = false,
  }) {
    final symbols = NumberFormat.decimalPattern(localeName).symbols;
    return MoneyFormatter._(
      symbol: symbol,
      alwaysShowDecimals: alwaysShowDecimals,
      groupSeparator: symbols.GROUP_SEP,
      decimalSeparator: symbols.DECIMAL_SEP,
    );
  }

  const MoneyFormatter._({
    required this.symbol,
    required this.alwaysShowDecimals,
    required this.groupSeparator,
    required this.decimalSeparator,
  });

  final String symbol;
  final bool alwaysShowDecimals;
  final String groupSeparator;
  final String decimalSeparator;

  static const String minusSign = '\u2212';
  static const String _nbsp = '\u00A0';

  /// "1 500 000 soʻm", "−12,50 $".
  String format(Money amount) => symbol.isEmpty
      ? formatNumber(amount)
      : '${formatNumber(amount)}$_nbsp$symbol';

  /// The number only: "1 500 000", "12,50".
  String formatNumber(Money amount) {
    final minor = amount.minorUnits.abs();
    final major = minor ~/ Money.minorPerMajor;
    final fraction = minor % Money.minorPerMajor;
    final buffer = StringBuffer();
    if (amount.isNegative) buffer.write(minusSign);
    buffer.write(groupDigits(major.toString(), groupSeparator));
    if (fraction != 0 || alwaysShowDecimals) {
      buffer
        ..write(decimalSeparator)
        ..write(fraction.toString().padLeft(2, '0'));
    }
    return buffer.toString();
  }
}

/// Inserts [separator] between groups of three digits: "1500000" → "1 500 000".
String groupDigits(String digits, String separator) {
  final firstGroup = digits.length % 3 == 0 ? 3 : digits.length % 3;
  final buffer = StringBuffer(digits.substring(0, firstGroup));
  for (var i = firstGroup; i < digits.length; i += 3) {
    buffer
      ..write(separator)
      ..write(digits.substring(i, i + 3));
  }
  return buffer.toString();
}
