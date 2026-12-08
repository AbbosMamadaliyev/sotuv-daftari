// Phase 11.2: every screen and the main sheets, light and dark, against
// Flutter's accessibility guidelines (spec §6.3): touch targets of at least
// 48 × 48 (Android) and 44 × 44 (iOS), a label on everything that can be
// tapped, and text contrast of at least WCAG AA.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/app/routes.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/text/name_key.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';

import '../../app/app_test_utils.dart';
import '../record_flow_utils.dart';
import 'audit_utils.dart';

/// A common phone at the default text size: the guidelines are about the
/// app's own sizes and colours.
const Screen phone = (size: Size(390, 844), textScale: 1.0);

/// Text fully in view: not cut by the screen edge or half under the bottom
/// bar while a list scrolls (the bar's own labels count). With [within],
/// only text inside it (a sheet: what's behind its scrim isn't readable by
/// design).
Finder visibleText(WidgetTester tester, {Finder? within}) {
  final screen =
      Offset.zero & tester.view.physicalSize / tester.view.devicePixelRatio;
  final bars = [
    for (final bar in find.byType(AppBottomBar).evaluate())
      tester.getRect(find.byWidget(bar.widget)),
  ];
  return find.byElementPredicate((element) {
    if (element.widget is! Text) return false;
    if (within != null &&
        !find
            .descendant(of: within, matching: find.byWidget(element.widget))
            .evaluate()
            .isNotEmpty) {
      return false;
    }
    final box = element.renderObject;
    if (box is! RenderBox || !box.hasSize || !box.attached) return false;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    if (rect.isEmpty || screen.intersect(rect) != rect) return false;
    return bars.every(
      (bar) => !bar.overlaps(rect) || bar.intersect(rect) == rect,
    );
  }, description: 'text fully in view');
}

Future<void> meetsAllGuidelines(
  WidgetTester tester,
  String where, {
  Finder? within,
}) async {
  final handle = tester.ensureSemantics();
  expect(
    visibleText(tester, within: within),
    findsWidgets,
    reason: '$where: no text to check',
  );
  try {
    for (final (name, guideline) in [
      ('Android touch target', androidTapTargetGuideline),
      ('iOS touch target', iOSTapTargetGuideline),
      ('label', labeledTapTargetGuideline),
      // Each Text on what is painted behind it. (The stock text-contrast
      // guideline samples a whole semantics node, so a row's 1 px hairline
      // outweighs a short label and reads as the text colour.)
      (
        'text contrast',
        CustomMinimumContrastGuideline(
          finder: visibleText(tester, within: within),
        ),
      ),
    ]) {
      final result = await guideline.evaluate(tester);
      expect(
        result.passed,
        isTrue,
        reason: '$where — $name:\n${result.reason}',
      );
    }
  } finally {
    handle.dispose();
  }
}

void main() {
  for (final brightness in Brightness.values) {
    void useBrightness(WidgetTester tester) {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    }

    testWidgets('${brightness.name}: first launch', (tester) async {
      useScreen(tester, phone);
      useBrightness(tester);
      await pumpTestApp(tester, setUp: false);
      for (final location in [
        AppRoutes.welcome,
        AppRoutes.welcomeCurrency,
        AppRoutes.welcomeProduct,
      ]) {
        await visit(tester, location, scroll: false);
        await meetsAllGuidelines(tester, location);
      }
    });

    testWidgets('${brightness.name}: an empty book', (tester) async {
      useScreen(tester, phone);
      useBrightness(tester);
      await pumpTestApp(tester);
      for (final location in tabRoutes) {
        await visit(tester, location, scroll: false);
        await meetsAllGuidelines(tester, location);
      }
    });

    testWidgets('${brightness.name}: a full book, screens and sheets', (
      tester,
    ) async {
      useScreen(tester, phone);
      useBrightness(tester);
      await pumpTestApp(tester, seed: seedLong);
      final book = await loadBook(tester);
      for (final location in [
        ...tabRoutes,
        AppRoutes.product(book.products.first.id),
        AppRoutes.archiveMonth(YearMonth(2026, 11)),
        AppRoutes.owedCustomer(nameKey(longCustomer)),
        AppRoutes.history(needsReview: true),
      ]) {
        await visit(tester, location, scroll: false);
        await meetsAllGuidelines(tester, location);
      }

      // Quick add, and a record opened for editing.
      await visit(tester, AppRoutes.home, scroll: false);
      await tester.tap(find.bySemanticsLabel('Yozuv qoʻshish'));
      await settleApp(tester);
      expect(find.byType(AppSheet), findsOneWidget);
      await meetsAllGuidelines(
        tester,
        'quick add',
        within: find.byType(AppSheet),
      );
      await closeSheet(tester);

      await visit(tester, AppRoutes.moreHistory, scroll: false);
      await tap(tester, find.byType(RecordRow).first);
      expect(find.byType(AppSheet), findsOneWidget);
      await meetsAllGuidelines(
        tester,
        'record form',
        within: find.byType(AppSheet),
      );
      await closeSheet(tester);

      await visit(tester, AppRoutes.moreSettings, scroll: false);
      await tap(tester, find.widgetWithText(AppListRow, 'Valyuta'));
      await meetsAllGuidelines(
        tester,
        'currency sheet',
        within: find.byType(AppSheet),
      );
      await closeSheet(tester);
    });
  }

  testWidgets('a screen reader can press "+" and hears each field with its '
      'label', (tester) async {
    final handle = tester.ensureSemantics();
    useScreen(tester, phone);
    // A book with records: Home has no empty state with its own "Add".
    await pumpTestApp(tester, seed: seedLong);
    final add = find.semantics.byLabel('Yozuv qoʻshish');
    expect(
      add.evaluate().single,
      matchesSemantics(
        label: 'Yozuv qoʻshish',
        isButton: true,
        hasTapAction: true,
      ),
    );
    tester.semantics.tap(add);
    await settleApp(tester);
    expect(find.byType(AppSheet), findsOneWidget);
    // The price: its label and currency on the field itself; the quantity
    // read once.
    expect(
      find.bySemanticsLabel(RegExp(r'^Narxi \(1 dona\), soʻm\n0$')),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Narxi (1 dona)'), findsNothing);
    expect(find.bySemanticsLabel('Soni'), findsOneWidget);
    handle.dispose();
  });
}
