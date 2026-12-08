import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sotuv_daftari/design_system/components/app_button.dart';
import 'package:sotuv_daftari/design_system/icons/app_icons.dart';
import 'package:sotuv_daftari/design_system/theme/theme_context.dart';
import 'package:sotuv_daftari/design_system/tokens/motion.dart';
import 'package:sotuv_daftari/design_system/tokens/shape.dart';
import 'package:sotuv_daftari/design_system/tokens/spacing.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

enum BannerTone { info, warning, negative }

/// An inline notice ("2 sales need checking", "Month open — Close"). Tappable
/// banners show a chevron or an [actionLabel].
class AppBanner extends StatelessWidget {
  const AppBanner({
    required this.message,
    this.tone = BannerTone.info,
    this.icon,
    this.onTap,
    this.actionLabel,
    super.key,
  });

  final String message;
  final BannerTone tone;
  final IconData? icon;
  final VoidCallback? onTap;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (background, foreground, iconColor, defaultIcon) = switch (tone) {
      BannerTone.info => (c.sunken, c.textPrimary, c.accent, AppIcons.info),
      BannerTone.warning => (
        c.warningSoft,
        c.warning,
        c.warning,
        AppIcons.warning,
      ),
      BannerTone.negative => (
        c.negativeSoft,
        c.negative,
        c.negative,
        AppIcons.error,
      ),
    };
    final content = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s12,
      ),
      child: Row(
        children: [
          Icon(icon ?? defaultIcon, size: AppSizes.iconSmall, color: iconColor),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: context.type.calloutStrong.copyWith(color: foreground),
                ),
                // The action goes under the message so long words never get
                // squeezed (uz/ru at large text sizes).
                if (onTap != null && actionLabel != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s4),
                    child: Text(
                      actionLabel!,
                      style: context.type.calloutStrong.copyWith(
                        color: c.accent,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (onTap != null && actionLabel == null) ...[
            const SizedBox(width: AppSpacing.s8),
            Icon(AppIcons.forward, size: AppSizes.iconSmall, color: foreground),
          ],
        ],
      ),
    );
    return Semantics(
      button: onTap != null,
      child: Material(
        color: background,
        borderRadius: AppRadii.controlBorder,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
            child: content,
          ),
        ),
      ),
    );
  }
}

/// Friendly empty state with one clear action ("Add your first product").
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.title,
    this.icon = AppIcons.empty,
    this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s32,
        vertical: AppSpacing.s48,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: AppSizes.controlLarge,
            height: AppSizes.controlLarge,
            decoration: BoxDecoration(color: c.sunken, shape: BoxShape.circle),
            child: Icon(icon, size: AppSizes.iconLarge, color: c.textSecondary),
          ),
          const SizedBox(height: AppSpacing.s16),
          Text(title, textAlign: TextAlign.center, style: context.type.title2),
          if (message != null) ...[
            const SizedBox(height: AppSpacing.s8),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: context.type.callout.copyWith(color: c.textSecondary),
            ),
          ],
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.s24),
            AppButton(
              label: actionLabel!,
              onPressed: onAction,
              icon: AppIcons.add,
              expand: false,
            ),
          ],
        ],
      ),
    );
  }
}

/// Light haptic tick for saves and undos (spec PLAN §4.4).
abstract final class AppHaptics {
  static Future<void> success() => HapticFeedback.lightImpact();
}

/// Snackbar with Undo after a save or delete. Replaces any visible snackbar,
/// hides itself after a few seconds (spec §4.5: Undo over "Are you sure?").
void showUndoSnackBar(
  BuildContext context, {
  required String message,
  required VoidCallback onUndo,
}) => showUndoSnackBarOn(
  ScaffoldMessenger.of(context),
  message: message,
  undoLabel: AppLocalizations.of(context).actionUndo,
  onUndo: onUndo,
);

/// [showUndoSnackBar] for callers whose screen may be gone by now (a sheet
/// that closed, a list row that was deleted): pass the messenger captured
/// while it was still there.
void showUndoSnackBarOn(
  ScaffoldMessengerState messenger, {
  required String message,
  required String undoLabel,
  required VoidCallback onUndo,
}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        persist: false,
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: undoLabel,
          onPressed: () {
            AppHaptics.success();
            onUndo();
          },
        ),
      ),
    );
}

/// A plain message snackbar (a refused action, a closed month), with an
/// optional action ("Open month").
void showMessageSnackBarOn(
  ScaffoldMessengerState messenger,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        persist: false,
        action: actionLabel == null || onAction == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction),
      ),
    );
}

/// Platform confirmation dialog (Cupertino alert on iOS, Material on
/// Android). Only for irreversible or high-impact actions (spec §4.5).
/// Returns true when confirmed.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showAdaptiveDialog<bool>(
    context: context,
    builder: (context) {
      final c = context.colors;
      final isCupertino = switch (Theme.of(context).platform) {
        TargetPlatform.iOS || TargetPlatform.macOS => true,
        _ => false,
      };
      Widget action(String label, bool value, {bool primary = false}) {
        if (isCupertino) {
          return CupertinoDialogAction(
            isDefaultAction: primary && !destructive,
            isDestructiveAction: primary && destructive,
            onPressed: () => Navigator.of(context).pop(value),
            child: Text(label),
          );
        }
        return TextButton(
          onPressed: () => Navigator.of(context).pop(value),
          style: TextButton.styleFrom(
            foregroundColor: primary && destructive ? c.negative : c.accent,
            minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
            textStyle: context.type.headline,
          ),
          child: Text(label),
        );
      }

      return AlertDialog.adaptive(
        title: Text(title),
        content: Text(message),
        actions: [
          action(l10n.actionCancel, false),
          action(confirmLabel, true, primary: true),
        ],
      );
    },
  );
  return confirmed ?? false;
}

/// A screen whose data is still being read (the book on a slow phone):
/// blank for [AppMotion.loadingDelay], so a quick read shows nothing, then a
/// small spinner in the accent colour that screen readers announce.
class AppLoading extends StatefulWidget {
  const AppLoading({super.key});

  @override
  State<AppLoading> createState() => _AppLoadingState();
}

class _AppLoadingState extends State<AppLoading> {
  late final Timer _timer;
  var _visible = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(AppMotion.loadingDelay, () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.expand();
    return Center(
      child: Semantics(
        label: AppLocalizations.of(context).loadingLabel,
        liveRegion: true,
        child: SizedBox.square(
          dimension: AppSizes.iconLarge,
          child: CircularProgressIndicator(
            strokeWidth: AppSizes.spinnerStroke,
            color: context.colors.accent,
          ),
        ),
      ),
    );
  }
}
