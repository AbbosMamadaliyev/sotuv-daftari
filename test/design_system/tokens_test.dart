import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';

double _luminance(Color c) {
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

double contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  for (final (name, c) in [
    ('light', AppColors.light),
    ('dark', AppColors.dark),
  ]) {
    group('WCAG AA contrast ($name)', () {
      final text = {
        'textPrimary': c.textPrimary,
        'textSecondary': c.textSecondary,
        'textTertiary': c.textTertiary,
        'accent': c.accent,
        'positive': c.positive,
        'negative': c.negative,
        'warning': c.warning,
      };
      for (final MapEntry(key: label, value: color) in text.entries) {
        for (final (bgName, bg) in [
          ('canvas', c.canvas),
          ('surface', c.surface),
        ]) {
          test('$label on $bgName ≥ 4.5', () {
            expect(contrast(color, bg), greaterThanOrEqualTo(4.5));
          });
        }
      }
      final pairs = <String, (Color, Color, double)>{
        'textSecondary on sunken': (c.textSecondary, c.sunken, 4.5),
        'onAccent on accent': (c.onAccent, c.accent, 4.5),
        'accent on accentSoft': (c.accent, c.accentSoft, 4.5),
        'positive on positiveSoft': (c.positive, c.positiveSoft, 4.5),
        'negative on negativeSoft': (c.negative, c.negativeSoft, 4.5),
        'warning on warningSoft': (c.warning, c.warningSoft, 4.5),
        'snackbar text': (c.onInverseSurface, c.inverseSurface, 4.5),
        'snackbar action': (c.inverseAccent, c.inverseSurface, 4.5),
        'input outline on surface': (c.borderStrong, c.surface, 3),
        'input outline on canvas': (c.borderStrong, c.canvas, 3),
      };
      for (final MapEntry(key: label, value: (fg, bg, min)) in pairs.entries) {
        test('$label ≥ $min', () {
          expect(contrast(fg, bg), greaterThanOrEqualTo(min));
        });
      }
    });
  }

  test('themes carry the token extensions and the app font', () {
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      expect(theme.extension<AppColors>(), isNotNull);
      expect(theme.extension<AppTypography>(), isNotNull);
      expect(theme.textTheme.bodyLarge!.fontFamily, AppFont.family);
    }
    expect(AppTheme.dark().extension<AppColors>(), AppColors.dark);
  });

  test(
    'iOS has no ink splash; Android keeps the ripple and predictive back',
    () {
      expect(
        AppTheme.light(platform: TargetPlatform.iOS).splashFactory,
        NoSplash.splashFactory,
      );
      final android = AppTheme.light(platform: TargetPlatform.android);
      expect(android.splashFactory, InkRipple.splashFactory);
      expect(
        android.pageTransitionsTheme.builders[TargetPlatform.android],
        isA<PredictiveBackPageTransitionsBuilder>(),
      );
    },
  );

  test('colour lerp ends on the target palette', () {
    final mid = AppColors.light.lerp(AppColors.dark, 1);
    expect(mid.canvas, AppColors.dark.canvas);
    expect(AppColors.light.lerp(null, 0.5), AppColors.light);
  });

  test('money and hero styles use tabular figures', () {
    final type = AppTypography.withColor(Colors.black);
    expect(type.hero.fontFeatures, AppFont.tabular);
    expect(type.amount.fontFeatures, AppFont.tabular);
    expect(type.body.tabular.fontFeatures, AppFont.tabular);
  });

  // Slop pre-flight, automated: screens use only design-system tokens.
  test('no ad-hoc colours, font sizes or radii outside the design system', () {
    final forbidden = {
      'Color(': RegExp(r'\bColor\(0x'),
      'Colors.': RegExp(r'\bColors\.'),
      'fontSize:': RegExp(r'fontSize:'),
      'FontWeight.': RegExp(r'FontWeight\.'),
      'TextStyle(': RegExp(r'\bTextStyle\('),
      'circular(': RegExp(r'circular\('),
      'numeric EdgeInsets': RegExp(
        r'EdgeInsets\.[a-zA-Z]+\([^)]*\b[1-9]\d*(\.\d+)?\b',
      ),
      'numeric SizedBox': RegExp(r'SizedBox\((width|height): [1-9]'),
      'emoji': RegExp(r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}]', unicode: true),
    };
    final offenders = <String>[];
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where((f) => !f.path.startsWith('lib/design_system/'))
        .where((f) => !f.path.startsWith('lib/l10n/gen/'))
        .where((f) => !f.path.endsWith('.g.dart'));
    for (final file in files) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        for (final MapEntry(key: name, value: pattern) in forbidden.entries) {
          if (pattern.hasMatch(lines[i])) {
            offenders.add('${file.path}:${i + 1} $name');
          }
        }
      }
    }
    expect(offenders, isEmpty);
  });
}
