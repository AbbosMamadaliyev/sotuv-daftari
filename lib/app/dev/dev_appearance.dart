import 'package:flutter/material.dart';

/// Debug-only appearance overrides used by the component catalog to flip
/// theme, language and text size app-wide (sheets and dialogs included).
/// Release builds never change it: the system theme and text size, the
/// language from Settings.
@immutable
final class DevAppearance {
  const DevAppearance({
    this.themeMode = ThemeMode.system,
    this.locale,
    this.textScale,
  });

  final ThemeMode themeMode;
  final Locale? locale;
  final double? textScale;

  DevAppearance copyWith({
    ThemeMode? themeMode,
    Locale? Function()? locale,
    double? Function()? textScale,
  }) => DevAppearance(
    themeMode: themeMode ?? this.themeMode,
    locale: locale == null ? this.locale : locale(),
    textScale: textScale == null ? this.textScale : textScale(),
  );
}

final ValueNotifier<DevAppearance> devAppearance = ValueNotifier(
  const DevAppearance(),
);
