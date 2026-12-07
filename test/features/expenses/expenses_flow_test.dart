import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/features/expenses/presentation/categories_screen.dart';
import 'package:sotuv_daftari/features/expenses/presentation/expense_sheet.dart';
import 'package:sotuv_daftari/features/expenses/presentation/expenses_screen.dart';

import '../../app/app_test_utils.dart';
import '../record_flow_utils.dart';

Future<void> openExpenses(WidgetTester tester) async {
  await tap(tester, find.text('Boshqa'));
  await tap(tester, find.widgetWithText(AppListRow, 'Xarajatlar'));
  expect(find.byType(ExpensesScreen), findsOneWidget);
}

Finder inSheet(Finder finder) =>
    find.descendant(of: find.byType(AppSheet), matching: finder);

void main() {
  testWidgets('the month: total and rows; add with Undo', (tester) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedMonth);
    await openExpenses(tester);
    expect(statTiles(tester), {'Oy boʻyicha jami': '7${nb}000${nb}soʻm'});
    expect(recordTitles(tester), ['Yetkazib berish']);

    await tap(tester, find.byTooltip('Xarajat qoʻshish'));
    expect(find.byType(ExpenseSheet), findsOneWidget);
    expect(find.text('Yangi xarajat'), findsOneWidget);
    // Save without an amount: the field says what's missing.
    await tap(tester, inSheet(find.widgetWithText(AppButton, 'Saqlash')));
    expect(find.text('Summani kiriting'), findsOneWidget);

    await tester.enterText(find.byType(MoneyField), '5000');
    await settleApp(tester);
    // The last used category is picked; choose another.
    expect(
      tester
          .widget<AppChip>(find.widgetWithText(AppChip, 'Yetkazib berish'))
          .selected,
      isTrue,
    );
    await tap(tester, find.widgetWithText(AppChip, 'Reklama'));
    await tap(tester, inSheet(find.widgetWithText(AppButton, 'Saqlash')));

    expect(find.byType(ExpenseSheet), findsNothing);
    expect(find.text('Saqlandi: Reklama · 5${nb}000${nb}soʻm'), findsOneWidget);
    expect(statTiles(tester), {'Oy boʻyicha jami': '12${nb}000${nb}soʻm'});
    final added = (await loadBook(
      tester,
    )).expenses.firstWhere((e) => e.amount == m(5000));
    expect(added.date, d(2026, 12, 7));

    await tap(tester, find.text('Bekor qilish'));
    expect((await loadBook(tester)).expenses, hasLength(1));
    expect(statTiles(tester), {'Oy boʻyicha jami': '7${nb}000${nb}soʻm'});
  });

  testWidgets('tap a row: edit, then delete with Undo', (tester) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedMonth);
    await openExpenses(tester);
    await tap(tester, find.widgetWithText(RecordRow, 'Yetkazib berish'));
    expect(find.text('Xarajatni tahrirlash'), findsOneWidget);
    expect(find.widgetWithText(MoneyField, '7${nb}000'), findsOneWidget);

    await tester.enterText(find.byType(MoneyField), '8000');
    await tester.enterText(
      inSheet(find.widgetWithText(AppTextField, 'Izoh')),
      'Taksi',
    );
    await settleApp(tester);
    await tap(tester, inSheet(find.widgetWithText(AppButton, 'Saqlash')));
    expect(find.text('Oʻzgarishlar saqlandi'), findsOneWidget);
    Expense only = (await loadBook(tester)).expenses.single;
    expect((only.amount, only.note), (m(8000), 'Taksi'));

    await tap(tester, find.text('Bekor qilish'));
    only = (await loadBook(tester)).expenses.single;
    expect((only.amount, only.note), (m(7000), null));

    await tap(tester, find.widgetWithText(RecordRow, 'Yetkazib berish'));
    await tap(tester, inSheet(find.widgetWithText(AppButton, 'Oʻchirish')));
    expect((await loadBook(tester)).expenses, isEmpty);
    expect(
      find.text('Oʻchirildi: Yetkazib berish · 7${nb}000${nb}soʻm'),
      findsOneWidget,
    );
    expect(find.text('Bu oyda xarajat yoʻq'), findsOneWidget);
    await tap(tester, find.text('Bekor qilish'));
    expect((await loadBook(tester)).expenses.single.amount, m(7000));
  });

  testWidgets('a closed form keeps its draft until saved', (tester) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedMonth);
    await openExpenses(tester);
    await tap(tester, find.byTooltip('Xarajat qoʻshish'));
    await tester.enterText(find.byType(MoneyField), '3000');
    await settleApp(tester);
    await tester.tapAt(const Offset(20, 40));
    await settleApp(tester);
    expect(find.byType(ExpenseSheet), findsNothing);

    await tap(tester, find.byTooltip('Xarajat qoʻshish'));
    expect(find.widgetWithText(MoneyField, '3${nb}000'), findsOneWidget);
  });

  testWidgets('categories: rename, add, archive with Undo, restore', (
    tester,
  ) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedMonth);
    await openExpenses(tester);
    await tap(tester, find.widgetWithText(AppButton, 'Toifalar'));
    expect(find.byType(ExpenseCategoriesScreen), findsOneWidget);
    expect(find.text('Xarajat toifalari'), findsOneWidget);

    await tap(tester, find.widgetWithText(AppListRow, 'Ijara'));
    expect(find.text('Toifani tahrirlash'), findsOneWidget);
    await tester.enterText(inSheet(find.byType(TextField)), 'Doʻkon ijarasi');
    await settleApp(tester);
    await tap(tester, inSheet(find.widgetWithText(AppButton, 'Saqlash')));
    expect(find.widgetWithText(AppListRow, 'Doʻkon ijarasi'), findsOneWidget);

    await tap(tester, find.byTooltip('Toifa qoʻshish'));
    expect(find.text('Yangi toifa'), findsOneWidget);
    await tester.enterText(inSheet(find.byType(TextField)), 'Internet');
    await settleApp(tester);
    await tap(tester, inSheet(find.widgetWithText(AppButton, 'Saqlash')));
    expect(find.widgetWithText(AppListRow, 'Internet'), findsOneWidget);

    await tap(tester, find.widgetWithText(AppListRow, 'Internet'));
    await tap(
      tester,
      inSheet(find.widgetWithText(AppButton, 'Arxivga oʻtkazish')),
    );
    expect(find.text('Arxivga oʻtkazildi: Internet'), findsOneWidget);
    var internet = (await loadBook(
      tester,
    )).expenseCategories.firstWhere((c) => c.customName == 'Internet');
    expect(internet.isArchived, isTrue);
    await tap(tester, find.text('Bekor qilish'));
    internet = (await loadBook(
      tester,
    )).expenseCategories.firstWhere((c) => c.customName == 'Internet');
    expect(internet.isArchived, isFalse);
  });
}
