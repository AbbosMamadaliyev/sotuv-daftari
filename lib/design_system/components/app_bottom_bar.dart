import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sotuv_daftari/design_system/icons/app_icons.dart';
import 'package:sotuv_daftari/design_system/theme/theme_context.dart';
import 'package:sotuv_daftari/design_system/tokens/shape.dart';
import 'package:sotuv_daftari/design_system/tokens/spacing.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Main tabs, in bar order (the centre "+" sits between products and archive).
enum AppTab { home, products, archive, more }

/// Bottom bar: Home · Products · (+) · Archive · More (spec §5). The centre
/// "+" opens quick add from any tab in one tap.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({
    required this.current,
    required this.onSelect,
    required this.onAdd,
    super.key,
  });

  final AppTab current;
  final ValueChanged<AppTab> onSelect;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    Widget tab(
      AppTab tab,
      IconData icon,
      IconData selectedIcon,
      String label,
    ) => Expanded(
      child: _TabItem(
        icon: current == tab ? selectedIcon : icon,
        label: label,
        selected: current == tab,
        onTap: () => onSelect(tab),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: SafeArea(
        top: false,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.bottomBar),
            child: Row(
              children: [
                tab(
                  AppTab.home,
                  AppIcons.home,
                  AppIcons.homeSelected,
                  l10n.tabHome,
                ),
                tab(
                  AppTab.products,
                  AppIcons.products,
                  AppIcons.productsSelected,
                  l10n.tabProducts,
                ),
                Expanded(child: _AddButton(onTap: onAdd)),
                tab(
                  AppTab.archive,
                  AppIcons.archive,
                  AppIcons.archiveSelected,
                  l10n.tabArchive,
                ),
                tab(
                  AppTab.more,
                  AppIcons.more,
                  AppIcons.moreSelected,
                  l10n.tabMore,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = selected ? c.accent : c.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      child: InkResponse(
        onTap: onTap,
        containedInkWell: true,
        highlightShape: BoxShape.rectangle,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: AppSizes.icon, color: color),
              const SizedBox(height: AppSpacing.s2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: context.type.tabLabel.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    void press() {
      HapticFeedback.selectionClick();
      onTap();
    }

    // heightFactor 1: inside a Scaffold the bar gets the full screen height
    // as its limit; a plain Center would grow the bar to fill it.
    return Center(
      heightFactor: 1,
      child: Semantics(
        button: true,
        label: AppLocalizations.of(context).actionAddRecord,
        // excludeSemantics drops the InkWell's tap, so it is given here:
        // VoiceOver / TalkBack activate the button through it.
        onTap: press,
        excludeSemantics: true,
        child: Material(
          color: c.accent,
          borderRadius: AppRadii.controlBorder,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: press,
            child: SizedBox(
              width: AppSizes.addButtonWidth,
              height: AppSizes.minTouch,
              child: Icon(
                AppIcons.add,
                size: AppSizes.iconLarge,
                color: c.onAccent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
