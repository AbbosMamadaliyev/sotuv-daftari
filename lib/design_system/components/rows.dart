import 'package:flutter/material.dart';
import 'package:sotuv_daftari/design_system/icons/app_icons.dart';
import 'package:sotuv_daftari/design_system/theme/theme_context.dart';
import 'package:sotuv_daftari/design_system/tokens/shape.dart';
import 'package:sotuv_daftari/design_system/tokens/spacing.dart';
import 'package:sotuv_daftari/design_system/tokens/typography.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Colour meaning of an amount. Colour is never the only signal: positive and
/// negative amounts also carry a sign or an icon.
enum AmountTone { neutral, positive, negative, warning }

extension AmountToneColor on AmountTone {
  Color color(BuildContext context) {
    final c = context.colors;
    return switch (this) {
      AmountTone.neutral => c.textPrimary,
      AmountTone.positive => c.positive,
      AmountTone.negative => c.negative,
      AmountTone.warning => c.warning,
    };
  }
}

/// Section title above a list ("Today").
class ListHeader extends StatelessWidget {
  const ListHeader(this.title, {this.trailing, super.key});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.gutter,
      AppSpacing.s24,
      AppSpacing.gutter,
      AppSpacing.s4,
    ),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: context.type.calloutStrong.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// One record in a list (sale, purchase, expense…): type icon, title,
/// detail line, amount on the right; tap to edit. [needsReview] adds a
/// warning mark with words, not colour only; [warning] adds one with other
/// words ("Overdue since 5 December").
class RecordRow extends StatelessWidget {
  const RecordRow({
    required this.icon,
    required this.title,
    required this.amount,
    this.subtitle,
    this.amountDetail,
    this.amountTone = AmountTone.neutral,
    this.needsReview = false,
    this.warning,
    this.onTap,
    this.divider = true,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String amount;
  final String? amountDetail;
  final AmountTone amountTone;
  final bool needsReview;
  final String? warning;
  final VoidCallback? onTap;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final type = context.type;
    return _RowFrame(
      onTap: onTap,
      divider: divider,
      child: Row(
        children: [
          Container(
            width: AppSizes.rowLeading,
            height: AppSizes.rowLeading,
            decoration: BoxDecoration(color: c.sunken, shape: BoxShape.circle),
            child: Icon(icon, size: AppSizes.iconSmall, color: c.textSecondary),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title and amount share the first line, the detail line and
                // its amount the next one; an amount too wide to leave the
                // text a fair share (long sums, large text sizes) moves
                // under it instead, so nothing is squeezed or cut.
                _SharedLine(
                  text: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.bodyMedium,
                  ),
                  trailing: amount,
                  trailingStyle: type.headline.tabular.copyWith(
                    color: amountTone.color(context),
                  ),
                  alignment: CrossAxisAlignment.baseline,
                ),
                if (subtitle != null || amountDetail != null)
                  _SharedLine(
                    text: Text(
                      subtitle ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: type.callout.tabular.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                    trailing: amountDetail,
                    trailingStyle: type.callout.tabular.copyWith(
                      color: c.textSecondary,
                    ),
                    alignment: CrossAxisAlignment.start,
                  ),
                if (needsReview) const NeedsReviewMark(),
                if (warning != null) WarningMark(warning!),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// [text] with a [trailing] value on the right of the same line while the
/// value leaves the text at least two fifths of the width; otherwise the
/// value goes on its own line under the text, aligned to the end.
class _SharedLine extends StatelessWidget {
  const _SharedLine({
    required this.text,
    required this.trailing,
    required this.trailingStyle,
    required this.alignment,
  });

  final Text text;
  final String? trailing;
  final TextStyle trailingStyle;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final value = trailing;
    if (value == null) return text;
    final valueText = Text(value, style: trailingStyle);
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: value, style: trailingStyle),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout();
        final width = painter.width;
        painter.dispose();
        if (width + AppSpacing.s12 <= constraints.maxWidth * 3 / 5) {
          return Row(
            crossAxisAlignment: alignment,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(child: text),
              const SizedBox(width: AppSpacing.s12),
              valueText,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (text.data!.isNotEmpty) text,
            Align(alignment: AlignmentDirectional.centerEnd, child: valueText),
          ],
        );
      },
    );
  }
}

/// "Check this" mark: warning icon + words.
class NeedsReviewMark extends StatelessWidget {
  const NeedsReviewMark({super.key});

  @override
  Widget build(BuildContext context) =>
      WarningMark(AppLocalizations.of(context).needsReviewMark);
}

/// A warning icon with words under a row's details ("Check this",
/// "Overdue since 5 December") — never colour only.
class WarningMark extends StatelessWidget {
  const WarningMark(this.label, {this.icon = AppIcons.warning, super.key});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSizes.iconSmall, color: c.warning),
          const SizedBox(width: AppSpacing.s4),
          Flexible(
            child: Text(
              label,
              style: context.type.calloutStrong.copyWith(color: c.warning),
            ),
          ),
        ],
      ),
    );
  }
}

