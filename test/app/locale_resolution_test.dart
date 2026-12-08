import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/app/locale_resolution.dart';

void main() {
  group('resolveAppLocale', () {
    test('uses the language chosen in Settings', () {
      expect(resolveAppLocale('ru'), const Locale('ru'));
      expect(resolveAppLocale('uz'), const Locale('uz'));
    });

    test('defaults to Uzbek (English is not offered in 1.0)', () {
      expect(resolveAppLocale(null), const Locale('uz'));
      expect(resolveAppLocale('en'), const Locale('uz'));
      expect(resolveAppLocale(''), const Locale('uz'));
    });
  });
}
