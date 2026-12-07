import 'package:flutter/material.dart';

/// The app font, bundled (assets/fonts/onest, OFL). Covers Latin, Cyrillic,
/// Uzbek `ʻ`/`ʼ` (U+02BB/U+02BC), `−` (U+2212), NBSP and the currency signs
/// used by `AppCurrency`.
abstract final class AppFont {
  static const String family = 'Onest';

  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;

  /// Same-width digits so money columns line up.
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];
}

/// Type scale. Sizes follow iOS text sizes (body 17) so system text scaling
/// behaves like native apps. Colours default to `textPrimary`; components
/// recolour with `copyWith(color: …)`.
@immutable
final class AppTypography extends ThemeExtension<AppTypography> {
  const AppTypography({
    required this.hero,
    required this.title1,
    required this.title2,
    required this.headline,
    required this.body,
    required this.bodyMedium,
    required this.callout,
    required this.calloutStrong,
    required this.caption,
    required this.tabLabel,
    required this.amount,
  });

  factory AppTypography.withColor(Color color) => AppTypography(
    hero: _style(40, 46, AppFont.semiBold, color, -0.8, tabular: true),
    title1: _style(28, 34, AppFont.bold, color, -0.4),
    title2: _style(20, 26, AppFont.semiBold, color, 0),
    headline: _style(17, 22, AppFont.semiBold, color, 0),
    body: _style(17, 24, AppFont.regular, color, 0),
    bodyMedium: _style(17, 24, AppFont.medium, color, 0),
    callout: _style(15, 20, AppFont.regular, color, 0),
    calloutStrong: _style(15, 20, AppFont.semiBold, color, 0),
    caption: _style(13, 18, AppFont.medium, color, 0),
    tabLabel: _style(12, 14, AppFont.semiBold, color, 0),
    amount: _style(22, 28, AppFont.semiBold, color, -0.2, tabular: true),
  );

  /// The profit number on Home and in the archive (tabular).
  final TextStyle hero;

  /// Screen titles.
  final TextStyle title1;

  /// Sheet titles, month switcher, section titles.
  final TextStyle title2;

  /// Emphasised line text, buttons.
  final TextStyle headline;

  /// Default reading and input text.
  final TextStyle body;

  /// Row titles and input values.
  final TextStyle bodyMedium;

  /// Secondary lines, descriptions.
  final TextStyle callout;

  /// Field labels, list headers, banners.
  final TextStyle calloutStrong;

  /// Badges and small notes (smallest text in the app).
  final TextStyle caption;

  /// Bottom bar labels only.
  final TextStyle tabLabel;

  /// Stat tiles, money and quantity inputs (tabular).
  final TextStyle amount;

  static TextStyle _style(
    double size,
    double lineHeight,
    FontWeight weight,
    Color color,
    double letterSpacing, {
    bool tabular = false,
  }) => TextStyle(
    fontFamily: AppFont.family,
    fontSize: size,
    height: lineHeight / size,
    fontWeight: weight,
    color: color,
    letterSpacing: letterSpacing,
    leadingDistribution: TextLeadingDistribution.even,
    fontFeatures: tabular ? AppFont.tabular : null,
  );

  @override
  AppTypography copyWith() => this;

  @override
  AppTypography lerp(covariant AppTypography? other, double t) {
    if (other == null) return this;
    TextStyle mix(TextStyle a, TextStyle b) => TextStyle.lerp(a, b, t)!;
    return AppTypography(
      hero: mix(hero, other.hero),
      title1: mix(title1, other.title1),
      title2: mix(title2, other.title2),
      headline: mix(headline, other.headline),
      body: mix(body, other.body),
      bodyMedium: mix(bodyMedium, other.bodyMedium),
      callout: mix(callout, other.callout),
      calloutStrong: mix(calloutStrong, other.calloutStrong),
      caption: mix(caption, other.caption),
      tabLabel: mix(tabLabel, other.tabLabel),
      amount: mix(amount, other.amount),
    );
  }
}

extension TabularFigures on TextStyle {
  /// Same-width digits (money and quantity columns).
  TextStyle get tabular => copyWith(fontFeatures: AppFont.tabular);
}