/// A settings-style line: icon, label, value, chevron ("Date — Today ›").
class AppListRow extends StatelessWidget {
  const AppListRow({
    required this.label,
    this.icon,
    this.value,
    this.onTap,
    this.trailingIcon = AppIcons.forward,
    this.divider = true,
    this.padded = true,
    super.key,
  });

  final String label;
  final IconData? icon;
  final String? value;
  final VoidCallback? onTap;

  /// Shown when [onTap] is set (chevron, or expand/collapse).
  final IconData trailingIcon;
  final bool divider;

  /// Screen-wide rows add the gutter; rows inside a padded sheet don't.
  final bool padded;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return _RowFrame(
      onTap: onTap,
      divider: divider,
      padded: padded,
      minHeight: AppSizes.control,
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: AppSizes.icon, color: c.textSecondary),
            const SizedBox(width: AppSpacing.s12),
          ],
          Expanded(child: Text(label, style: context.type.body)),
          if (value != null) ...[
            const SizedBox(width: AppSpacing.s12),
            // The value hugs the right edge and never takes more than half.
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width / 2,
              ),
              child: Text(
                value!,
                textAlign: TextAlign.end,
                style: context.type.callout.copyWith(color: c.textSecondary),
              ),
            ),
          ],
          if (onTap != null) ...[
            const SizedBox(width: AppSpacing.s8),
            Icon(
              trailingIcon,
              size: AppSizes.iconSmall,
              color: c.textSecondary,
            ),
          ],
        ],
      ),
    );
  }
}

class _RowFrame extends StatelessWidget {
  const _RowFrame({
    required this.child,
    required this.onTap,
    required this.divider,
    this.padded = true,
    this.minHeight = AppSizes.row,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool divider;
  final bool padded;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final gutter = padded ? AppSpacing.gutter : 0.0;
    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: Padding(
        padding: EdgeInsets.fromLTRB(gutter, AppSpacing.s8, gutter, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    minHeight -
                    AppSpacing.s8 * 2 -
                    (divider ? AppSizes.hairline : 0),
              ),
              child: Align(alignment: Alignment.centerLeft, child: child),
            ),
            const SizedBox(height: AppSpacing.s8),
            if (divider) const Divider(),
          ],
        ),
      ),
    );
    if (onTap == null) return content;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(onTap: onTap, child: content),
    );
  }
}

/// "Running low" mark: warning icon + words.
class LowStockMark extends StatelessWidget {
  const LowStockMark({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(AppIcons.warning, size: AppSizes.iconSmall, color: c.warning),
        const SizedBox(width: AppSpacing.s4),
        Flexible(
          child: Text(
            AppLocalizations.of(context).lowStockMark,
            style: context.type.calloutStrong.copyWith(color: c.warning),
          ),
        ),
      ],
    );
  }
}

/// A product in the products list: name with the stock on the right, a
/// detail line (cost, price, margin) and a "Running low" mark.
class ProductRow extends StatelessWidget {
  const ProductRow({
    required this.name,
    required this.stock,
    this.detail,
    this.low = false,
    this.negativeStock = false,
    this.onTap,
    this.divider = true,
    super.key,
  });

  final String name;

  /// Formatted stock ("12 dona").
  final String stock;
  final String? detail;
  final bool low;

  /// Oversold: stock below zero is shown in the warning colour.
  final bool negativeStock;
  final VoidCallback? onTap;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final type = context.type;
    return _RowFrame(
      onTap: onTap,
      divider: divider,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: type.bodyMedium,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Text(
                stock,
                style: type.headline.tabular.copyWith(
                  color: low || negativeStock ? c.warning : c.textPrimary,
                ),
              ),
            ],
          ),
          if (detail != null)
            Text(
              detail!,
              style: type.callout.tabular.copyWith(color: c.textSecondary),
            ),
          if (low)
            const Padding(
              padding: EdgeInsets.only(top: AppSpacing.s2),
              child: LowStockMark(),
            ),
        ],
      ),
    );
  }
}

/// A labelled on/off line with the platform switch ("Owed", "Opening
/// stock"). The whole row toggles; [caption] explains in plain words.
class AppSwitchRow extends StatelessWidget {
  const AppSwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.caption,
    this.icon,
    this.divider = true,
    this.padded = false,
    super.key,
  });

  final String label;
  final String? caption;
  final IconData? icon;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool divider;

  /// Screen-wide rows add the gutter; rows inside a padded sheet don't.
  final bool padded;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MergeSemantics(
      child: _RowFrame(
        onTap: () => onChanged(!value),
        divider: divider,
        padded: padded,
        minHeight: AppSizes.control,
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: AppSizes.icon, color: c.textSecondary),
              const SizedBox(width: AppSpacing.s12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: context.type.body),
                  if (caption != null)
                    Text(
                      caption!,
                      style: context.type.callout.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s12),
            Switch.adaptive(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

/// Large title at the top of a tab screen, with optional actions on the
/// right ("Products  [+]").
class ScreenHeader extends StatelessWidget {
  const ScreenHeader(this.title, {this.actions = const [], super.key});

  final String title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.gutter,
      AppSpacing.s8,
      AppSpacing.s8,
      AppSpacing.s8,
    ),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: context.type.title1),
            ),
          ),
          ...actions,
        ],
      ),
    ),
  );
}
