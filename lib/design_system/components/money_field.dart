import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:sotuv_daftari/core/money/money_formatter.dart';
import 'package:sotuv_daftari/core/money/money_input.dart';
import 'package:sotuv_daftari/design_system/components/form_fields.dart';
import 'package:sotuv_daftari/design_system/theme/theme_context.dart';
import 'package:sotuv_daftari/design_system/tokens/spacing.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Money input: numeric keypad, live thousands grouping while typing
/// ("1 500 000"), the currency symbol after the number, inline error.
/// Read the value with `parseMoneyInput(controller.text, …)`.
class MoneyField extends StatelessWidget {
  const MoneyField({
    required this.controller,
    required this.symbol,
    this.allowDecimals = true,
    this.label,
    this.hint,
    this.errorText,
    this.focusNode,
    this.autofocus = false,
    this.onChanged,
    this.textInputAction,
    this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;

  /// Currency symbol shown after the number ("soʻm").
  final String symbol;

  /// False for UZS: whole amounts only.
  final bool allowDecimals;
  final String? label;
  final String? hint;
  final String? errorText;
  final FocusNode? focusNode;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final localeName = AppLocalizations.of(context).localeName;
    final decimalSeparator = NumberFormat.decimalPattern(
      localeName,
    ).symbols.DECIMAL_SEP;
    final field = TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      style: context.type.amount,
      keyboardType: TextInputType.numberWithOptions(decimal: allowDecimals),
      textInputAction: textInputAction,
      inputFormatters: [
        MoneyTypingFormatter(
          allowDecimals: allowDecimals,
          decimalSeparator: decimalSeparator,
        ),
      ],
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: context.type.amount.copyWith(color: c.textTertiary),
        errorText: errorText,
        // An icon slot, not suffixText: the currency stays visible while the
        // field is empty and unfocused ("0 soʻm").
        suffixIcon: Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.s8,
            right: AppSpacing.s16,
          ),
          child: ExcludeSemantics(
            child: Text(
              symbol,
              style: context.type.body.copyWith(color: c.textSecondary),
            ),
          ),
        ),
        suffixIconConstraints: const BoxConstraints(),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12 + AppSpacing.s2,
        ),
      ),
    );
    // Read as one: "Price (1 pc), soʻm, 1 200, text field".
    final labelled = Semantics(
      label: label == null ? symbol : '$label, $symbol',
      child: field,
    );
    if (label == null) return labelled;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: FieldLabel(label!)),
        labelled,
      ],
    );
  }
}

/// Re-formats money while it is typed: groups the integer part with
/// [groupSeparator] and keeps at most one decimal mark (typed `.` or `,`,
/// shown as [decimalSeparator]) with up to two digits when [allowDecimals].
/// Anything else is dropped; more than [InputLimits.maxMajorDigits] integer
/// digits keeps the old value. The caret stays after the same digit.
class MoneyTypingFormatter extends TextInputFormatter {
  MoneyTypingFormatter({
    required this.allowDecimals,
    required this.decimalSeparator,
    this.groupSeparator = ' ',
  });

  final bool allowDecimals;
  final String decimalSeparator;
  final String groupSeparator;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var raw = newValue.text;
    var caret = newValue.selection.isValid
        ? newValue.selection.extentOffset.clamp(0, raw.length)
        : raw.length;

    // Backspace over a group separator removes the digit before it.
    final deletedOne =
        oldValue.text.length - raw.length == 1 &&
        caret < oldValue.text.length &&
        oldValue.text[caret] == groupSeparator &&
        oldValue.text.substring(0, caret) == raw.substring(0, caret);
    if (deletedOne && caret > 0) {
      raw = raw.substring(0, caret - 1) + raw.substring(caret);
      caret -= 1;
    }

    final integer = StringBuffer();
    final fraction = StringBuffer();
    var hasMark = false;
    var beforeCaret = 0;
    for (var i = 0; i < raw.length; i++) {
      final unit = raw.codeUnitAt(i);
      final isDigit = unit >= 0x30 && unit <= 0x39;
      if (isDigit) {
        if (hasMark) {
          if (fraction.length >= 2) continue;
          fraction.writeCharCode(unit);
        } else {
          integer.writeCharCode(unit);
        }
        if (i < caret) beforeCaret++;
      } else if (allowDecimals &&
          !hasMark &&
          (raw[i] == '.' || raw[i] == ',' || raw[i] == decimalSeparator)) {
        hasMark = true;
        if (i < caret) beforeCaret++;
      }
    }

    var digits = integer.toString();
    final stripped = digits.replaceFirst(RegExp('^0+'), '');
    final removedZeros = digits.length - stripped.length;
    digits = stripped;
    beforeCaret = beforeCaret > removedZeros ? beforeCaret - removedZeros : 0;
    if (digits.isEmpty && (hasMark || removedZeros > 0)) {
      digits = '0';
      if (hasMark && beforeCaret > 0) beforeCaret++;
    }
    if (digits.length > InputLimits.maxMajorDigits) return oldValue;

    final text = StringBuffer(
      digits.isEmpty ? '' : groupDigits(digits, groupSeparator),
    );
    if (hasMark) {
      text
        ..write(decimalSeparator)
        ..write(fraction);
    }
    final formatted = text.toString();

    var offset = 0;
    var seen = 0;
    while (offset < formatted.length && seen < beforeCaret) {
      if (formatted[offset] != groupSeparator) seen++;
      offset++;
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
