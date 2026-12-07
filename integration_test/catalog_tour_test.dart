// Simulator tour of the component catalog (PLAN.md Phase 4 verification).
// Run with tool/sim_tour.sh, which takes a simulator screenshot at every
// `SHOT:` line and records the whole run.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sotuv_daftari/app/bootstrap.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';

void main() {
  // Fully live: the engine draws every vsync frame like a real app, so the
  // recording shows real animations, not test-driven jumps.
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('component catalog tour', (tester) async {
    await bootstrap();

    // The catalog has an endless loading spinner, so never pumpAndSettle;
    // wait in real time instead.
    Future<void> settle([int frames = 8]) async {
      await Future<void>.delayed(Duration(milliseconds: 60 * frames));
      await tester.pump();
    }

    Future<void> shot(String name) async {
      await settle();
      debugPrint('SHOT:$name');
      await Future<void>.delayed(const Duration(milliseconds: 1400));
    }

    await settle(30);
    final list = find.byType(ListView).first;

    Future<void> tour(String prefix) async {
      await tester.drag(list, const Offset(0, 30000));
      await settle(12);
      for (var page = 0; page < 8; page++) {
        await shot('$prefix-$page');
        await tester.drag(list, const Offset(0, -640));
        await settle(12);
      }
    }

    Future<void> tapButton(String label) async {
      final button = find.widgetWithText(AppButton, label);
      await tester.scrollUntilVisible(
        button,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await settle();
      await tester.tap(button);
      await settle(10);
    }

    Future<void> overlays(String prefix, {required bool uz}) async {
      // Quick-add layout sheet: picker focused, type, price, save.
      await tapButton(uz ? 'Sotildi' : 'Продано');
      await shot('$prefix-sheet');
      final sheetFields = find.descendant(
        of: find.byType(AppSheet),
        matching: find.byType(TextField),
      );
      await tester.enterText(sheetFields.first, 'sum');
      await shot('$prefix-sheet-search');
      await tester.tap(sheetFields.last);
      await tester.enterText(sheetFields.last, '1500000');
      await shot('$prefix-sheet-price');
      await tester.tap(
        find.widgetWithText(AppButton, uz ? 'Saqlash' : 'Сохранить').last,
      );
      await settle(12);
      await shot('$prefix-snackbar');
      // Reopen-month confirmation (platform dialog).
      await tapButton(uz ? 'Oyni ochish' : 'Открыть месяц');
      await shot('$prefix-dialog');
      await tester.tap(find.text(uz ? 'Bekor qilish' : 'Отмена').last);
      await settle(12);
    }

    await tour('1-uz-light');
    await overlays('1-uz-light', uz: true);

    // Theme: Auto -> Light -> Dark.
    await tester.drag(list, const Offset(0, 30000));
    await settle();
    await tester.tap(find.text('Auto'));
    await settle();
    await tester.tap(find.text('Light'));
    await settle(12);
    await tour('2-uz-dark');
    await overlays('2-uz-dark', uz: true);

    // Russian, 1.3× text, dark then light.
    await tester.drag(list, const Offset(0, 30000));
    await settle();
    await tester.tap(find.text('uz'));
    await settle();
    await tester.tap(find.text('1.0×'));
    await settle(12);
    await tour('3-ru-dark-1.3x');
    await overlays('3-ru-dark-1.3x', uz: false);
    await tester.drag(list, const Offset(0, 30000));
    await settle();
    await tester.tap(find.text('Dark'));
    await settle(12);
    await tour('4-ru-auto-1.3x');
    await overlays('4-ru-auto-1.3x', uz: false);
  });
}
