import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sotuv_daftari/app/di.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/money/money_formatter.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/ledger/ledger.dart';
import 'package:sotuv_daftari/domain/reports/month_summary.dart';
import 'package:sotuv_daftari/domain/repositories/product_repository.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';
import 'package:sotuv_daftari/features/archive/presentation/archive_month_screen.dart';
import 'package:sotuv_daftari/features/archive/presentation/archive_screen.dart';
import 'package:sotuv_daftari/features/quick_add/presentation/quick_add_sheet.dart';
import 'package:sotuv_daftari/features/records/presentation/history_screen.dart';
import 'package:sotuv_daftari/features/records/presentation/record_list.dart';

import '../../app/app_test_utils.dart';
import '../../data/db_test_utils.dart' show TestClock;
import '../record_flow_utils.dart';

const String closed = 'Oy yopilgan';
const String openMonth = 'Oyni ochish';
const String closeMonth = 'Oyni yopish';
const String reopenedStatus = 'Oʻzgartirish uchun ochiq';

Future<void> openArchive(WidgetTester tester) async {
  await tester.tap(find.text('Arxiv').last);
  await settleApp(tester);
}

/// The month card with this title.
Finder card(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(MonthCard));

/// A button of the open dialog.
Finder dialogButton(String label) => find.descendant(
  of: find.byType(Dialog),
  matching: find.widgetWithText(TextButton, label),
);

/// Swipe-to-delete wrappers of record rows (a snackbar has its own).
final Finder recordSwipes = find.descendant(
  of: find.byType(RecordSliverList),
  matching: find.byType(Dismissible),
);

/// The app bar's back button (`pageBack` looks for an English tooltip).
Future<void> goBack(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await settleApp(tester);
}

Future<YearMonth?> reopenedMonth(WidgetTester tester) async => (await drive(
  tester,
  () => getIt<SettingsRepository>().load(),
)).reopenedMonth;

/// November only: opening stock of 10 "Daftar" at 10 000 and a sale of 2 at
/// 15 000.
Future<void> seedNovember() async {
  final clock = getIt<Clock>() as TestClock;
  clock.time = DateTime(2026, 11, 20, 9);
  final daftar = await getIt<ProductRepository>().create(
    const ProductDraft(name: 'Daftar'),
  );
  await getIt<PurchaseRepository>().add(
    PurchaseDraft(
      productId: daftar.id,
      quantity: 10,
      unitPrice: m(10000),
      date: d(2026, 11, 20),
      isOpeningStock: true,
    ),
  );
  clock.time = DateTime(2026, 11, 25, 9);
  await getIt<SaleRepository>().add(
    SaleDraft(
      productId: daftar.id,
      quantity: 2,
      unitPrice: m(15000),
      date: d(2026, 11, 25),
    ),
  );
}

