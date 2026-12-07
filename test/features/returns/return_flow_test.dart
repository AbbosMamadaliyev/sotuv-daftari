import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/features/expenses/presentation/expense_sheet.dart';
import 'package:sotuv_daftari/features/owed/presentation/owed_sheets.dart';
import 'package:sotuv_daftari/features/quick_add/presentation/quick_add_sheet.dart';
import 'package:sotuv_daftari/features/returns/presentation/return_sheet.dart';

import '../../app/app_test_utils.dart';
import '../record_flow_utils.dart';
import '../records/history_flow_test.dart' show openHistory;

Finder get addButton => find.descendant(
  of: find.byType(AppBottomBar),
  matching: find.bySemanticsLabel('Yozuv qoʻshish'),
);

Finder inSheet(Finder finder) =>
    find.descendant(of: find.byType(AppSheet), matching: finder);

Finder chip(String label) => inSheet(find.widgetWithText(AppChip, label));

void main() {
  testWidgets('quick add links: expense, debt payment, return', (tester) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedMonth);
    await tap(tester, addButton);
    expect(find.text('Yana yozish'), findsOneWidget);
    expect(chip('Xarajat'), findsOneWidget);
    expect(chip('Qarz toʻlovi'), findsOneWidget);
    expect(chip('Qaytarish'), findsOneWidget);

    await tap(tester, chip('Xarajat'));
    expect(find.byType(QuickAddSheet), findsNothing);
    expect(find.byType(ExpenseSheet), findsOneWidget);
    await tester.tapAt(const Offset(20, 40));
    await settleApp(tester);

    await tap(tester, addButton);
    await tap(tester, chip('Qarz toʻlovi'));
    expect(find.text('Kim toʻlayapti?'), findsOneWidget);
    await tap(tester, inSheet(find.widgetWithText(AppListRow, 'Ali')));
    expect(find.byType(LumpSumSheet), findsOneWidget);
    expect(find.text('Toʻlov: Ali'), findsOneWidget);
  });

  testWidgets('return from a picked sale: stock and debt follow, Undo', (
    tester,
  ) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedMonth);
    await tap(tester, addButton);
    await tap(tester, chip('Qaytarish'));
    expect(find.text('Qaysi sotuv?'), findsOneWidget);
    // Newest first; today's sales come before Ali's sale of 2 December.
    final rows = [
      for (final row in tester.widgetList<RecordRow>(
        inSheet(find.byType(RecordRow)),
      ))
        row.subtitle,
    ];
    expect(rows.first, startsWith('1 dona × 15${nb}000'));
    expect(rows, contains(contains('Ali · 1 dona qaytarilgan')));

    await tap(tester, inSheet(find.widgetWithText(RecordRow, 'Ruchka')));
    expect(find.byType(ReturnSheet), findsOneWidget);
    expect(find.text('Tovarni qaytarish'), findsOneWidget);
    expect(find.text('Qaytgan dona (1 donagacha)'), findsOneWidget);
    expect(find.text('5${nb}000${nb}soʻm'), findsWidgets);
    await tap(tester, inSheet(find.widgetWithText(AppButton, 'Saqlash')));
    expect(find.text('Saqlandi: Ruchka × 1'), findsOneWidget);
    expect((await loadBook(tester)).returns, hasLength(2));

    await tap(tester, find.text('Bekor qilish'));
    expect((await loadBook(tester)).returns, hasLength(1));
  });

  testWidgets('History: a return opens its form; edit and delete', (
    tester,
  ) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedMonth);
    await openHistory(tester, 'Boshqa', 'Tarix');
    await tap(
      tester,
      find.widgetWithText(RecordRow, 'Qaytarish · 1 dona · Ali'),
    );
    expect(find.text('Qaytarishni tahrirlash'), findsOneWidget);
    // The sale had 3; this return's own piece counts as returnable.
    expect(find.text('Qaytgan dona (3 donagacha)'), findsOneWidget);
    await tap(tester, inSheet(find.byTooltip('Koʻpaytirish')));
    await tap(tester, inSheet(find.widgetWithText(AppButton, 'Saqlash')));
    expect(find.text('Oʻzgarishlar saqlandi'), findsOneWidget);
    expect((await loadBook(tester)).returns.single.quantity, 2);

    await tap(
      tester,
      find.widgetWithText(RecordRow, 'Qaytarish · 2 dona · Ali'),
    );
    await tap(tester, inSheet(find.widgetWithText(AppButton, 'Oʻchirish')));
    expect((await loadBook(tester)).returns, isEmpty);
    await tap(tester, find.text('Bekor qilish'));
    expect((await loadBook(tester)).returns.single.quantity, 2);
  });

  testWidgets('an edited owed sale links to a return and a payment', (
    tester,
  ) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedMonth);
    await openHistory(tester, 'Boshqa', 'Tarix');
    await tap(
      tester,
      find.widgetWithText(
        RecordRow,
        'Sotildi · 3 dona × 16${nb}000 · Nasiya: Ali',
      ),
    );
    expect(find.text('Bu sotuv uchun'), findsOneWidget);
    await tap(tester, chip('Toʻlovni yozish'));
    expect(find.byType(QuickAddSheet), findsNothing);
    expect(find.byType(PaymentSheet), findsOneWidget);
    expect(find.text('Qolgan qarz'), findsOneWidget);
    expect(find.widgetWithText(MoneyField, '12${nb}000'), findsOneWidget);
    await tap(tester, inSheet(find.widgetWithText(AppButton, 'Saqlash')));
    expect(find.text('Saqlandi: Ali · 12${nb}000${nb}soʻm'), findsOneWidget);

    // Paid up: only the return link is left.
    await tap(
      tester,
      find.widgetWithText(
        RecordRow,
        'Sotildi · 3 dona × 16${nb}000 · Nasiya: Ali',
      ),
    );
    expect(chip('Toʻlovni yozish'), findsNothing);
    await tap(tester, chip('Tovarni qaytarish'));
    expect(find.byType(ReturnSheet), findsOneWidget);
    expect(find.text('Qaytgan dona (2 donagacha)'), findsOneWidget);
  });
}
