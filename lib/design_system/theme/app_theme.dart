import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sotuv_daftari/design_system/tokens/colors.dart';
import 'package:sotuv_daftari/design_system/tokens/shape.dart';
import 'package:sotuv_daftari/design_system/tokens/spacing.dart';
import 'package:sotuv_daftari/design_system/tokens/typography.dart';

/// Light and dark `ThemeData`, built only from tokens. The look is our own
/// (no default Material 3 colours or shapes); platform behaviour stays native:
/// iOS page transitions with edge-swipe back, bouncing scroll and no ink
/// splash; Android predictive back and ripples.
abstract final class AppTheme {
  static ThemeData light({TargetPlatform? platform}) =>
      build(AppColors.light, Brightness.light, platform: platform);

  static ThemeData dark({TargetPlatform? platform}) =>
      build(AppColors.dark, Brightness.dark, platform: platform);

  static ThemeData build(
    AppColors c,
    Brightness brightness, {
    TargetPlatform? platform,
  }) {
    final target = platform ?? defaultTargetPlatform;
    final isCupertino =
        target == TargetPlatform.iOS || target == TargetPlatform.macOS;
    final type = AppTypography.withColor(c.textPrimary);
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.accent,
      onPrimary: c.onAccent,
      primaryContainer: c.accentSoft,
      onPrimaryContainer: c.textPrimary,
      secondary: c.accent,
      onSecondary: c.onAccent,
      error: c.negative,
      onError: c.surface,
      errorContainer: c.negativeSoft,
      onErrorContainer: c.negative,
      surface: c.surface,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      surfaceContainerLowest: c.surface,
      surfaceContainerLow: c.surface,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.surface,
      surfaceContainerHighest: c.sunken,
      surfaceTint: Colors.transparent,
      outline: c.borderStrong,
      outlineVariant: c.border,
      inverseSurface: c.inverseSurface,
      onInverseSurface: c.onInverseSurface,
      inversePrimary: c.inverseAccent,
      shadow: Colors.black,
      scrim: c.scrim,
    );
    final textTheme = TextTheme(
      displaySmall: type.hero,
      headlineMedium: type.title1,
      titleLarge: type.title2,
      titleMedium: type.headline,
      titleSmall: type.calloutStrong,
      bodyLarge: type.body,
      bodyMedium: type.callout,
      bodySmall: type.caption,
      labelLarge: type.headline,
      labelMedium: type.calloutStrong,
      labelSmall: type.tabLabel,
    );
    OutlineInputBorder outline(Color color, double width) => OutlineInputBorder(
      borderRadius: AppRadii.controlBorder,
      borderSide: BorderSide(color: color, width: width),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      platform: platform,
      colorScheme: scheme,
      fontFamily: AppFont.family,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      scaffoldBackgroundColor: c.canvas,
      canvasColor: c.canvas,
      dividerColor: c.border,
      splashFactory: isCupertino
          ? NoSplash.splashFactory
          : InkRipple.splashFactory,
      splashColor: c.pressedOverlay,
      highlightColor: isCupertino ? c.pressedOverlay : Colors.transparent,
      hoverColor: c.pressedOverlay,
      focusColor: c.accentSoft,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      extensions: [c, type],
      iconTheme: IconThemeData(color: c.textPrimary, size: AppSizes.icon),
      dividerTheme: DividerThemeData(
        color: c.border,
        thickness: AppSizes.hairline,
        space: AppSizes.hairline,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: c.canvas,
        foregroundColor: c.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: isCupertino,
        titleTextStyle: type.headline,
        iconTheme: IconThemeData(color: c.textPrimary, size: AppSizes.icon),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        modalBackgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: c.scrim,
        elevation: 0,
        modalElevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.overlayTop),
        clipBehavior: Clip.antiAlias,
        showDragHandle: false,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        barrierColor: c.scrim,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.overlayBorder,
        ),
        titleTextStyle: type.title2,
        contentTextStyle: type.body.copyWith(color: c.textSecondary),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.inverseSurface,
        contentTextStyle: type.callout.copyWith(color: c.onInverseSurface),
        actionTextColor: c.inverseAccent,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.controlBorder,
        ),
        insetPadding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          0,
          AppSpacing.gutter,
          AppSpacing.s12,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s16,
        ),
        hintStyle: type.body.copyWith(color: c.textTertiary),
        labelStyle: type.calloutStrong.copyWith(color: c.textSecondary),
        floatingLabelBehavior: FloatingLabelBehavior.never,
        helperStyle: type.callout.copyWith(color: c.textSecondary),
        errorStyle: type.callout.copyWith(color: c.negative),
        errorMaxLines: 3,
        helperMaxLines: 3,
        prefixIconColor: c.textSecondary,
        suffixIconColor: c.textSecondary,
        suffixStyle: type.body.copyWith(color: c.textSecondary),
        border: outline(c.borderStrong, AppSizes.hairline),
        enabledBorder: outline(c.borderStrong, AppSizes.hairline),
        focusedBorder: outline(c.accent, AppSizes.focusWidth),
        errorBorder: outline(c.negative, AppSizes.hairline),
        focusedErrorBorder: outline(c.negative, AppSizes.focusWidth),
        disabledBorder: outline(c.border, AppSizes.hairline),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.accent,
        selectionColor: c.accentSoft,
        selectionHandleColor: c.accent,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.accent),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? c.accent : null,
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.overlayBorder,
        ),
        headerBackgroundColor: c.surface,
        headerForegroundColor: c.textPrimary,
        headerHelpStyle: type.calloutStrong.copyWith(color: c.textSecondary),
        headerHeadlineStyle: type.title1,
        dividerColor: c.border,
        weekdayStyle: type.caption.copyWith(color: c.textSecondary),
        dayStyle: type.callout,
        yearStyle: type.callout,
        todayBorder: BorderSide(color: c.accent),
        cancelButtonStyle: TextButton.styleFrom(
          foregroundColor: c.accent,
          textStyle: type.headline,
          minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
        ),
        confirmButtonStyle: TextButton.styleFrom(
          foregroundColor: c.accent,
          textStyle: type.headline,
          minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
        ),
      ),
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: brightness,
        primaryColor: c.accent,
        scaffoldBackgroundColor: c.canvas,
        barBackgroundColor: c.surface,
        textTheme: CupertinoTextThemeData(
          primaryColor: c.accent,
          textStyle: type.body,
          dateTimePickerTextStyle: type.title2.copyWith(
            fontWeight: AppFont.regular,
          ),
        ),
      ),
    );
  }
}
