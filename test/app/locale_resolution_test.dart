import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/app/locale_resolution.dart';

void main() {
  group('resolveAppLocale', () {
    test('uses the first supported device language', () {
      expect(
        resolveAppLocale(const [Locale('de'), Locale('ru', 'RU')]),
        const Locale('ru'),
      );
      expect(
        resolveAppLocale(const [Locale('uz', 'UZ'), Locale('ru')]),
        const Locale('uz'),
      );
    });

    test('ignores script and region', () {
      expect(
        resolveAppLocale(const [
          Locale.fromSubtags(languageCode: 'uz', scriptCode: 'Cyrl'),
        ]),
        const Locale('uz'),
      );
      expect(resolveAppLocale(const [Locale('ru', 'KZ')]), const Locale('ru'));
    });

    test('falls back to Uzbek (English is not offered in 1.0)', () {
      expect(resolveAppLocale(const [Locale('en', 'US')]), const Locale('uz'));
      expect(resolveAppLocale(const []), const Locale('uz'));
      expect(resolveAppLocale(null), const Locale('uz'));
    });
  });
}
