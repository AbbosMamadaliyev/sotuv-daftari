import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/app/di.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/repositories/book_repository.dart';
import 'package:sotuv_daftari/domain/repositories/expense_repository.dart';
import 'package:sotuv_daftari/features/records/presentation/history_screen.dart';

import '../../app/app_test_utils.dart';
import '../record_flow_utils.dart';

/// [seedMonth] plus an expense with a note to search for.
Future<void> seedHistory() async {
  await seedMonth();
  final categories =
      (await getIt<BookRepository>().loadBook()).expenseCategories;
  await getIt<ExpenseRepository>().add(
    ExpenseDraft(
      amount: m(12000),
      categoryId: categories.first.id,
      date: d(2026, 12, 6),
      note: 'Taksi, bozorga',
    ),
  );
}

/// A tall window: every row of the whole history is built at once.
void useTallPhone(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1290, 9000)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> openHistory(
  WidgetTester tester,
  String more,
  String history,
) async {
  await tap(tester, find.text(more));
  await tap(tester, find.widgetWithText(AppListRow, history));
  expect(find.byType(HistoryScreen), findsOneWidget);
}

Future<void> search(WidgetTester tester, String text) async {
  await tester.enterText(
    find.descendant(
      of: find.byType(HistoryScreen),
      matching: find.byType(TextField),
    ),
    text,
  );
  await settleApp(tester);
}

AppChip chip(WidgetTester tester, String label) =>
    tester.widget(find.widgetWithText(AppChip, label));

/// Picks [option] in the sheet the chip [label] opens.
Future<void> pick(WidgetTester tester, String label, String option) async {
  await tap(tester, find.widgetWithText(AppChip, label));
  await tap(
    tester,
    find.descendant(of: find.byType(AppSheet), matching: find.text(option)),
  );
  expect(find.byType(AppSheet), findsNothing);
}

