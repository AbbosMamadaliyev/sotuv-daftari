import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/money/money_formatter.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/ledger/ledger.dart';
import 'package:sotuv_daftari/domain/reports/debts.dart';
import 'package:sotuv_daftari/domain/reports/month_summary.dart';
import 'package:sotuv_daftari/features/quick_add/presentation/quick_add_sheet.dart';
import 'package:sotuv_daftari/features/records/presentation/history_screen.dart';

import '../../app/app_test_utils.dart';
import '../record_flow_utils.dart';

void main() {
  final money = MoneyFormatter(
    localeName: 'uz',
    symbol: 'soʻm',
    wholeUnits: true,
  );

  testWidgets('Home numbers equal the domain results', (tester) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedMonth);

    final book = await loadBook(tester);
    final today = d(2026, 12, 7);
    final ledger = Ledger.compute(
      purchases: book.purchases,
      sales: book.sales,
      returns: book.returns,
      adjustments: book.adjustments,
    );
    final summary = summarizeMonth(
      month: YearMonth(2026, 12),
      today: today,
      ledger: ledger,
      sales: book.sales,
      purchases: book.purchases,
      returns: book.returns,
      adjustments: book.adjustments,
      expenses: book.expenses,
    );
    final owed = totalOutstanding(
      computeDebts(
        sales: book.sales,
        today: today,
        returns: book.returns,
        payments: book.payments,
      ),
    );

    expect(find.text('Dekabr 2026'), findsOneWidget);
    expect(
      // The number, then what it counts.
      find.bySemanticsLabel(
        RegExp('^Foyda \\+${money.formatNumber(summary.profit)} soʻm\n.+'),
      ),
      findsOneWidget,
    );
    expect(statTiles(tester), {
      'Sotuv': money.format(summary.sales),
      'Olindi': money.format(summary.bought),
      'Qoldiq': money.format(summary.stockLeft.value),
      'Nasiya': money.format(owed),
      'Xarajat': money.format(summary.expenses),
      'Sof foyda': money.format(summary.netProfit),
    });
    // The same numbers by hand where they are round.
    expect(summary.sales, m(3 * 16000 - 16000 + 5000 + 15000));
    expect(summary.bought, m(5 * 13000)); // opening stock is November's
    expect(summary.expenses, m(7000));
    expect(owed, m(2 * 16000 - 20000));
    expect(find.text('Qaytarilgan: 16${nb}000${nb}soʻm'), findsOneWidget);
    expect(find.text('${summary.stockLeft.quantity} dona'), findsOneWidget);
    // The damaged piece shows in the caption.
    expect(find.textContaining('qoldiq tuzatishlari bilan: −'), findsOneWidget);

    // "Ruchka" was never bought: one sale needs checking (all-time).
    expect(find.text('1 ta sotuvni tekshirish kerak'), findsOneWidget);
    // Today's records, newest first.
    expect(find.text('Bugun'), findsOneWidget);
    expect(recordTitles(tester), ['Daftar', 'Ruchka']);
    expect(find.text('Tekshiring'), findsOneWidget);
  });

  testWidgets('past months: closed, their own records; none before the first', (
    tester,
  ) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedMonth);
    await tap(tester, find.byTooltip('Oldingi oy'));

    expect(find.text('Noyabr 2026'), findsOneWidget);
    expect(find.text('Oy yopilgan'), findsOneWidget);
    expect(find.text('Oy yozuvlari'), findsOneWidget);
    expect(find.text('25 noyabr'), findsOneWidget);
    expect(find.text('20 noyabr'), findsOneWidget);
    expect(recordTitles(tester), ['Daftar', 'Daftar']);
    // "Owed to me" is about now: only on the current month.
    expect(statTiles(tester).containsKey('Nasiya'), isFalse);
    expect(statTiles(tester)['Sotuv'], '30${nb}000${nb}soʻm');
    expect(statTiles(tester)['Olindi'], '0${nb}soʻm');
    // No months before the first record; closed records don't swipe.
    expect(arrow(tester, 'Oldingi oy').onPressed, isNull);
    expect(find.byType(Dismissible), findsNothing);

    // A closed month's record says why it can't change.
    await tap(tester, find.widgetWithText(RecordRow, 'Daftar').first);
    expect(find.byType(QuickAddSheet), findsNothing);
    expect(
      find.text('Bu oy yopilgan: yozuvlarini oʻzgartirib boʻlmaydi.'),
      findsOneWidget,
    );

    await tap(tester, find.byTooltip('Keyingi oy'));
    expect(find.text('Dekabr 2026'), findsOneWidget);
    expect(arrow(tester, 'Keyingi oy').onPressed, isNull);
  });

  testWidgets('tap a record → the same sheet, prefilled → Save; Undo', (
    tester,
  ) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedMonth);
    await tap(tester, find.widgetWithText(RecordRow, 'Daftar'));

    expect(find.text('Sotuvni tahrirlash'), findsOneWidget);
    expect(find.byType(AppSegmentedControl<Object>), findsNothing);
    expect(find.widgetWithText(MoneyField, '15${nb}000'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Oʻchirish'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Yana qoʻshish'), findsNothing);
    await tap(tester, find.byTooltip('Koʻpaytirish'));
    await tap(tester, find.widgetWithText(AppButton, 'Saqlash'));

    expect(find.byType(QuickAddSheet), findsNothing);
    expect(find.text('Oʻzgarishlar saqlandi'), findsOneWidget);
    var book = await loadBook(tester);
    var sale = book.sales.lastWhere((s) => s.unitPrice == m(15000));
    expect(sale.quantity, 2);
    expect(statTiles(tester)['Sotuv'], '67${nb}000${nb}soʻm');

    await tap(tester, find.text('Bekor qilish'));
    book = await loadBook(tester);
    sale = book.sales.lastWhere((s) => s.unitPrice == m(15000));
    expect(sale.quantity, 1);
    expect(statTiles(tester)['Sotuv'], '52${nb}000${nb}soʻm');
  });

  testWidgets('swipe deletes a sale with its payment and return; one Undo', (
    tester,
  ) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedMonth);
    final before = await loadBook(tester);
    await tap(tester, find.widgetWithText(AppButton, 'Hammasi'));
    expect(find.byType(HistoryScreen), findsOneWidget);

    final owedRow = find.ancestor(
      of: find.textContaining('Nasiya: Ali'),
      matching: find.byType(Dismissible),
    );
    await swipeLeft(tester, owedRow);
    expect(
      find.text(
        'Oʻchirildi: Daftar · 48${nb}000${nb}soʻm '
        '(toʻlov va qaytarishlari bilan)',
      ),
      findsOneWidget,
    );
    var book = await loadBook(tester);
    expect(book.sales, hasLength(before.sales.length - 1));
    expect(book.payments, isEmpty);
    expect(book.returns, isEmpty);
    expect(find.textContaining('Nasiya: Ali'), findsNothing);

    await tap(tester, find.text('Bekor qilish'));
    book = await loadBook(tester);
    expect(book.sales, before.sales);
    expect(book.payments, before.payments);
    expect(book.returns, before.returns);
    // Back in its place (the shorter list had scrolled up meanwhile).
    await reveal(tester, find.textContaining('Nasiya: Ali'));
    expect(find.textContaining('Nasiya: Ali'), findsOneWidget);
  });

  testWidgets('the edit sheet deletes too, with Undo', (tester) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedMonth);
    await tap(tester, find.widgetWithText(RecordRow, 'Ruchka'));
    await tap(tester, find.widgetWithText(AppButton, 'Oʻchirish'));

    expect(find.byType(QuickAddSheet), findsNothing);
    expect(
      find.text('Oʻchirildi: Ruchka · 5${nb}000${nb}soʻm'),
      findsOneWidget,
    );
    expect(recordTitles(tester), ['Daftar']);
    // The only flagged sale is gone: so is the banner.
    expect(find.text('1 ta sotuvni tekshirish kerak'), findsNothing);

    await tap(tester, find.text('Bekor qilish'));
    expect(recordTitles(tester), ['Daftar', 'Ruchka']);
    expect(find.text('1 ta sotuvni tekshirish kerak'), findsOneWidget);
  });

  testWidgets('the needs-checking banner opens just those sales', (
    tester,
  ) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedMonth);
    await tap(tester, find.text('1 ta sotuvni tekshirish kerak'));

    expect(find.byType(HistoryScreen), findsOneWidget);
    expect(
      tester
          .widget<AppChip>(find.widgetWithText(AppChip, 'Tekshirish kerak'))
          .selected,
      isTrue,
    );
    expect(recordTitles(tester), ['Ruchka']);
  });

  testWidgets('an empty notebook offers one clear action', (tester) async {
    usePhone(tester);
    await pumpTestApp(tester);
    expect(find.text('Daftaringiz boʻsh'), findsOneWidget);
    expect(statTiles(tester)['Sotuv'], '0${nb}soʻm');
    expect(arrow(tester, 'Oldingi oy').onPressed, isNull);
    await tap(tester, find.widgetWithText(AppButton, 'Yozuv qoʻshish'));
    expect(find.byType(QuickAddSheet), findsOneWidget);
  });

  testWidgets('Home fits Russian at 1.3× in dark mode', (tester) async {
    tester.platformDispatcher
      ..textScaleFactorTestValue = 1.3
      ..platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pumpTestApp(tester, language: 'ru', seed: seedMonth);
    expect(find.text('Декабрь 2026'), findsOneWidget);
    expect(find.text('1 продажу нужно проверить'), findsOneWidget);
    await tap(tester, find.widgetWithText(RecordRow, 'Daftar'));
    expect(find.text('Изменить продажу'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
