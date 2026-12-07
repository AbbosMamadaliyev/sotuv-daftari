import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sotuv_daftari/core/money/money_input.dart';
import 'package:sotuv_daftari/design_system/icons/app_icons.dart';
import 'package:sotuv_daftari/design_system/theme/theme_context.dart';
import 'package:sotuv_daftari/design_system/tokens/shape.dart';
import 'package:sotuv_daftari/design_system/tokens/spacing.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Whole-piece quantity: large − / + buttons (≥ 48) around a number that can
/// also be typed. Buttons disable at [min] / [max]; an emptied or invalid
/// typed value reverts to [value] when the field loses focus.
class QuantityStepper extends StatefulWidget {
  const QuantityStepper({
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = InputLimits.maxQuantity,
    this.enabled = true,
    super.key,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final bool enabled;

  @override
  State<QuantityStepper> createState() => _QuantityStepperState();
}

class _QuantityStepperState extends State<QuantityStepper> {
  late final TextEditingController _controller = TextEditingController(
    text: '${widget.value}',
  );
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(QuantityStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (parseQuantityInput(_controller.text) != widget.value) {
      _setText(widget.value);
    }
  }

  @override
  void dispose() {
    _focus
      ..removeListener(_onFocusChange)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!_focus.hasFocus) _setText(widget.value);
  }

  void _setText(int value) {
    final text = '$value';
    if (_controller.text == text) return;
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _step(int delta) {
    final next = (widget.value + delta).clamp(widget.min, widget.max);
    if (next == widget.value) return;
    HapticFeedback.selectionClick();
    widget.onChanged(next);
  }

  void _typed(String text) {
    final parsed = parseQuantityInput(text);
    if (parsed != null && parsed >= widget.min && parsed <= widget.max) {
      widget.onChanged(parsed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final canDecrease = widget.enabled && widget.value > widget.min;
    final canIncrease = widget.enabled && widget.value < widget.max;
    return Container(
      constraints: const BoxConstraints(minHeight: AppSizes.controlLarge),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadii.controlBorder,
        border: Border.all(color: widget.enabled ? c.borderStrong : c.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepButton(
            icon: AppIcons.minus,
            tooltip: l10n.quantityDecrease,
            onPressed: canDecrease ? () => _step(-1) : null,
          ),
          IntrinsicWidth(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: AppSizes.minTouch),
              child: Semantics(
                label: l10n.fieldQuantity,
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  enabled: widget.enabled,
                  textAlign: TextAlign.center,
                  style: context.type.amount,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter('${widget.max}'.length),
                  ],
                  onChanged: _typed,
                  decoration: const InputDecoration(
                    isDense: true,
                    filled: false,
                    contentPadding: EdgeInsets.symmetric(
                      vertical: AppSpacing.s12,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                  ),
                ),
              ),
            ),
          ),
          _StepButton(
            icon: AppIcons.add,
            tooltip: l10n.quantityIncrease,
            onPressed: canIncrease ? () => _step(1) : null,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      constraints: const BoxConstraints(
        minWidth: AppSizes.minTouch + AppSpacing.s4,
        minHeight: AppSizes.controlLarge - AppSizes.hairline * 2,
      ),
      style: IconButton.styleFrom(
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.controlBorder,
        ),
      ),
      icon: Icon(
        icon,
        size: AppSizes.icon,
        color: onPressed == null ? c.textTertiary : c.accent,
      ),
    );
  }
}
