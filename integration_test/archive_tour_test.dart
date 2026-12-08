// Simulator tour of the Archive and the month lock (PLAN.md Phase 7
// verification). Run with tool/sim_tour.sh on a fresh install, which takes a
// simulator screenshot at every `SHOT:` line and records the whole run.
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sotuv_daftari/app/app.dart';
import 'package:sotuv_daftari/app/dev/dev_appearance.dart';
import 'package:sotuv_daftari/app/di.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/format/month_title.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/data/db/app_database.dart' show AppDatabase;
import 'package:sotuv_daftari/data/db/open_database.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/repositories/book_repository.dart';
import 'package:sotuv_daftari/domain/repositories/expense_repository.dart';
import 'package:sotuv_daftari/domain/repositories/product_repository.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';

/// The real time, or a fixed moment: in the past while past months are
/// seeded (their records could not be written once they closed), and around
/// the 5th/6th to show the lock boundary.
final class _TourClock implements Clock {
  DateTime? fixed;

  @override
  DateTime now() => fixed ?? DateTime.now();
}

const longName = 'Daftar A5, 96 varaq, katak, qattiq muqovali';

/// Two months ago and last month: purchases, sales and an expense; this
/// month: a purchase and a sale today.
Future<void> _seed(_TourClock clock) async {
  final today = CalendarDate.fromDateTime(DateTime.now());
  final last = today.yearMonth.previous;
  final before = last.previous;
  CalendarDate day(YearMonth m, int d) => CalendarDate(m.year, m.month, d);
  Money som(int major) => Money.major(major);

  final products = getIt<ProductRepository>();
  final purchases = getIt<PurchaseRepository>();
  final sales = getIt<SaleRepository>();
  final category =
      (await getIt<BookRepository>().loadBook()).expenseCategories.first;

  clock.fixed = DateTime(before.year, before.month, 28, 12);
  final daftar = await products.create(const ProductDraft(name: longName));
  final ruchka = await products.create(const ProductDraft(name: 'Ruchka koʻk'));
  await purchases.add(
    PurchaseDraft(
      productId: daftar.id,
      quantity: 30,
      unitPrice: som(12000),
      date: day(before, 3),
      isOpeningStock: true,
    ),
  );
  await purchases.add(
    PurchaseDraft(
      productId: ruchka.id,
      quantity: 100,
      unitPrice: som(2000),
      date: day(before, 5),
    ),
  );
  await sales.add(
    SaleDraft(
      productId: daftar.id,
      quantity: 8,
      unitPrice: som(18000),
      date: day(before, 14),
    ),
  );
  await sales.add(
    SaleDraft(
      productId: ruchka.id,
      quantity: 30,
      unitPrice: som(3500),
      date: day(before, 20),
    ),
  );
  await getIt<ExpenseRepository>().add(
    ExpenseDraft(
      amount: som(40000),
      categoryId: category.id,
      date: day(before, 28),
    ),
  );

  clock.fixed = DateTime(last.year, last.month, 25, 12);
  await purchases.add(
    PurchaseDraft(
      productId: daftar.id,
      quantity: 10,
      unitPrice: som(12500),
      date: day(last, 4),
    ),
  );
  for (final (id, qty, price, d) in [
    (daftar.id, 5, 18000, 9),
    (ruchka.id, 20, 3500, 15),
    (daftar.id, 3, 18000, 25),
  ]) {
    await sales.add(
      SaleDraft(
        productId: id,
        quantity: qty,
        unitPrice: som(price),
        date: day(last, d),
      ),
    );
  }
  await getIt<ExpenseRepository>().add(
    ExpenseDraft(
      amount: som(25000),
      categoryId: category.id,
      date: day(last, 20),
      note: 'Taksi',
    ),
  );

  clock.fixed = null;
  await sales.add(
    SaleDraft(
      productId: daftar.id,
      quantity: 2,
      unitPrice: som(18000),
      date: today,
    ),
  );
}

