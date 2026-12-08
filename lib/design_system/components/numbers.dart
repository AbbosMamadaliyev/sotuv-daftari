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
      // The caption says what the number counts: read it after a pause.
      label: caption == null ? spoken : '$spoken\n${caption!}',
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
        child: _TileGrid(rows: rows),
      ),
    );
  }
}

/// Rows of one or two [StatTile]s with hairlines between them.
class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.rows});

  final List<List<StatTile>> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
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
    );
  }
}

/// A past month in the Archive: its title and lock status, then its figures
/// as in a [StatPanel]. The whole card is one button that opens the month.
class MonthCard extends StatelessWidget {
  const MonthCard({
    required this.title,
    required this.rows,
    required this.onTap,
    this.status,
    this.statusIcon,
    super.key,
  });

  final String title;

  /// "Month closed", "Open until 5 December", …
  final String? status;
  final IconData? statusIcon;

  /// Rows of one or two tiles (not tappable themselves).
  final List<List<StatTile>> rows;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // One node for screen readers: "Noyabr 2026, Month closed, Profit …",
    // a button with the tap action.
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          color: c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadii.controlBorder,
            side: BorderSide(color: c.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s16,
                    AppSpacing.s12,
                    AppSpacing.s12,
                    AppSpacing.s12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: context.type.headline),
                            if (status != null)
                              MonthStatusLine(label: status!, icon: statusIcon),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      Icon(
                        AppIcons.forward,
                        size: AppSizes.iconSmall,
                        color: c.textSecondary,
                      ),
                    ],
                  ),
                ),
                const Divider(),
                _TileGrid(rows: rows),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A month's lock status: a small icon and a short label ("Month closed").
class MonthStatusLine extends StatelessWidget {
  const MonthStatusLine({
    required this.label,
    this.icon,
    this.center = false,
    super.key,
  });

  final String label;
  final IconData? icon;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisSize: center ? MainAxisSize.min : MainAxisSize.max,
      children: [
        if (icon != null) ...[
          Icon(icon, size: AppSizes.iconSmall, color: c.textSecondary),
          const SizedBox(width: AppSpacing.s4),
        ],
        Flexible(
          child: Text(
            label,
            textAlign: center ? TextAlign.center : TextAlign.start,
            style: context.type.calloutStrong.copyWith(color: c.textSecondary),
          ),
        ),
      ],
    );
  }
}

/// ‹ December 2026 › with the month's status under the title: "Month
/// closed" when [closed], else an optional [status] ("Open until 5
/// December"). [onNext] null disables the forward arrow (no future months).
class MonthSwitcher extends StatelessWidget {
  const MonthSwitcher({
    required this.title,
    required this.onPrevious,
    required this.onNext,
    this.closed = false,
    this.status,
    this.statusIcon,
    super.key,
  });

  final String title;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final bool closed;

  /// Shown when the month isn't [closed].
  final String? status;
  final IconData? statusIcon;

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
          child: MonthTitle(
            title: title,
            status: closed ? l10n.monthClosed : status,
            statusIcon: closed ? AppIcons.locked : statusIcon,
          ),
        ),
        arrow(AppIcons.forward, l10n.monthNext, onNext),
      ],
    );
  }
}

/// A month's title with its status line under it, centred; the change of
/// month or status cross-fades.
class MonthTitle extends StatelessWidget {
  const MonthTitle({
    required this.title,
    this.status,
    this.statusIcon,
    super.key,
  });

  final String title;
  final String? status;
  final IconData? statusIcon;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: AppMotion.of(context, AppMotion.base),
    child: Column(
      key: ValueKey('$title|$status'),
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
        if (status != null)
          MonthStatusLine(label: status!, icon: statusIcon, center: true),
      ],
    ),
  );
}
