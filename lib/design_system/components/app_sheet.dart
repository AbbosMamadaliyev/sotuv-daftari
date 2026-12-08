import 'package:flutter/material.dart';
import 'package:sotuv_daftari/design_system/theme/theme_context.dart';
import 'package:sotuv_daftari/design_system/tokens/shape.dart';
import 'package:sotuv_daftari/design_system/tokens/spacing.dart';

/// Opens [builder] as a modal bottom sheet over the current screen (no
/// navigation away), above the bottom bar. Height follows the content up to
/// the safe area. A sheet that is not [dismissible] closes only through its
/// own buttons (no swipe down, no tap outside). A screen reader calls the
/// dimmed area above the sheet "Close" (Flutter's own name for it is
/// "Kanop" / "Маска" in Uzbek / Russian).
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool dismissible = true,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  useRootNavigator: true,
  isDismissible: dismissible,
  enableDrag: dismissible,
  barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
  builder: builder,
);

/// Layout of every entry sheet: drag handle, optional [header], scrolling
/// [body], and a [footer] (the Save button) that stays visible directly above
/// the keyboard (spec §6.2).
class AppSheet extends StatelessWidget {
  const AppSheet({required this.body, this.header, this.footer, super.key});

  final Widget? header;
  final Widget body;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    final footerBottom = keyboard > 0
        ? AppSpacing.s8
        : (safeBottom > AppSpacing.s12 ? safeBottom : AppSpacing.s12);
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.s8,
              bottom: AppSpacing.s12,
            ),
            child: Center(
              child: Container(
                width: AppSizes.grabberWidth,
                height: AppSizes.grabberHeight,
                decoration: BoxDecoration(
                  color: c.border,
                  borderRadius: AppRadii.pillBorder,
                ),
              ),
            ),
          ),
          if (header != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                0,
                AppSpacing.gutter,
                AppSpacing.s16,
              ),
              child: header,
            ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutter,
              ),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
              child: body,
            ),
          ),
          if (footer != null)
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.s8,
                AppSpacing.gutter,
                footerBottom,
              ),
              child: footer,
            ),
        ],
      ),
    );
  }
}
