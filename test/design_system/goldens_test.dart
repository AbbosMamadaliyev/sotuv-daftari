import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/design_system/catalog/catalog_sections.dart';

import 'ds_test_utils.dart';

/// Golden images of every component group (PLAN.md Phase 4.6): light and dark
/// in Uzbek on a 390-wide phone, and Russian at 1.3× text on a 360-wide phone
/// (the longest strings on the narrowest screen). Rendered with the bundled
/// fonts on macOS; regenerate with `flutter test --update-goldens`.
void main() {
  const variants = [
    (
      name: 'uz_light',
      dark: false,
      locale: Locale('uz'),
      width: 390.0,
      scale: 1.0,
    ),
    (
      name: 'uz_dark',
      dark: true,
      locale: Locale('uz'),
      width: 390.0,
      scale: 1.0,
    ),
    (
      name: 'ru_light_360_1.3x',
      dark: false,
      locale: Locale('ru'),
      width: 360.0,
      scale: 1.3,
    ),
  ];
  for (final group in CatalogGroup.values) {
    for (final v in variants) {
      testWidgets('${group.name} ${v.name}', (tester) async {
        const key = Key('golden-body');
        tester.view.devicePixelRatio = 2;
        tester.view.physicalSize = Size(v.width * 2, 3200 * 2);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          dsApp(
            CatalogGroupView(group),
            brightness: v.dark ? Brightness.dark : Brightness.light,
            locale: v.locale,
            textScale: v.scale,
            bodyKey: key,
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byKey(key),
          matchesGoldenFile('goldens/${group.name}_${v.name}.png'),
        );
      });
    }
  }
}
