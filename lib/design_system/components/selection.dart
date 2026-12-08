import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sotuv_daftari/design_system/icons/app_icons.dart';
import 'package:sotuv_daftari/design_system/theme/theme_context.dart';
import 'package:sotuv_daftari/design_system/tokens/motion.dart';
import 'package:sotuv_daftari/design_system/tokens/shape.dart';
import 'package:sotuv_daftari/design_system/tokens/spacing.dart';
import 'package:sotuv_daftari/design_system/tokens/typography.dart';

/// A pill used for recent products, suggestions and filters. The visual is
/// [AppSizes.chip] high; the touch target is ≥ 48.
class AppChip extends StatelessWidget {
  const AppChip({
    required this.label,
    required this.onTap,
    this.selected = false,
    this.icon,
    super.key,
  });

  final String label;
  final VoidCallback? onTap;
  final bool selected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final foreground = onTap == null
        ? c.textTertiary
        : selected
        ? c.accent
        : c.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
        child: Center(
          widthFactor: 1,
          child: Material(
            color: selected ? c.accentSoft : c.surface,
            shape: StadiumBorder(
              side: BorderSide(color: selected ? c.accentSoft : c.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSizes.chip),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s12,
                    vertical: AppSpacing.s4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, size: AppSizes.iconSmall, color: foreground),
                        const SizedBox(width: AppSpacing.s4),
                      ],
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.type.callout.copyWith(
                            color: foreground,
                            fontWeight: selected
                                ? AppFont.semiBold
                                : AppFont.medium,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One option of an [AppSegmentedControl].
class AppSegment<T> {
  const AppSegment({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// Two or three mutually exclusive options (Sold | Bought). The selected one
/// is accent-tinted and also announced as selected.
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    required this.segments,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<AppSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final duration = AppMotion.of(context, AppMotion.fast);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: c.sunken,
        borderRadius: AppRadii.controlBorder,
      ),
      child: Row(
        children: [
          for (final segment in segments)
            Expanded(
              child: Semantics(
                button: true,
                selected: segment.value == selected,
                inMutuallyExclusiveGroup: true,
                child: _Segment(
                  segment: segment,
                  selected: segment.value == selected,
                  duration: duration,
                  onTap: () {
                    if (segment.value == selected) return;
                    HapticFeedback.selectionClick();
                    onChanged(segment.value);
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Segment<T> extends StatelessWidget {
  const _Segment({
    required this.segment,
    required this.selected,
    required this.duration,
    required this.onTap,
  });

  final AppSegment<T> segment;
  final bool selected;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final foreground = selected ? c.accent : c.textSecondary;
    return AnimatedContainer(
      duration: duration,
      curve: AppMotion.enter,
      decoration: BoxDecoration(
        color: selected ? c.accentSoft : c.sunken,
        borderRadius: const BorderRadius.all(
          Radius.circular(AppRadii.control - AppSpacing.s4),
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: const BorderRadius.all(
            Radius.circular(AppRadii.control - AppSpacing.s4),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s8,
                vertical: AppSpacing.s8,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (segment.icon != null) ...[
                    Icon(
                      segment.icon,
                      size: AppSizes.iconSmall,
                      color: foreground,
                    ),
                    const SizedBox(width: AppSpacing.s8),
                  ],
                  Flexible(
                    child: Text(
                      segment.label,
                      textAlign: TextAlign.center,
                      style: context.type.headline.copyWith(color: foreground),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One option of a choice list (a filter, the language, the currency); the
/// selected one carries a check mark and is announced as selected. An
/// optional [value] ("soʻm") sits before the check, aligned on every row.
class AppChoiceRow extends StatelessWidget {
  const AppChoiceRow({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.value,
    super.key,
  });

  final String label;
  final IconData? icon;
  final String? value;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.control),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
              child: Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: AppSizes.icon, color: c.textSecondary),
                    const SizedBox(width: AppSpacing.s12),
                  ],
                  Expanded(
                    child: Text(
                      label,
                      style: selected
                          ? context.type.bodyMedium.copyWith(color: c.accent)
                          : context.type.body,
                    ),
                  ),
                  if (value != null) ...[
                    const SizedBox(width: AppSpacing.s12),
                    Text(
                      value!,
                      style: context.type.callout.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s12),
                  ],
                  if (selected)
                    Icon(AppIcons.check, size: AppSizes.icon, color: c.accent)
                  else if (value != null)
                    const SizedBox(width: AppSizes.icon),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
