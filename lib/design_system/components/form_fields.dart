import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sotuv_daftari/design_system/icons/app_icons.dart';
import 'package:sotuv_daftari/design_system/theme/theme_context.dart';
import 'package:sotuv_daftari/design_system/tokens/shape.dart';
import 'package:sotuv_daftari/design_system/tokens/spacing.dart';
import 'package:sotuv_daftari/design_system/tokens/typography.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Label above a field ("Product", "Quantity").
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.s8),
    child: Text(
      text,
      style: context.type.calloutStrong.copyWith(
        color: context.colors.textSecondary,
      ),
    ),
  );
}

/// A labelled single-line (or note) text input. Errors are inline, in plain
/// words, never a popup.
class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.controller,
    this.label,
    this.hint,
    this.errorText,
    this.helperText,
    this.focusNode,
    this.autofocus = false,
    this.maxLength,
    this.multiline = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.sentences,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    super.key,
  });

  final TextEditingController controller;
  final String? label;
  final String? hint;
  final String? errorText;
  final String? helperText;
  final FocusNode? focusNode;
  final bool autofocus;

  /// Hard limit (spec §4.7.13: 100 single-line, 1 000 notes); no counter.
  final int? maxLength;
  final bool multiline;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      enabled: enabled,
      style: context.type.body,
      minLines: multiline ? 3 : 1,
      maxLines: multiline ? 6 : 1,
      keyboardType: multiline ? TextInputType.multiline : keyboardType,
      textInputAction: multiline ? TextInputAction.newline : textInputAction,
      textCapitalization: textCapitalization,
      inputFormatters: [
        if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
      ],
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: hint,
        errorText: errorText,
        helperText: helperText,
      ),
    );
    if (label == null) return field;
    // The label is read with the field (a screen reader announces "Name,
    // text field"), not as a separate line before it.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: FieldLabel(label!)),
        Semantics(label: label, child: field),
      ],
    );
  }
}

/// Search input on a sunken background with a clear button.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    required this.controller,
    this.hint,
    this.autofocus = false,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final String? hint;
  final bool autofocus;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    const noBorder = OutlineInputBorder(
      borderRadius: AppRadii.controlBorder,
      borderSide: BorderSide.none,
    );
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        style: context.type.body,
        textInputAction: TextInputAction.search,
        textCapitalization: TextCapitalization.sentences,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        decoration: InputDecoration(
          hintText: hint ?? l10n.searchHint,
          filled: true,
          fillColor: c.sunken,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s12,
            vertical: AppSpacing.s12,
          ),
          border: noBorder,
          enabledBorder: noBorder,
          focusedBorder: noBorder,
          prefixIcon: Icon(
            AppIcons.search,
            size: AppSizes.iconSmall,
            color: c.textSecondary,
          ),
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  tooltip: l10n.actionClear,
                  icon: Icon(
                    AppIcons.close,
                    size: AppSizes.iconSmall,
                    color: c.textSecondary,
                  ),
                  onPressed: () {
                    controller.clear();
                    onChanged?.call('');
                  },
                ),
        ),
      ),
    );
  }
}

/// Two fields side by side (quantity + price) that stack vertically when the
/// screen is too narrow for both at the current text size, so a number is
/// never clipped.
class FieldPair extends StatelessWidget {
  const FieldPair({required this.leading, required this.trailing, super.key});

  /// Hugs its content (e.g. the quantity stepper).
  final Widget leading;

  /// Takes the rest of the row (e.g. the price).
  final Widget trailing;

  /// Width needed for both fields at text scale 1.
  static const double sideBySideWidth = 340;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final needed = MediaQuery.textScalerOf(context).scale(sideBySideWidth);
      if (constraints.maxWidth >= needed) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            leading,
            const SizedBox(width: AppSpacing.s12),
            Expanded(child: trailing),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(alignment: Alignment.centerLeft, child: leading),
          const SizedBox(height: AppSpacing.s12),
          trailing,
        ],
      );
    },
  );
}

/// A form problem under a field that has no error slot of its own (the
/// product picker, a date row) — plain words in the negative colour.
class FieldError extends StatelessWidget {
  const FieldError(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.s4),
    child: Text(
      text,
      style: context.type.callout.copyWith(color: context.colors.negative),
    ),
  );
}

/// "Total ····· 45 000 soʻm": a computed amount under the fields that make
/// it, label on the left, value on the right in tabular figures.
class AmountLine extends StatelessWidget {
  const AmountLine({
    required this.label,
    required this.value,
    this.detail,
    super.key,
  });

  final String label;
  final String value;

  /// A quieter line under the value ("loss at cost").
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              // The label wraps; the amount keeps its width at the end.
              Expanded(
                child: Text(
                  label,
                  style: context.type.callout.copyWith(color: c.textSecondary),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Text(
                value,
                textAlign: TextAlign.end,
                style: context.type.headline.tabular,
              ),
            ],
          ),
          if (detail != null)
            Text(
              detail!,
              textAlign: TextAlign.end,
              style: context.type.callout.copyWith(color: c.textSecondary),
            ),
        ],
      ),
    );
  }
}
