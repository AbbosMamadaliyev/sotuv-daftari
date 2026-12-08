// Simulator tour of the shell, products and quick add (PLAN.md Phase 5
// verification). Run with tool/sim_tour.sh on a fresh install, which takes a
// simulator screenshot at every `SHOT:` line and records the whole run.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sotuv_daftari/app/bootstrap.dart';
import 'package:sotuv_daftari/app/dev/dev_appearance.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/features/products/presentation/product_detail_screen.dart';
import 'package:sotuv_daftari/features/quick_add/presentation/quick_add_sheet.dart';

void main() {
  // Fully live: real frames, real keyboard, real animations in the recording.
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('shell, products and quick add tour', (tester) async {
    await bootstrap();

    Future<void> settle([int frames = 8]) async {
      await Future<void>.delayed(Duration(milliseconds: 60 * frames));
      await tester.pump();
    }

    Future<void> shot(String name) async {
      await settle(10);
      debugPrint('SHOT:$name');
      await Future<void>.delayed(const Duration(milliseconds: 1400));
    }

    Finder inSheet(Finder f) =>
        find.descendant(of: find.byType(QuickAddSheet), matching: f);

    Future<void> tap(Finder finder, {int frames = 10}) async {
      await tester.ensureVisible(finder.first);
      await settle(3);
      await tester.tap(finder.first);
      await settle(frames);
    }

    Future<void> type(Finder field, String text) async {
      await tap(field);
      await tester.enterText(field.first, text);
      await settle(6);
    }

    Finder button(String label) => find.widgetWithText(AppButton, label);
    final addButton = find.byType(AppBottomBar).first;
    Future<void> openQuickAdd() async {
      final plus = find.descendant(
        of: addButton,
        matching: find.byIcon(AppIcons.add),
      );
      await tap(plus, frames: 14);
    }

    Future<void> closeSheet() async {
      Navigator.of(tester.element(find.byType(AppSheet).first)).pop();
      await settle(14);
    }

    await settle(30);
    // A fresh install opens the first-launch screens: through them, no product.
    if (find.text('Boshlash').evaluate().isEmpty &&
        find.text('Davom etish').evaluate().isNotEmpty) {
      await tap(find.text('Davom etish'));
      await tap(find.text('Davom etish'));
      await tap(find.text('Boshlash'), frames: 16);
    }
    await shot('01-home');

    // Products: empty state.
    await tap(find.text('Mahsulotlar'));
    await shot('02-products-empty');

    // Quick add: Bought, a new product inline, opening stock, add another.
    await openQuickAdd();
    await shot('03-sheet-open-keyboard');
    await tap(inSheet(find.text('Olindi')));
    await tester.enterText(
      inSheet(find.byType(AppSearchField)),
      'Daftar A5, 96 varaq',
    );
    await settle();
    await shot('04-sheet-new-product');
    await tap(inSheet(find.textContaining('yangi mahsulot qoʻshish')));
    await shot('05-sheet-price-focused');
    await tester.enterText(inSheet(find.byType(MoneyField)).first, '12000');
    await settle(6);
    final quantity = find.descendant(
      of: find.byType(QuantityStepper),
      matching: find.byType(TextField),
    );
    await type(quantity, '20');
    await tap(inSheet(find.text('Koʻproq')));
    await tap(inSheet(find.text('Boshlangʻich qoldiq')));
    await shot('06-sheet-bought-more');
    await tap(button('Yana qoʻshish'), frames: 14);
    await shot('07-sheet-add-another');
    await tester.enterText(inSheet(find.byType(AppSearchField)), 'Ruchka koʻk');
    await settle();
    await tap(inSheet(find.textContaining('yangi mahsulot qoʻshish')));
    await tester.enterText(inSheet(find.byType(MoneyField)).first, '2000');
    await type(quantity, '50');
    await tap(button('Saqlash'), frames: 14);
    await shot('08-snackbar-bought');

    // Quick add: Sold, recent chip, price typed (never sold before).
    await openQuickAdd();
    await tap(inSheet(find.text('Sotildi')));
    await shot('09-sheet-sold-recent');
    await tap(inSheet(find.widgetWithText(AppChip, 'Daftar A5, 96 varaq')));
    await tester.enterText(inSheet(find.byType(MoneyField)).first, '18000');
    await type(quantity, '3');
    await shot('10-sheet-sold-filled');
    await tap(button('Saqlash'), frames: 14);

    // The typical sale: + → chip → Save (price prefilled).
    await openQuickAdd();
    await tap(inSheet(find.widgetWithText(AppChip, 'Daftar A5, 96 varaq')));
    await shot('11-sheet-three-taps');
    await tap(button('Saqlash'), frames: 14);
    await shot('12-snackbar-sold');

    // Oversell warning + owed sale with paid now.
    await openQuickAdd();
    await tap(inSheet(find.widgetWithText(AppChip, 'Ruchka koʻk')));
    await tester.enterText(inSheet(find.byType(MoneyField)).first, '3500');
    await type(quantity, '60');
    await shot('13-sheet-oversell');
    await tap(inSheet(find.text('Koʻproq')));
    await tap(inSheet(find.text('Nasiya')));
    await type(find.widgetWithText(AppTextField, 'Mijoz'), 'Ali aka');
    await type(inSheet(find.byType(MoneyField)).last, '50000');
    await shot('14-sheet-owed');
    await tap(button('Saqlash'), frames: 14);

    // Date picker: closed months disabled.
    await openQuickAdd();
    await tap(inSheet(find.text('Bugun')), frames: 14);
    await shot('15-date-picker');
    await tester.tap(
      find
          .descendant(
            of: find.byType(DatePickerDialog),
            matching: find.byType(TextButton),
          )
          .first,
    );
    await settle(10);
    await closeSheet();

    // Products list and detail.
    await shot('16-products-list');
    await tap(find.widgetWithText(ProductRow, 'Daftar A5, 96 varaq'));
    await shot('17-product-detail');
    await tester.drag(
      find.byType(CustomScrollView).last,
      const Offset(0, -400),
    );
    await settle(10);
    await shot('18-product-history');
    await tap(find.byTooltip('Tahrirlash'));
    await shot('19-product-edit');
    await closeSheet();
    await tester.tap(find.byType(BackButton).last);
    await settle(12);

    Future<void> variant(String prefix, DevAppearance appearance) async {
      devAppearance.value = appearance;
      await settle(14);
      final ru = appearance.locale?.languageCode == 'ru';
      await shot('$prefix-products');
      await tap(find.byType(ProductRow).first);
      await shot('$prefix-detail');
      await openQuickAdd();
      await tap(inSheet(find.text(ru ? 'Продано' : 'Sotildi')));
      if (inSheet(find.byType(PickedProductField)).evaluate().isEmpty) {
        await tap(inSheet(find.byType(AppChip).first));
      }
      // The draft remembers "More" and "On credit" from the last visit.
      final owed = inSheet(find.text(ru ? 'В долг' : 'Nasiya'));
      if (owed.evaluate().isEmpty) {
        await tap(inSheet(find.text(ru ? 'Ещё' : 'Koʻproq')));
      }
      final customer = inSheet(find.text(ru ? 'Покупатель' : 'Mijoz'));
      if (customer.evaluate().isEmpty) await tap(owed);
      FocusManager.instance.primaryFocus?.unfocus();
      await shot('$prefix-sheet');
      await tester.drag(
        find
            .descendant(
              of: find.byType(AppSheet),
              matching: find.byType(SingleChildScrollView),
            )
            .first,
        const Offset(0, -500),
      );
      await settle();
      await shot('$prefix-sheet-bottom');
      await closeSheet();
      await tester.tap(find.byType(BackButton).last);
      await settle(12);
    }

    await variant(
      'uz-dark',
      const DevAppearance(themeMode: ThemeMode.dark, locale: Locale('uz')),
    );
    await variant(
      'ru-dark-13',
      const DevAppearance(
        themeMode: ThemeMode.dark,
        locale: Locale('ru'),
        textScale: 1.3,
      ),
    );
    await variant(
      'ru-light-13',
      const DevAppearance(
        themeMode: ThemeMode.light,
        locale: Locale('ru'),
        textScale: 1.3,
      ),
    );
    expect(find.byType(ProductDetailScreen), findsNothing);
  });
}
