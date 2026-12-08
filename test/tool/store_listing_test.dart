// The store texts in store/listing.md stay inside each store's limits
// (App Store Connect / Google Play Console refuse longer ones).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The text under a `**Label (…):**` line: up to the next `**` label or
/// section break.
String field(String section, String label) {
  final start = section.indexOf('**$label');
  expect(start, isNot(-1), reason: '$label is missing');
  final body = section.substring(section.indexOf('\n', start) + 1);
  final end = RegExp(r'\n(\*\*|---)').firstMatch(body)?.start ?? body.length;
  return body.substring(0, end).trim();
}

void main() {
  final listing = File('store/listing.md').readAsStringSync();

  for (final (language, heading) in [
    ('uz', '## Uzbek'),
    ('ru', '## Russian'),
  ]) {
    final start = listing.indexOf(heading);
    final section = listing.substring(start, listing.indexOf('\n---', start));

    test('$language: every text fits its store limit', () {
      for (final (label, limit) in [
        ('Subtitle', 30),
        ('Promotional text', 170),
        ('Keywords', 100),
        ('Short description', 80),
        ('Description', 4000),
        ("What's new", 4000),
      ]) {
        final text = field(section, label);
        expect(text, isNotEmpty, reason: label);
        expect(
          text.runes.length,
          lessThanOrEqualTo(limit),
          reason: '$language $label: ${text.runes.length} > $limit',
        );
      }
      final keywords = field(section, 'Keywords');
      expect(keywords, isNot(contains(' ')), reason: 'keywords: no spaces');
      expect(
        keywords.split(',').toSet(),
        hasLength(keywords.split(',').length),
        reason: 'keywords: no repeats',
      );
    });
  }
}