void main() {
  // Fully live: real frames, real animations in the recording.
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('archive and month lock tour', (tester) async {
    final clock = _TourClock();
    configureDependencies(clock: clock);
    await getIt<AppDatabase>().ensureOpen();
    runApp(App(clock: clock, setUp: true));

    Future<void> settle([int frames = 8]) async {
      await Future<void>.delayed(Duration(milliseconds: 60 * frames));
      await tester.pump();
    }

    Future<void> shot(String name) async {
      await settle(10);
      debugPrint('SHOT:$name');
      await Future<void>.delayed(const Duration(milliseconds: 1400));
    }

    Future<void> tap(Finder finder, {int frames = 12}) async {
      await tester.ensureVisible(finder.first);
      await settle(3);
      await tester.tap(finder.first);
      await settle(frames);
    }

    Finder page() => find
        .byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        )
        .last;
    Future<void> scroll(double dy) async {
      await tester.drag(page(), Offset(0, dy));
      await settle(10);
    }

    Future<void> back() async {
      await tester.tap(find.byType(BackButton).last);
      await settle(12);
    }

    /// The app comes back to the foreground (screens re-read the date).
    Future<void> resume() async {
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await settle(14);
    }

    Finder card(String title) =>
        find.ancestor(of: find.text(title), matching: find.byType(MonthCard));
    // The platform's own dialog: Cupertino on iOS, Material on Android.
    Finder dialogAction(String label) => find.widgetWithText(
      defaultTargetPlatform == TargetPlatform.iOS
          ? CupertinoDialogAction
          : TextButton,
      label,
    );

    final today = CalendarDate.fromDateTime(DateTime.now());
    final month = today.yearMonth;

    // Empty archive.
    await settle(30);
    final last = formatMonthTitle(month.previous, 'uz');
    final before = formatMonthTitle(month.previous.previous, 'uz');
    await tap(find.text('Arxiv'));
    await shot('01-archive-empty');

    await _seed(clock);
    await settle(20);
    await shot('02-archive');

    // A closed month: the dashboard, read-only, with "Open month".
    await tap(card(last), frames: 16);
    await shot('03-month-closed');
    await scroll(-700);
    await shot('04-month-records');
    await tap(find.byType(RecordRow).first, frames: 14);
    await shot('05-locked-snackbar');
    await scroll(1400);

    // Reopen: the confirmation, then the "close" banner; records edit again.
    await tap(find.widgetWithText(AppButton, 'Oyni ochish'), frames: 16);
    await shot('06-reopen-dialog');
    await tap(dialogAction('Oyni ochish'), frames: 16);
    await shot('07-month-reopened');
    await scroll(-700);
    await tap(find.widgetWithText(RecordRow, longName), frames: 16);
    FocusManager.instance.primaryFocus?.unfocus();
    await shot('08-edit-in-reopened-month');
    Navigator.of(tester.element(find.byType(AppSheet).first)).pop();
    await settle(14);
    await scroll(1400);
    await back();
    await shot('09-archive-reopened');

    // Reopening another month closes the open one; the dialog says so.
    await tap(card(before), frames: 16);
    await tap(find.widgetWithText(AppButton, 'Oyni ochish'), frames: 16);
    await shot('10-reopen-other-dialog');
    await tap(dialogAction('Oyni ochish'), frames: 16);
    await shot('11-other-reopened');
    await tap(find.text('Oyni yopish'), frames: 16);
    await shot('12-closed-again');
    await back();
    await shot('13-archive-all-closed');

    // Home: last month through ‹.
    await tap(find.text('Asosiy'));
    await tap(find.byTooltip('Oldingi oy'), frames: 14);
    await shot('14-home-last-month');

    // The lock boundary with the clock set: the 5th (still open) …
    clock.fixed = DateTime(month.year, month.month, 5, 20);
    await resume();
    await shot('15-home-grace-5th');
    await tap(find.text('Arxiv'));
    await shot('16-archive-grace-5th');
    // … and the 6th (closed).
    clock.fixed = DateTime(month.year, month.month, 6, 0, 0, 5);
    await resume();
    await shot('17-archive-closed-6th');
    clock.fixed = null;
    await resume();

    Future<void> variant(String prefix, DevAppearance appearance) async {
      devAppearance.value = appearance;
      await settle(14);
      final ru = appearance.locale?.languageCode == 'ru';
      final lastTitle = formatMonthTitle(month.previous, ru ? 'ru' : 'uz');
      await shot('$prefix-archive');
      await tap(card(lastTitle), frames: 16);
      await shot('$prefix-month-closed');
      await tap(
        find.widgetWithText(AppButton, ru ? 'Открыть месяц' : 'Oyni ochish'),
        frames: 16,
      );
      await tap(dialogAction(ru ? 'Открыть месяц' : 'Oyni ochish'), frames: 16);
      await shot('$prefix-month-reopened');
      await tap(find.text(ru ? 'Закрыть месяц' : 'Oyni yopish'), frames: 16);
      await back();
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
    expect(tester.takeException(), isNull);
  });
}
