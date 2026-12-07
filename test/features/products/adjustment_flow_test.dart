import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';
import 'package:sotuv_daftari/features/products/presentation/adjustment_sheet.dart';
import 'package:sotuv_daftari/features/products/presentation/product_detail_screen.dart';

import '../../app/app_test_utils.dart';
import '../record_flow_utils.dart';
import '../records/history_flow_test.dart' show openHistory;

Finder inSheet(Finder finder) =>
    find.descendant(of: find.byType(AppSheet), matching: finder);

/// The product page's "In stock" tile (scrolls back to the top first).
Future<String> inStock(WidgetTester tester) async {
  await tester.drag(
    find
        .descendant(
          of: find.byType(ProductDetailScreen),
          matching: find.byType(Scrollable),
        )
        .first,
    const Offset(0, 3000),
  );
  await settleApp(tester);
  return statTiles(tester)['Qoldiq']!;
}

Future<void> openDaftar(WidgetTester tester) async {
  await tap(tester, find.text('Mahsulotlar'));
  await tap(tester, find.widgetWithText(ProductRow, 'Daftar'));
  expect(find.byType(ProductDetailScreen), findsOneWidget);
}

/// Daftar in [seedMonth]: 10 + 5 bought, 2 + 3 + 1 sold, 1 returned,
/// 1 damaged → 9 in stock at an average cost of 11 000.
void main() {
  testWidgets('recount: the counted pieces, the difference at cost', (
    tester,
  ) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedMonth);
    await openDaftar(tester);
    expect(await inStock(tester), '9 dona');
    await tap(tester, find.widgetWithText(AppButton, 'Qoldiqni tuzatish'));
    expect(find.byType(AdjustmentSheet), findsOneWidget);
    expect(find.text('Qoldiq: 9 dona'), findsOneWidget);
    expect(
      tester
          .widget<AppChip>(
            inSheet(find.widgetWithText(AppChip, 'Qayta sanash')),
          )
          .selected,
      isTrue,
    );
    // Nothing changed yet: Save explains.
    await tap(tester, inSheet(find.widgetWithText(AppButton, 'Saqlash')));
    expect(
      find.text('Bu qoldiq bilan bir xil — tuzatadigan narsa yoʻq'),
      findsOneWidget,
    );
    await tap(tester, inSheet(find.byTooltip('Kamaytirish')));
    await tap(tester, inSheet(find.byTooltip('Kamaytirish')));
    expect(find.text('-2 dona'), findsNothing);
    expect(find.text('−2 dona'), findsOneWidget);
    expect(find.textContaining('zarar'), findsOneWidget);
    await tap(tester, inSheet(find.widgetWithText(AppButton, 'Saqlash')));
    expect(find.text('Saqlandi: Daftar · −2 dona'), findsOneWidget);
    expect(await inStock(tester), '7 dona');
    final adjustment = (await loadBook(tester)).adjustments.firstWhere(
      (a) => a.reason == AdjustmentReason.countCorrection,
    );
    expect(adjustment.quantityDelta, -2);

    await tap(tester, find.text('Bekor qilish'));
    expect(await inStock(tester), '9 dona');
  });

  testWidgets('write-off: lost pieces; more than the stock warns', (
    tester,
  ) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedMonth);
    await openDaftar(tester);
    await tap(tester, find.widgetWithText(AppButton, 'Qoldiqni tuzatish'));
    await tap(tester, inSheet(find.widgetWithText(AppChip, 'Yoʻqolgan')));
    expect(find.text('Chiqib ketgan dona'), findsOneWidget);
    final field = inSheet(find.byType(TextField)).first;
    await tester.enterText(field, '12');
    await settleApp(tester);
    expect(
      find.text('Bu sanada omborda faqat 9 dona. Baribir saqlash mumkin.'),
      findsOneWidget,
    );
    await tester.enterText(field, '3');
    await settleApp(tester);
    await tap(tester, inSheet(find.widgetWithText(AppButton, 'Saqlash')));
    expect(await inStock(tester), '6 dona');
    final lost = (await loadBook(
      tester,
    )).adjustments.firstWhere((a) => a.reason == AdjustmentReason.lost);
    expect(lost.quantityDelta, -3);
  });

  testWidgets('History: an adjustment opens as it was entered', (tester) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedMonth);
    await openHistory(tester, 'Boshqa', 'Tarix');
    await tap(
      tester,
      find.widgetWithText(
        RecordRow,
        'Qoldiqni tuzatish: shikastlangan · −1 dona',
      ),
    );
    expect(find.text('Tuzatishni tahrirlash'), findsOneWidget);
    expect(
      tester
          .widget<AppChip>(
            inSheet(find.widgetWithText(AppChip, 'Shikastlangan')),
          )
          .selected,
      isTrue,
    );
    await tap(tester, inSheet(find.byTooltip('Koʻpaytirish')));
    await tap(tester, inSheet(find.widgetWithText(AppButton, 'Saqlash')));
    expect(find.text('Oʻzgarishlar saqlandi'), findsOneWidget);
    expect((await loadBook(tester)).adjustments.single.quantityDelta, -2);

    await tap(tester, find.text('Bekor qilish'));
    expect((await loadBook(tester)).adjustments.single.quantityDelta, -1);
  });
}
