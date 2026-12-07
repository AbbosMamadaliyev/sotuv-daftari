import 'package:flutter/material.dart';
import 'package:sotuv_daftari/design_system/theme/theme_context.dart';
import 'package:sotuv_daftari/design_system/tokens/colors.dart';
import 'package:sotuv_daftari/design_system/tokens/shape.dart';
import 'package:sotuv_daftari/design_system/tokens/spacing.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

enum AppButtonVariant {
  /// The one main action of a screen or sheet (Save).
  primary,

  /// A second, quieter action.
  secondary,

  /// Inline action without a frame.
  text,

  /// Deleting or other high-impact actions.
  destructive,
}

/// The app's button. States: default, pressed (overlay), focused (ring),
/// disabled ([onPressed] null), loading (spinner, not tappable).
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expand = true,
    super.key,
  });

  const AppButton.secondary({
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = true,
    super.key,
  }) : variant = AppButtonVariant.secondary;

  const AppButton.text({
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = false,
    super.key,
  }) : variant = AppButtonVariant.text;

  const AppButton.destructive({
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = true,
    super.key,
  }) : variant = AppButtonVariant.destructive;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool loading;

  /// Fill the available width (sheet and dialog actions).
  final bool expand;

  bool get _enabled => onPressed != null && !loading;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final style = _ButtonColors.of(variant, c, enabled: _enabled || loading);
    final height = variant == AppButtonVariant.text
        ? AppSizes.minTouch
        : AppSizes.control;
    final text = Text(
      label,
      textAlign: TextAlign.center,
      style: context.type.headline.copyWith(color: style.foreground),
    );
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: AppSizes.iconSmall, color: style.foreground),
          const SizedBox(width: AppSpacing.s8),
        ],
        Flexible(child: text),
      ],
    );
    return Semantics(
      button: true,
      enabled: _enabled,
      label: loading ? AppLocalizations.of(context).loadingLabel : null,
      child: Material(
        color: style.background,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.controlBorder,
          side: style.border == null
              ? BorderSide.none
              : BorderSide(color: style.border!),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _enabled ? onPressed : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s16,
                vertical: AppSpacing.s12,
              ),
              child: loading
                  ? Stack(
                      alignment: Alignment.center,
                      children: [
                        Opacity(opacity: 0, child: content),
                        SizedBox.square(
                          dimension: AppSizes.spinner,
                          child: CircularProgressIndicator(
                            strokeWidth: AppSizes.spinnerStroke,
                            color: style.foreground,
                          ),
                        ),
                      ],
                    )
                  : content,
            ),
          ),
        ),
      ),
    );
  }
}

class _ButtonColors {
  const _ButtonColors(this.background, this.foreground, this.border);

  factory _ButtonColors.of(
    AppButtonVariant variant,
    AppColors c, {
    required bool enabled,
  }) {
    if (!enabled) {
      return switch (variant) {
        AppButtonVariant.primary || AppButtonVariant.destructive =>
          _ButtonColors(c.sunken, c.textTertiary, null),
        AppButtonVariant.secondary => _ButtonColors(
          Colors.transparent,
          c.textTertiary,
          c.border,
        ),
        AppButtonVariant.text => _ButtonColors(
          Colors.transparent,
          c.textTertiary,
          null,
        ),
      };
    }
    return switch (variant) {
      AppButtonVariant.primary => _ButtonColors(c.accent, c.onAccent, null),
      AppButtonVariant.secondary => _ButtonColors(
        c.surface,
        c.textPrimary,
        c.borderStrong,
      ),
      AppButtonVariant.text => _ButtonColors(
        Colors.transparent,
        c.accent,
        null,
      ),
      AppButtonVariant.destructive => _ButtonColors(
        c.negativeSoft,
        c.negative,
        null,
      ),
    };
  }

  final Color background;
  final Color foreground;
  final Color? border;
}

/// A sheet footer with a quieter [secondary] action next to the [primary]
/// one (primary on the trailing side, taking the larger share). Stacks them
/// — primary on top — when the screen is too narrow for both labels at the
/// current text size.
class AppButtonBar extends StatelessWidget {
  const AppButtonBar({
    required this.primary,
    required this.secondary,
    super.key,
  });

  final AppButton primary;
  final AppButton secondary;

  /// Width needed for both buttons side by side at text scale 1.
  static const double sideBySideWidth = 340;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final needed = MediaQuery.textScalerOf(context).scale(sideBySideWidth);
      final row = constraints.maxWidth - AppSpacing.s12;
      if (constraints.maxWidth >= needed &&
          _naturalWidth(context, secondary) <= row * 2 / 5 &&
          _naturalWidth(context, primary) <= row * 3 / 5) {
        return Row(
          children: [
            Expanded(flex: 2, child: secondary),
            const SizedBox(width: AppSpacing.s12),
            Expanded(flex: 3, child: primary),
          ],
        );
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          primary,
          const SizedBox(height: AppSpacing.s8),
          secondary,
        ],
      );
    },
  );

  /// The width [button] takes with its label on one line.
  static double _naturalWidth(BuildContext context, AppButton button) {
    final painter = TextPainter(
      text: TextSpan(text: button.label, style: context.type.headline),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    final icon = button.icon == null ? 0.0 : AppSizes.iconSmall + AppSpacing.s8;
    return width + icon + 2 * AppSpacing.s16 + 2;
  }
}
