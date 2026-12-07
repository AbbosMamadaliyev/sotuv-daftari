import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/core/money/money_input.dart';
import 'package:sotuv_daftari/design_system/components/money_field.dart';

const nbsp = ' ';

void main() {
  final uzs = MoneyTypingFormatter(allowDecimals: false, decimalSeparator: ',');
  final usd = MoneyTypingFormatter(allowDecimals: true, decimalSeparator: ',');

  /// Types [keys] one by one at the end of the field.
  TextEditingValue type(MoneyTypingFormatter f, String keys) {
    var value = TextEditingValue.empty;
    for (final key in keys.split('')) {
      final text = value.text + key;
      value = f.formatEditUpdate(
        value,
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        ),
      );
    }
    return value;
  }

  test('groups thousands while typing and keeps the caret at the end', () {
    final value = type(uzs, '1500000');
    expect(value.text, '1${nbsp}500${nbsp}000');
    expect(value.selection.extentOffset, value.text.length);
    expect(
      parseMoneyInput(value.text, allowDecimals: false),
      const Money(150000000),
    );
  });

  test('whole amounts only: a typed comma or dot is dropped', () {
    expect(type(uzs, '12,5').text, '125');
    expect(type(uzs, '1.000').text, '1${nbsp}000');
  });

  test('decimals: one mark, shown as the locale separator, max 2 digits', () {
    expect(type(usd, '12.5').text, '12,5');
    expect(type(usd, '12,505').text, '12,50');
    expect(type(usd, '1,2,3').text, '1,23');
    expect(type(usd, ',5').text, '0,5');
    expect(parseMoneyInput(type(usd, '1234.5').text), const Money(123450));
  });

  test('drops letters, spaces and leading zeros', () {
    expect(type(uzs, '00a1 2-3').text, '123');
    expect(type(uzs, '0').text, '0');
  });

  test('refuses more than 10 integer digits', () {
    expect(type(uzs, '123456789012').text, '1${nbsp}234${nbsp}567${nbsp}890');
  });

  test('keeps the caret after the same digit when editing in the middle', () {
    const old = TextEditingValue(
      text: '1${nbsp}500',
      selection: TextSelection.collapsed(offset: 1),
    );
    // Insert "2" after the first digit: "12 500" -> regrouped "12 500".
    final result = uzs.formatEditUpdate(
      old,
      const TextEditingValue(
        text: '12${nbsp}500',
        selection: TextSelection.collapsed(offset: 2),
      ),
    );
    expect(result.text, '12${nbsp}500');
    expect(result.selection.extentOffset, 2);
  });

  test('backspace over a group separator deletes the digit before it', () {
    const old = TextEditingValue(
      text: '1${nbsp}500${nbsp}000',
      selection: TextSelection.collapsed(offset: 6),
    );
    // The platform removed the separator at index 5.
    final result = uzs.formatEditUpdate(
      old,
      const TextEditingValue(
        text: '1${nbsp}500000',
        selection: TextSelection.collapsed(offset: 5),
      ),
    );
    expect(result.text, '150${nbsp}000');
    expect(result.selection.extentOffset, 3);
  });
}