void main() {
  final money = MoneyFormatter(
    localeName: 'uz',
    symbol: 'soʻm',
    wholeUnits: true,
  );

  testWidgets('Archive: past months with the domain numbers → the month', (
    tester,
  ) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedMonth);
    await openArchive(tester);

    // Only November: December is the current month (Home).
    expect(find.byType(MonthCard), findsOneWidget);
    expect(find.text('Noyabr 2026'), findsOneWidget);
    expect(find.text(closed), findsOneWidget);

    final book = await loadBook(tester);
    final ledger = Ledger.compute(
      purchases: book.purchases,
      sales: book.sales,
      returns: book.returns,
      adjustments: book.adjustments,
    );
    final nov = summarizeMonth(
      month: YearMonth(2026, 11),
      today: d(2026, 12, 7),
      ledger: ledger,
      sales: book.sales,
      purchases: book.purchases,
      returns: book.returns,
      adjustments: book.adjustments,
      expenses: book.expenses,
    );
    expect(statTiles(tester), {
      'Foyda': money.format(nov.profit),
      'Sof foyda': money.format(nov.netProfit),
      'Sotuv': money.format(nov.sales),
      'Qoldiq': money.format(nov.stockLeft.value),
    });
    // By hand: 2 × 15 000 sold at a cost of 10 000; 8 left at 10 000.
    expect(nov.profit, m(10000));
    expect(nov.stockLeft.value, m(80000));
    expect(find.text('8 dona'), findsOneWidget);

    await tap(tester, card('Noyabr 2026'));
    expect(find.byType(ArchiveMonthScreen), findsOneWidget);
    expect(find.text('Noyabr 2026'), findsOneWidget);
    expect(find.text(closed), findsOneWidget);
    expect(find.widgetWithText(AppButton, openMonth), findsOneWidget);
    // Same dashboard as Home: no "Owed to me" for a past month.
    expect(statTiles(tester), {
      'Sotuv': money.format(nov.sales),
      'Olindi': '0${nb}soʻm',
      'Qoldiq': money.format(nov.stockLeft.value),
      'Xarajat': '0${nb}soʻm',
      'Sof foyda': money.format(nov.netProfit),
    });
    expect(
      find.bySemanticsLabel(
        RegExp('^Foyda \\+${money.formatNumber(nov.profit)} soʻm\n'),
      ),
      findsOneWidget,
    );
    // All of the month's records, dated; read-only.
    expect(find.text('25 noyabr'), findsOneWidget);
    expect(find.text('20 noyabr'), findsOneWidget);
    expect(recordTitles(tester), ['Daftar', 'Daftar']);
    expect(recordSwipes, findsNothing);

    // "See all" stays in the Archive tab, filtered to November.
    await tap(tester, find.widgetWithText(AppButton, 'Hammasi'));
    expect(find.byType(HistoryScreen), findsOneWidget);
    expect(find.widgetWithText(AppChip, 'Noyabr 2026'), findsOneWidget);
    expect(recordTitles(tester), ['Daftar', 'Daftar']);

    // Tapping the open tab goes back to the list.
    await openArchive(tester);
    expect(find.byType(ArchiveScreen), findsOneWidget);
    expect(find.byType(ArchiveMonthScreen), findsNothing);
  });

  testWidgets('reopen a closed month: confirm, edit, then close it again', (
    tester,
  ) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedMonth);
    await openArchive(tester);
    await tap(tester, card('Noyabr 2026'));

    // Cancel keeps it closed.
    await tap(tester, find.widgetWithText(AppButton, openMonth));
    expect(
      find.text('Noyabr 2026 oʻzgartirish uchun ochilsinmi?'),
      findsOneWidget,
    );
    expect(
      find.text('Undan keyingi oylarning raqamlari oʻzgarishi mumkin.'),
      findsOneWidget,
    );
    await tap(tester, dialogButton('Bekor qilish'));
    expect(await reopenedMonth(tester), isNull);
    expect(find.text(closed), findsOneWidget);

    await tap(tester, find.widgetWithText(AppButton, openMonth));
    await tap(tester, dialogButton(openMonth));
    expect(await reopenedMonth(tester), YearMonth(2026, 11));
    expect(find.text(reopenedStatus), findsOneWidget);
    expect(find.text(closed), findsNothing);
    expect(find.widgetWithText(AppButton, openMonth), findsNothing);
    expect(
      find.text(
        'Bu oy oʻzgartirish uchun ochilgan. Ishingiz tugagach, yoping.',
      ),
      findsOneWidget,
    );

    // Its records can change now: tap → edit → +1 → Save.
    expect(recordSwipes, findsNWidgets(2));
    await tap(tester, find.widgetWithText(RecordRow, 'Daftar').first);
    expect(find.byType(QuickAddSheet), findsOneWidget);
    await tap(tester, find.byTooltip('Koʻpaytirish'));
    await tap(tester, find.widgetWithText(AppButton, 'Saqlash'));
    final sale = (await loadBook(
      tester,
    )).sales.firstWhere((s) => s.date == d(2026, 11, 25));
    expect(sale.quantity, 3);
    expect(statTiles(tester)['Sotuv'], '45${nb}000${nb}soʻm');

    // The Archive card says it is open.
    await goBack(tester);
    expect(
      find.descendant(
        of: card('Noyabr 2026'),
        matching: find.text(reopenedStatus),
      ),
      findsOneWidget,
    );

    // Close: no confirmation, read-only again.
    await tap(tester, card('Noyabr 2026'));
    await tap(tester, find.text(closeMonth));
    expect(await reopenedMonth(tester), isNull);
    expect(find.text(closed), findsOneWidget);
    expect(find.text(closeMonth), findsNothing);
    expect(recordSwipes, findsNothing);
  });

  testWidgets('reopening a month closes the open one; the dialog says so', (
    tester,
  ) async {
    usePhone(tester);
    await pumpTestApp(
      tester,
      seed: () async {
        await seedMonth();
        // October has no records; reopened, it is still listed.
        await getIt<SettingsRepository>().reopenMonth(YearMonth(2026, 10));
      },
    );
    await openArchive(tester);
    expect(find.byType(MonthCard), findsNWidgets(2));
    expect(
      find.descendant(
        of: card('Oktabr 2026'),
        matching: find.text(reopenedStatus),
      ),
      findsOneWidget,
    );

    await tap(tester, card('Noyabr 2026'));
    await tap(tester, find.widgetWithText(AppButton, openMonth));
    expect(
      find.text(
        'Undan keyingi oylarning raqamlari oʻzgarishi mumkin. '
        'Oktabr 2026 yana yopiladi.',
      ),
      findsOneWidget,
    );
    await tap(tester, dialogButton(openMonth));
    expect(await reopenedMonth(tester), YearMonth(2026, 11));

    // October had no records: closed again, it leaves the Archive.
    await goBack(tester);
    expect(card('Oktabr 2026'), findsNothing);
    expect(find.byType(MonthCard), findsOneWidget);
    expect(
      find.descendant(
        of: card('Noyabr 2026'),
        matching: find.text(reopenedStatus),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the page eases down when the close banner replaces the button', (
    tester,
  ) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedMonth);
    await openArchive(tester);
    await tap(tester, card('Noyabr 2026'));
    double heroTop() => tester.getTopLeft(find.byType(HeroNumber)).dy;
    final before = heroTop();

    final reopening = getIt<SettingsRepository>().reopenMonth(
      YearMonth(2026, 11),
    );
    final tops = <double>[];
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      tops.add(heroTop());
    }
    await drive(tester, () => reopening);
    final after = tops.last;
    expect(after, greaterThan(before));
    // Several in-between positions, each step down, none past the end.
    final between = tops.where((y) => y > before && y < after).toList();
    expect(between.length, greaterThanOrEqualTo(5));
    for (var i = 1; i < tops.length; i++) {
      expect(tops[i], greaterThanOrEqualTo(tops[i - 1]));
    }
  });

  testWidgets('a closed record offers "Open month" from its message', (
    tester,
  ) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedMonth);
    await tap(tester, find.byTooltip('Oldingi oy'));
    await tap(tester, find.widgetWithText(RecordRow, 'Daftar').first);
    expect(
      find.text('Bu oy yopilgan: yozuvlarini oʻzgartirib boʻlmaydi.'),
      findsOneWidget,
    );

    await tap(tester, find.widgetWithText(SnackBarAction, openMonth));
    await tap(tester, dialogButton(openMonth));
    expect(await reopenedMonth(tester), YearMonth(2026, 11));
    // Home shows it reopened, with the close banner.
    expect(find.text(reopenedStatus), findsOneWidget);
    expect(find.text(closeMonth), findsOneWidget);
  });

  testWidgets('lock boundary: open through the 5th, closed on the 6th', (
    tester,
  ) async {
    usePhone(tester);
    final clock = await pumpTestApp(
      tester,
      now: DateTime(2026, 12, 5, 23, 59),
      seed: () async {
        await seedNovember();
        (getIt<Clock>() as TestClock).time = DateTime(2026, 12, 5, 23, 59);
      },
    );
    await tap(tester, find.byTooltip('Oldingi oy'));
    expect(find.text('Noyabr 2026'), findsOneWidget);
    expect(find.text('5 dekabrgacha ochiq'), findsOneWidget);
    expect(find.widgetWithText(AppButton, openMonth), findsNothing);
    expect(recordSwipes, findsNWidgets(2));

    // Midnight passes with the app open: the timer moves Home on.
    clock.time = DateTime(2026, 12, 6, 0, 0, 5);
    await tester.pump(const Duration(minutes: 2));
    await settleApp(tester);
    expect(find.text(closed), findsOneWidget);
    expect(find.text('5 dekabrgacha ochiq'), findsNothing);
    expect(find.widgetWithText(AppButton, openMonth), findsOneWidget);
    expect(recordSwipes, findsNothing);

    // The Archive agrees.
    await openArchive(tester);
    expect(
      find.descendant(of: card('Noyabr 2026'), matching: find.text(closed)),
      findsOneWidget,
    );
  });

  testWidgets('back in the app on a later day: the screens catch up', (
    tester,
  ) async {
    usePhone(tester);
    final clock = await pumpTestApp(
      tester,
      now: DateTime(2026, 12, 5, 18),
      seed: () async {
        await seedNovember();
        (getIt<Clock>() as TestClock).time = DateTime(2026, 12, 5, 18);
      },
    );
    await openArchive(tester);
    expect(find.text('5 dekabrgacha ochiq'), findsOneWidget);

    // The app was in the background for two days (no timers ran there).
    clock.time = DateTime(2026, 12, 7, 9);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settleApp(tester);
    expect(find.text(closed), findsOneWidget);
  });

  testWidgets('Archive and a month fit Russian at 1.3× in dark mode', (
    tester,
  ) async {
    usePhone(tester);
    tester.platformDispatcher
      ..textScaleFactorTestValue = 1.3
      ..platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await pumpTestApp(
      tester,
      language: 'ru',
      seed: () async {
        await seedMonth();
        await getIt<SettingsRepository>().reopenMonth(YearMonth(2026, 10));
      },
    );
    await tester.tap(find.text('Архив').last);
    await settleApp(tester);
    expect(find.text('Ноябрь 2026'), findsOneWidget);
    expect(find.text('Месяц закрыт'), findsOneWidget);
    expect(find.text('Открыт для изменений'), findsOneWidget);

    await tap(tester, card('Ноябрь 2026'));
    expect(find.widgetWithText(AppButton, 'Открыть месяц'), findsOneWidget);
    await goBack(tester);
    await tap(tester, card('Октябрь 2026'));
    expect(find.text('Закрыть месяц'), findsOneWidget);
    expect(find.text('Записи за месяц'), findsOneWidget);
    expect(find.text('В этом месяце записей нет'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a broken month link shows "not found"', (tester) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedMonth);
    await openArchive(tester);
    final context = tester.element(find.byType(ArchiveScreen));
    context.go('/archive/202613');
    await settleApp(tester);
    expect(find.byType(ArchiveMonthScreen), findsOneWidget);
    expect(find.byType(EmptyState), findsOneWidget);
  });
}
