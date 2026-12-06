import 'dart:ui';

/// Locales shipped in release 1.0 (spec §11). English exists only as the ARB
/// template and is not offered to users yet.
const List<Locale> supportedAppLocales = [Locale('uz'), Locale('ru')];

/// The device's first supported language, otherwise Uzbek (PLAN.md §5).
/// Script and region are ignored: `uz_Cyrl_UZ` and `ru_KZ` still match.
Locale resolveAppLocale(List<Locale>? deviceLocales) {
  for (final device in deviceLocales ?? const <Locale>[]) {
    for (final supported in supportedAppLocales) {
      if (device.languageCode == supported.languageCode) return supported;
    }
  }
  return supportedAppLocales.first;
}
