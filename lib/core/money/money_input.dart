import 'package:sotuv_daftari/core/money/money.dart';

/// Input limits (keep every `price × quantity` and every ledger value far
/// from 64-bit overflow).
abstract final class InputLimits {
  /// Largest accepted amount: 9 999 999 999.99 (10 integer digits).
  static const int maxMajorDigits = 10;
  static const Money maxAmount = Money(999999999999);

  /// Largest accepted quantity of pieces in one record.
  static const int maxQuantity = 999999;
}

/// Parses money typed by a user. Accepts grouping with spaces, NBSP, narrow
/// NBSP, apostrophes, dots or commas ("1 500 000", "1.500.000", "1,500").
/// A final `,` or `.` followed by one or two digits is the decimal separator
/// ("12,5" = 12.50). Returns `null` for anything else: empty text, letters,
/// negative numbers, more than 2 decimals, a fraction when [allowDecimals] is
/// false (UZS), or more than [InputLimits.maxMajorDigits] integer digits.
Money? parseMoneyInput(String text, {bool allowDecimals = true}) {
  final compact = text.replaceAll(_groupingNoise, '');
  if (compact.isEmpty || !_allowedChars.hasMatch(compact)) return null;

  var integerPart = compact;
  var fractionPart = '';
  final decimal = _decimalTail.firstMatch(compact);
  if (decimal != null) {
    integerPart = compact.substring(0, decimal.start);
    fractionPart = decimal.group(1)!;
    // "1,234,5": the same character can't be both grouping and decimal.
    if (integerPart.contains(compact[decimal.start])) return null;
  }
  // Remaining separators must be thousands grouping: groups of exactly 3.
  if (integerPart.contains(_separator)) {
    if (!_groupedInteger.hasMatch(integerPart)) return null;
    integerPart = integerPart.replaceAll(_separator, '');
  }
  if (integerPart.isEmpty) integerPart = '0';
  final digitsOnly = integerPart.replaceFirst(_leadingZeros, '');
  if (digitsOnly.length > InputLimits.maxMajorDigits) return null;

  final fraction = int.parse(fractionPart.padRight(2, '0'));
  if (!allowDecimals && fraction != 0) return null;
  return Money(int.parse(integerPart) * Money.minorPerMajor + fraction);
}

/// Parses a typed quantity of pieces: digits (grouping spaces allowed),
/// 1…[InputLimits.maxQuantity]. Returns `null` otherwise.
int? parseQuantityInput(String text) {
  final compact = text.replaceAll(_groupingNoise, '');
  if (compact.isEmpty || !_digits.hasMatch(compact)) return null;
  if (compact.length > 7) return null;
  final value = int.parse(compact);
  if (value < 1 || value > InputLimits.maxQuantity) return null;
  return value;
}

final RegExp _groupingNoise = RegExp('[\\s\u00A0\u202F\u0027\u2019]');
final RegExp _allowedChars = RegExp(r'^[0-9.,]+$');
final RegExp _decimalTail = RegExp(r'[.,]([0-9]{1,2})$');
final RegExp _separator = RegExp('[.,]');
final RegExp _groupedInteger = RegExp(r'^[0-9]{1,3}([.,][0-9]{3})+$');
final RegExp _leadingZeros = RegExp('^0+');
final RegExp _digits = RegExp(r'^[0-9]+$');
