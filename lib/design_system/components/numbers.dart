import 'package:flutter/material.dart';
import 'package:sotuv_daftari/design_system/components/rows.dart';
import 'package:sotuv_daftari/design_system/icons/app_icons.dart';
import 'package:sotuv_daftari/design_system/theme/theme_context.dart';
import 'package:sotuv_daftari/design_system/tokens/motion.dart';
import 'package:sotuv_daftari/design_system/tokens/shape.dart';
import 'package:sotuv_daftari/design_system/tokens/spacing.dart';
import 'package:sotuv_daftari/design_system/tokens/typography.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// The big number of a screen (Profit). Positive gets "+" and an up icon,
/// negative "−" (from the formatter) and a down icon — never colour alone.
class HeroNumber extends StatelessWidget {
  const HeroNumber({
    required this.label,
    required this.value,
    required this.tone,
    this.unit,
    this.caption,
    super.key,
  });

  final String label;

  /// Formatted number; negatives already start with "−".
  final String value;
  final AmountTone tone;

  /// Currency symbol shown smaller after the number.
  final String? unit;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final type = context.type;
    final color = tone.color(context);
    final shown = tone == AmountTone.positive && !value.startsWith('+')
        ? '+$value'
        : value;
    final icon = switch (tone) {
      AmountTone.positive => AppIcons.trendUp,
      AmountTone.negative => AppIcons.trendDown,
      _ => null,
    };
    final l10n = AppLocalizations.of(context);
    final spoken = [
      if (tone == AmountTone.negative) l10n.statLoss else label,
      shown,
      ?unit,
    ].join(' ');
    return Semantics(
      label: spoken,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: type.callout.copyWith(color: c.textSecondary)),
          const SizedBox(height: AppSpacing.s4),
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: AppSizes.iconLarge, color: color),
                const SizedBox(width: AppSpacing.s8),
              ],
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: shown,
                          style: type.hero.copyWith(color: color),
                        ),
                        if (unit != null)
                          TextSpan(
                            text: ' $unit',
                            style: type.title2.copyWith(
                              color: c.textSecondary,
                              fontWeight: AppFont.medium,
                            ),
                          ),
                      ],
                    ),
                    maxLines: 1,
                  ),
                ),
              ),
            ],
          ),
          if (caption != null) ...[
            const SizedBox(height: AppSpacing.s4),
            Text(
              caption!,
              style: type.callout.tabular.copyWith(color: c.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

/// One figure of a [StatPanel]: label, value (tabular, scales down instead of
/// wrapping), optional detail line ("214 pcs"). Tappable tiles show a chevron.
class StatTile extends StatelessWidget {
  const StatTile({
    required this.label,
    required this.value,
    this.detail,
    this.tone = AmountTone.neutral,
    this.onTap,
    super.key,
  });

  final String label;
  final String value;
  final String? detail;
  final AmountTone tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final type = context.type;
    final body = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s12,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: type.callout.copyWith(color: c.textSecondary),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: type.amount.copyWith(color: tone.color(context)),
                  ),
                ),
                if (detail != null)
                  Text(
                    detail!,
                    style: type.callout.tabular.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          if (onTap != null)
            Icon(
              AppIcons.forward,
              size: AppSizes.iconSmall,
              color: c.textSecondary,
            ),
        ],
      ),
    );
    if (onTap == null) {
      return MergeSemantics(child: body);
    }
    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(onTap: onTap, child: body),
      ),
    );
  }
}

/// A ledger-like panel of [StatTile]s: rows of one or two tiles separated by
/// hairlines, on a surface with a hairline frame (no shadow).
class StatPanel extends StatelessWidget {
  const StatPanel({required this.rows, super.key});

  /// Each row holds one or two tiles.
  final List<List<StatTile>> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadii.controlBorder,
        border: Border.all(color: c.border),
      ),
      child: ClipRRect(
        borderRadius: AppRadii.controlBorder,
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const Divider(),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var j = 0; j < rows[i].length; j++) ...[
                      if (j > 0)
                        VerticalDivider(
                          width: AppSizes.hairline,
                          thickness: AppSizes.hairline,
                          color: c.border,
                        ),
                      Expanded(child: rows[i][j]),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// ‹ December 2026 › with a "Month closed" state. [onNext] null disables the
/// forward arrow (no future months).
class MonthSwitcher extends StatelessWidget {
  const MonthSwitcher({
    required this.title,
    required this.onPrevious,
    required this.onNext,
    this.closed = false,
    super.key,
  });

  final String title;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final bool closed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    Widget arrow(IconData icon, String tooltip, VoidCallback? onTap) =>
        IconButton(
          tooltip: tooltip,
          onPressed: onTap,
          constraints: const BoxConstraints(
            minWidth: AppSizes.minTouch,
            minHeight: AppSizes.minTouch,
          ),
          icon: Icon(
            icon,
            size: AppSizes.icon,
            color: onTap == null ? c.border : c.textPrimary,
          ),
        );
    return Row(
      children: [
        arrow(AppIcons.back, l10n.monthPrevious, onPrevious),
        Expanded(
          child: AnimatedSwitcher(
            duration: AppMotion.of(context, AppMotion.base),
            child: Column(
              key: ValueKey('$title$closed'),
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: context.type.title2,
                  ),
                ),
                if (closed)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        AppIcons.locked,
                        size: AppSizes.iconSmall,
                        color: c.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.s4),
                      Flexible(
                        child: Text(
                          l10n.monthClosed,
                          style: context.type.calloutStrong.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        arrow(AppIcons.forward, l10n.monthNext, onNext),
      ],
    );
  }
}
