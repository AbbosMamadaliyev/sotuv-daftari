import 'package:flutter/material.dart';

/// Semantic colour tokens ("tidy ledger" direction, spec §7, PLAN.md Phase 4).
///
/// Warm paper canvas, ink text, ONE accent (ink blue). Green/red only for
/// profit/loss and always together with a sign or an icon. Every text colour
/// meets WCAG AA (≥ 4.5:1) on canvas and surface; [borderStrong] meets 3:1 for
/// input outlines. Numbers: docs/SPEC.md §13 #34.
@immutable
final class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvas,
    required this.surface,
    required this.sunken,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.positive,
    required this.positiveSoft,
    required this.negative,
    required this.negativeSoft,
    required this.warning,
    required this.warningSoft,
    required this.inverseSurface,
    required this.onInverseSurface,
    required this.inverseAccent,
    required this.pressedOverlay,
    required this.scrim,
    required this.overlayShadow,
  });

  /// Screen background (paper).
  final Color canvas;

  /// Sheets, dialogs, inputs, panels.
  final Color surface;

  /// Search fields, segmented-control tracks, icon wells.
  final Color sunken;

  /// Hairlines between rows and around panels.
  final Color border;

  /// Outlines of inputs and controls (≥ 3:1).
  final Color borderStrong;

  final Color textPrimary;
  final Color textSecondary;

  /// Hints, placeholders, disabled content.
  final Color textTertiary;

  /// The only accent: primary button, "+", selection, focus, links.
  final Color accent;
  final Color onAccent;

  /// Selected backgrounds.
  final Color accentSoft;

  /// Profit / money in (always with "+" or an up icon).
  final Color positive;
  final Color positiveSoft;

  /// Loss, errors, destructive actions (always with "−" or an icon).
  final Color negative;
  final Color negativeSoft;

  /// Needs review, low stock.
  final Color warning;
  final Color warningSoft;

  /// Snackbar (inverse) colours.
  final Color inverseSurface;
  final Color onInverseSurface;
  final Color inverseAccent;

  /// Laid over a control while it is pressed.
  final Color pressedOverlay;

  /// Behind modal sheets and dialogs.
  final Color scrim;

  /// Shadow for overlays only (sheets, dialogs, snackbars). Content never
  /// has shadows — it is separated by [border] hairlines.
  final List<BoxShadow> overlayShadow;

  static const AppColors light = AppColors(
    canvas: Color(0xFFF6F4EF),
    surface: Color(0xFFFFFFFF),
    sunken: Color(0xFFECE9E2),
    border: Color(0xFFDEDAD1),
    borderStrong: Color(0xFF8C877C),
    textPrimary: Color(0xFF1C1B18),
    textSecondary: Color(0xFF5C5850),
    textTertiary: Color(0xFF6E695F),
    accent: Color(0xFF2845C2),
    onAccent: Color(0xFFFFFFFF),
    accentSoft: Color(0xFFE4E8F8),
    positive: Color(0xFF1D7443),
    positiveSoft: Color(0xFFE1F0E6),
    negative: Color(0xFFB3261E),
    negativeSoft: Color(0xFFF8E3E0),
    warning: Color(0xFF8A5300),
    warningSoft: Color(0xFFFAEDD3),
    inverseSurface: Color(0xFF1C1B18),
    onInverseSurface: Color(0xFFF1EEE7),
    inverseAccent: Color(0xFF8FA6FF),
    pressedOverlay: Color(0x14000000),
    scrim: Color(0x66000000),
    overlayShadow: [
      BoxShadow(color: Color(0x1F000000), blurRadius: 24, offset: Offset(0, 8)),
    ],
  );

  static const AppColors dark = AppColors(
    canvas: Color(0xFF121211),
    surface: Color(0xFF1C1B19),
    sunken: Color(0xFF262522),
    border: Color(0xFF33312D),
    borderStrong: Color(0xFF7A766C),
    textPrimary: Color(0xFFF1EEE7),
    textSecondary: Color(0xFFB5B0A5),
    textTertiary: Color(0xFF949086),
    accent: Color(0xFF8FA6FF),
    onAccent: Color(0xFF0F1636),
    accentSoft: Color(0xFF232C4F),
    positive: Color(0xFF5FC48A),
    positiveSoft: Color(0xFF16301F),
    negative: Color(0xFFFF8B7E),
    negativeSoft: Color(0xFF3A1A17),
    warning: Color(0xFFEBB453),
    warningSoft: Color(0xFF352812),
    inverseSurface: Color(0xFFF1EEE7),
    onInverseSurface: Color(0xFF1C1B18),
    inverseAccent: Color(0xFF2845C2),
    pressedOverlay: Color(0x1AFFFFFF),
    scrim: Color(0x99000000),
    overlayShadow: [
      BoxShadow(color: Color(0x66000000), blurRadius: 24, offset: Offset(0, 8)),
    ],
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      canvas: mix(canvas, other.canvas),
      surface: mix(surface, other.surface),
      sunken: mix(sunken, other.sunken),
      border: mix(border, other.border),
      borderStrong: mix(borderStrong, other.borderStrong),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      textTertiary: mix(textTertiary, other.textTertiary),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      accentSoft: mix(accentSoft, other.accentSoft),
      positive: mix(positive, other.positive),
      positiveSoft: mix(positiveSoft, other.positiveSoft),
      negative: mix(negative, other.negative),
      negativeSoft: mix(negativeSoft, other.negativeSoft),
      warning: mix(warning, other.warning),
      warningSoft: mix(warningSoft, other.warningSoft),
      inverseSurface: mix(inverseSurface, other.inverseSurface),
      onInverseSurface: mix(onInverseSurface, other.onInverseSurface),
      inverseAccent: mix(inverseAccent, other.inverseAccent),
      pressedOverlay: mix(pressedOverlay, other.pressedOverlay),
      scrim: mix(scrim, other.scrim),
      overlayShadow: BoxShadow.lerpList(overlayShadow, other.overlayShadow, t)!,
    );
  }
}
