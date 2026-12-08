import 'dart:ui';

/// Locales shipped in release 1.0 (spec §11); the first is the default.
/// English exists only as the ARB template and is not offered to users yet.
const List<Locale> supportedAppLocales = [Locale('uz'), Locale('ru')];

/// The language chosen in Settings, otherwise Uzbek. The phone's language is
/// not consulted (spec §11, decision #40): a Russian phone still opens in
/// Uzbek until the owner switches.
Locale resolveAppLocale(String? languageCode) {
  for (final supported in supportedAppLocales) {
    if (supported.languageCode == languageCode) return supported;
  }
  return supportedAppLocales.first;
}

/// Each language in its own words, whatever the app speaks now, so it can
/// always be found again in the picker.
String appLanguageName(Locale locale) => switch (locale.languageCode) {
  'ru' => 'Русский',
  _ => 'Oʻzbekcha',
};
