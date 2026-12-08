// The hosted privacy policy (docs/privacy/index.html, the stores' privacy URL)
// says what the in-app Privacy screen says (spec §5): every privacy string of
// both shipped languages is on the page. Re-generate it after changing them:
// python3 tool/store/make_privacy_page.py --updated YYYY-MM-DD [--contact …]
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String htmlEscape(String s) => const HtmlEscape().convert(s);

void main() {
  final page = File('docs/privacy/index.html').readAsStringSync();

  for (final language in ['uz', 'ru']) {
    test('$language: the page has every privacy string of the app', () {
      final arb =
          jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync())
              as Map<String, dynamic>;
      final keys = arb.keys.where((k) => k.startsWith('privacy')).toList();
      expect(keys, hasLength(11));
      for (final key in keys) {
        expect(
          page,
          contains(htmlEscape(arb[key] as String)),
          reason: '$key is missing or stale on the hosted page',
        );
      }
    });
  }
}