void main() {
  testWidgets('an empty History says what shows up here and opens quick '
      'add', (tester) async {
    usePhone(tester);
    await pumpTestApp(tester);
    await openHistory(tester, 'Boshqa', 'Tarix');
    expect(find.text('Hali yozuv yoʻq'), findsOneWidget);
    expect(
      find.textContaining('Har bir xarid, sotuv, xarajat va toʻlov'),
      findsOneWidget,
    );
    await tap(tester, find.widgetWithText(AppButton, 'Yozuv qoʻshish'));
    expect(find.byType(AppSheet), findsOneWidget);
  });

  testWidgets('every record, newest first, under its date', (tester) async {
    useTallPhone(tester);
    await pumpTestApp(tester, seed: seedHistory);
    await openHistory(tester, 'Boshqa', 'Tarix');

    // 2 in November, 9 in December (the payment is a record of its own).
    expect(recordTitles(tester), hasLength(11));
    expect(recordTitles(tester).take(3), [
      'Daftar',
      'Ruchka',
      'Yetkazib berish',
    ]);
    expect(recordTitles(tester).last, 'Daftar');
    for (final date in [
      'Bugun',
      'Kecha',
      '5 dekabr',
      '25 noyabr',
      '20 noyabr',
    ]) {
      expect(find.text(date), findsOneWidget, reason: date);
    }
    expect(chip(tester, 'Barcha turlar').selected, isFalse);
    expect(find.widgetWithText(AppChip, 'Tozalash'), findsNothing);
    // One "Ruchka" sale was never bought.
    expect(find.widgetWithText(AppChip, 'Tekshirish kerak'), findsOneWidget);
  });

  testWidgets('search: product, customer, note; nothing found', (tester) async {
    useTallPhone(tester);
    await pumpTestApp(tester, seed: seedHistory);
    await openHistory(tester, 'Boshqa', 'Tarix');

    await search(tester, 'ruch');
    expect(recordTitles(tester), ['Ruchka']);

    // The customer: the owed sale, its return and its payment.
    await search(tester, 'ALI');
    expect(recordTitles(tester), unorderedEquals(['Daftar', 'Daftar', 'Ali']));

    // A note, and the category's name.
    await search(tester, 'bozor');
    expect(recordTitles(tester), ['Yetkazib berish']);
    await search(tester, 'yetkazib');
    expect(recordTitles(tester), hasLength(2));

    await search(tester, 'zzz');
    expect(find.byType(RecordRow), findsNothing);
    expect(find.text('Hech narsa topilmadi'), findsOneWidget);

    await search(tester, '');
    expect(recordTitles(tester), hasLength(11));
  });

  testWidgets('filters: type, product, month; Clear keeps the search', (
    tester,
  ) async {
    useTallPhone(tester);
    await pumpTestApp(tester, seed: seedHistory);
    await openHistory(tester, 'Boshqa', 'Tarix');

    await pick(tester, 'Barcha turlar', 'Olindi');
    expect(chip(tester, 'Olindi').selected, isTrue);
    expect(recordTitles(tester), ['Daftar', 'Daftar']);
    expect(find.widgetWithText(AppChip, 'Tozalash'), findsOneWidget);

    await pick(tester, 'Olindi', 'Barcha turlar');
    await pick(tester, 'Barcha mahsulotlar', 'Ruchka');
    expect(chip(tester, 'Ruchka').selected, isTrue);
    expect(recordTitles(tester), ['Ruchka']);

    await pick(tester, 'Ruchka', 'Barcha mahsulotlar');
    await pick(tester, 'Butun davr', 'Noyabr 2026');
    expect(recordTitles(tester), ['Daftar', 'Daftar']);
    expect(find.text('25 noyabr'), findsOneWidget);

    // Filters combine with the search; Clear drops the filters only.
    await search(tester, 'ali');
    expect(find.text('Hech narsa topilmadi'), findsOneWidget);
    await tap(tester, find.widgetWithText(AppChip, 'Tozalash'));
    expect(chip(tester, 'Butun davr').selected, isFalse);
    expect(recordTitles(tester), hasLength(3));

    await pick(tester, 'Barcha turlar', 'Toʻlov');
    expect(recordTitles(tester), ['Ali']);
    expect(find.textContaining('20${nb}000${nb}soʻm'), findsOneWidget);
  });

  testWidgets('the needs-checking filter switches on and off', (tester) async {
    useTallPhone(tester);
    await pumpTestApp(tester, seed: seedHistory);
    await openHistory(tester, 'Boshqa', 'Tarix');

    await tap(tester, find.widgetWithText(AppChip, 'Tekshirish kerak'));
    expect(chip(tester, 'Tekshirish kerak').selected, isTrue);
    expect(recordTitles(tester), ['Ruchka']);
    await tap(tester, find.widgetWithText(AppChip, 'Tekshirish kerak'));
    expect(recordTitles(tester), hasLength(11));
  });

  testWidgets('an empty notebook has an empty history', (tester) async {
    usePhone(tester);
    await pumpTestApp(tester);
    await openHistory(tester, 'Boshqa', 'Tarix');
    expect(find.text('Hali yozuv yoʻq'), findsOneWidget);
    expect(find.byType(AppChip), findsNothing);
  });

  testWidgets('History fits Russian at 1.3× in dark mode', (tester) async {
    tester.platformDispatcher
      ..textScaleFactorTestValue = 1.3
      ..platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pumpTestApp(tester, language: 'ru', seed: seedHistory);
    await openHistory(tester, 'Ещё', 'История');
    expect(find.text('Товар, клиент или заметка'), findsOneWidget);
    await pick(tester, 'Все типы', 'Расход');
    await pick(tester, 'За всё время', 'Декабрь 2026');
    expect(recordTitles(tester), ['Доставка', 'Доставка']);
    // Every filter that is on — and Clear — is in sight, not scrolled away.
    final screen = Offset.zero & tester.view.physicalSize / 3;
    for (final label in ['Расход', 'Декабрь 2026', 'Нужно проверить']) {
      final rect = tester.getRect(find.widgetWithText(AppChip, label));
      expect(screen.contains(rect.topLeft), isTrue, reason: label);
      expect(screen.contains(rect.bottomRight), isTrue, reason: label);
    }
    expect(
      screen.contains(
        tester.getRect(find.widgetWithText(AppChip, 'Очистить')).bottomRight,
      ),
      isTrue,
    );
    await search(tester, 'такси');
    expect(find.text('Ничего не найдено'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
