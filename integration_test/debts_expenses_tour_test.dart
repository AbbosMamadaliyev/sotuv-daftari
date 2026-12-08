// Simulator tour of Owed, payments, expenses, returns, stock corrections,
// Settings and debt reminders (PLAN.md Phase 8 verification). Run with
// tool/sim_tour.sh on a fresh install with
// `--dart-define=SOTUV_REMINDERS_SOON=true`: every planned reminder then
// fires within a minute, so a real notification shows during the run. The
// script answers the permission prompt at `TAP_ALERT:` lines.
//
// `--dart-define=SOTUV_TOUR_DENY=true` runs only the reminder part and
// refuses the prompt (the denial path).
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sotuv_daftari/app/app.dart';
import 'package:sotuv_daftari/app/dev/dev_appearance.dart';
import 'package:sotuv_daftari/app/di.dart';
import 'package:sotuv_daftari/app/routes.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/data/db/app_database.dart' show AppDatabase;
import 'package:sotuv_daftari/data/db/open_database.dart';
import 'package:sotuv_daftari/data/platform/reminder_scheduler.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/repositories/book_repository.dart';
import 'package:sotuv_daftari/domain/repositories/expense_repository.dart';
import 'package:sotuv_daftari/domain/repositories/product_repository.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';
import 'package:sotuv_daftari/features/owed/presentation/owed_screen.dart';

const bool _denyOnly = bool.fromEnvironment('SOTUV_TOUR_DENY');

/// The real time, or a moment in the past while last month is seeded.
final class _TourClock implements Clock {
  DateTime? fixed;

  @override
  DateTime now() => fixed ?? DateTime.now();
}

/// Last month: stock. This month: Ali aka owes on two sales (one overdue),
/// Vali paid part, two expenses; today a sale to pick a return from.
Future<void> _seed(_TourClock clock) async {
  final today = CalendarDate.fromDateTime(DateTime.now());
  final month = today.yearMonth;
  final last = month.previous;
  CalendarDate day(YearMonth m, int d) => CalendarDate(m.year, m.month, d);
  CalendarDate thisMonth(int d) => day(month, d < today.day ? d : today.day);
  Money som(int major) => Money.major(major);

  final products = getIt<ProductRepository>();
  final purchases = getIt<PurchaseRepository>();
  final sales = getIt<SaleRepository>();

  clock.fixed = DateTime(last.year, last.month, 25, 12);
  final daftar = await products.create(
    const ProductDraft(name: 'Daftar A5, 96 varaq'),
  );
  final ruchka = await products.create(const ProductDraft(name: 'Ruchka koʻk'));
  await purchases.add(
    PurchaseDraft(
      productId: daftar.id,
      quantity: 30,
      unitPrice: som(12000),
      date: day(last, 10),
      isOpeningStock: true,
    ),
  );
  await purchases.add(
    PurchaseDraft(
      productId: ruchka.id,
      quantity: 50,
      unitPrice: som(2000),
      date: day(last, 12),
    ),
  );
  clock.fixed = null;
  await sales.add(
    SaleDraft(
      productId: daftar.id,
      quantity: 3,
      unitPrice: som(18000),
      date: thisMonth(1),
      paymentStatus: PaymentStatus.owed,
      customerName: 'Ali aka',
      dueDate: thisMonth(3),
    ),
    paidNow: som(10000),
  );
  await sales.add(
    SaleDraft(
      productId: ruchka.id,
      quantity: 10,
      unitPrice: som(3500),
      date: thisMonth(4),
      paymentStatus: PaymentStatus.owed,
      customerName: 'Ali aka',
      dueDate: today.addDays(10),
    ),
  );
  await sales.add(
    SaleDraft(
      productId: daftar.id,
      quantity: 2,
      unitPrice: som(18000),
      date: thisMonth(5),
      paymentStatus: PaymentStatus.owed,
      customerName: 'Vali',
    ),
    paidNow: som(20000),
  );
  final categories =
      (await getIt<BookRepository>().loadBook()).expenseCategories;
  final expenses = getIt<ExpenseRepository>();
  await expenses.add(
    ExpenseDraft(
      amount: som(15000),
      categoryId: categories.first.id,
      date: thisMonth(3),
      note: 'Taksi, bozorga',
    ),
  );
  await expenses.add(
    ExpenseDraft(
      amount: som(40000),
      categoryId: categories[2].id,
      date: thisMonth(5),
    ),
  );
  await sales.add(
    SaleDraft(
      productId: ruchka.id,
      quantity: 4,
      unitPrice: som(3500),
      date: today,
    ),
  );
}

void main() {
  // Fully live: real frames, real keyboard, real animations in the recording.
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('debts, expenses and reminders tour', (tester) async {
    final clock = _TourClock();
    configureDependencies(clock: clock);
    await getIt<AppDatabase>().ensureOpen();
    await _seed(clock);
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

    Future<void> tap(Finder finder, {int frames = 10}) async {
      await tester.ensureVisible(finder.first);
      await settle(3);
      await tester.tap(finder.first);
      await settle(frames);
    }

    Future<void> type(Finder field, String text) async {
      await tester.ensureVisible(field.first);
      await tester.enterText(field.first, text);
      await settle(6);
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

    Finder inSheet(Finder f) =>
        find.descendant(of: find.byType(AppSheet), matching: f);
    Finder row(String title) => find.widgetWithText(RecordRow, title);
    Finder save() => inSheet(find.widgetWithText(AppButton, 'Saqlash'));
    Future<void> back() async {
      await tester.tap(find.byType(BackButton).last);
      await settle(12);
    }

    Future<void> closeSheet() async {
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(6);
      Navigator.of(tester.element(find.byType(AppSheet).first)).pop();
      await settle(14);
    }

    final addButton = find.descendant(
      of: find.byType(AppBottomBar),
      matching: find.bySemanticsLabel(
        RegExp('^(Yozuv qoʻshish|Добавить запись)\$'),
      ),
    );

    /// Back to Home with no sheet or dialog open.
    Future<void> home() async {
      while (find.byType(AppSheet).evaluate().isNotEmpty) {
        await closeSheet();
      }
      GoRouter.of(
        tester.element(find.byType(Scaffold).first),
      ).go(AppRoutes.home);
      await settle(14);
    }

    final today = CalendarDate.fromDateTime(DateTime.now());
    await settle(30);
    // A slow device (an emulator under load) may still be reading the book.
    for (var i = 0; i < 50 && find.byType(StatTile).evaluate().isEmpty; i++) {
      await settle(4);
    }

    /// Quick add: an owed sale to Sardor with a due date in two days —
    /// the first due date asks for notifications.
    Future<void> owedSaleWithDueDate(String answer) async {
      await tap(addButton, frames: 14);
      await tap(find.widgetWithText(AppChip, 'Ruchka koʻk'));
      await type(inSheet(find.byType(MoneyField)), '3500');
      await tap(inSheet(find.text('Koʻproq')));
      await tap(inSheet(find.text('Nasiya')));
      await type(find.widgetWithText(AppTextField, 'Mijoz'), 'Sardor');
      FocusManager.instance.primaryFocus?.unfocus();
      await settle();
      await tap(inSheet(find.text('Toʻlov muddati')), frames: 14);
      final due = today.addDays(2).month == today.month
          ? today.addDays(2)
          : today;
      await tap(
        find.descendant(
          of: find.byType(DatePickerDialog),
          matching: find.text('${due.day}'),
        ),
      );
      await tap(
        find
            .descendant(
              of: find.byType(DatePickerDialog),
              matching: find.byType(TextButton),
            )
            .last,
        frames: 20,
      );
      // The system alert (if the phone hasn't been asked yet) comes up
      // over the app; the script screenshots and answers it.
      final scheduler = getIt<ReminderScheduler>();
      await settle(20);
      if (await scheduler.isPermitted() ||
          find.textContaining('oʻchirilgan').evaluate().isNotEmpty) {
        debugPrint('ALERT:none (already answered on this simulator)');
      } else {
        debugPrint('TAP_ALERT:$answer');
      }
      for (var i = 0; i < 60; i++) {
        await settle(16);
        if (await scheduler.isPermitted() ||
            find.textContaining('oʻchirilgan').evaluate().isNotEmpty) {
          break;
        }
      }
      debugPrint('PERMITTED:${await scheduler.isPermitted()}');
      await shot('due-date-caption');
      await tap(save(), frames: 16);
    }

    if (_denyOnly) {
      await owedSaleWithDueDate('Don’t Allow');
      await tap(find.text('Boshqa'));
      await tap(find.widgetWithText(AppListRow, 'Sozlamalar'));
      await shot('deny-settings');
      expect(tester.takeException(), isNull);
      return;
    }

    // Home: "Owed to me" → Owed.
    await shot('01-home');
    await tap(find.widgetWithText(StatTile, 'Nasiya'), frames: 14);
    await shot('02-owed');
    await tap(find.widgetWithText(CustomerRow, 'Ali aka'), frames: 14);
    await shot('03-customer');
    await tap(find.widgetWithText(AppButton, 'Toʻlovni yozish'), frames: 14);
    await shot('04-lump-sum');
    await type(inSheet(find.byType(MoneyField)), '90000');
    await shot('05-lump-sum-capped');
    await type(inSheet(find.byType(MoneyField)), '30000');
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(6);
    await tap(save(), frames: 16);
    await shot('06-payment-saved');
    await scroll(-600);
    await shot('07-customer-payments');
    await tap(row('Toʻlov'), frames: 14);
    FocusManager.instance.primaryFocus?.unfocus();
    await shot('08-payment-edit');
    await closeSheet();
    await back();
    await back();

    // More → Expenses → add, categories.
    await tap(find.text('Boshqa'));
    await shot('09-more');
    await tap(find.widgetWithText(AppListRow, 'Xarajatlar'), frames: 14);
    await shot('10-expenses');
    await tap(find.byTooltip('Xarajat qoʻshish'), frames: 14);
    await type(inSheet(find.byType(MoneyField)), '25000');
    await tap(inSheet(find.widgetWithText(AppChip, 'Qadoqlash')));
    await shot('11-expense-sheet');
    await tap(save(), frames: 16);
    await shot('12-expense-saved');
    await tap(find.widgetWithText(AppButton, 'Toifalar'), frames: 14);
    await shot('13-categories');
    await tap(find.widgetWithText(AppListRow, 'Ijara'), frames: 14);
    await shot('14-category-edit');
    await closeSheet();
    await back();
    await back();

    // Product → correct stock (recount).
    await tap(find.text('Mahsulotlar'));
    await tap(find.widgetWithText(ProductRow, 'Daftar A5, 96 varaq'));
    await tap(find.widgetWithText(AppButton, 'Qoldiqni tuzatish'), frames: 14);
    await tap(inSheet(find.byTooltip('Kamaytirish')));
    await shot('15-recount');
    await tap(inSheet(find.widgetWithText(AppChip, 'Shikastlangan')));
    await shot('16-write-off');
    await tap(save(), frames: 16);
    await shot('17-adjustment-saved');
    await back();

    // Quick add → links → a return from today's sale.
    await tap(find.text('Asosiy'));
    await tap(addButton, frames: 14);
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(6);
    await tester.ensureVisible(inSheet(find.text('Yana yozish')));
    await settle();
    await shot('18-quick-add-links');
    await tap(inSheet(find.widgetWithText(AppChip, 'Qaytarish')), frames: 16);
    await shot('19-sale-picker');
    await tap(inSheet(row('Ruchka koʻk')), frames: 16);
    await tap(inSheet(find.byTooltip('Koʻpaytirish')));
    await shot('20-return-sheet');
    await tap(save(), frames: 16);
    await shot('21-return-saved');

    // Settings.
    await tap(find.text('Boshqa'));
    await tap(find.widgetWithText(AppListRow, 'Sozlamalar'), frames: 14);
    await shot('22-settings');
    await back();
    await tap(find.text('Asosiy'));

    // Reminders: the first due date asks; then real notifications fire.
    await owedSaleWithDueDate('Allow');
    await home();
    await shot('23-sale-saved');
    // Reminders are planned 20 s apart from the last change: wait for the
    // first one to be delivered, then catch its banner.
    final notifications = FlutterLocalNotificationsPlugin();
    final pending = await notifications.pendingNotificationRequests();
    debugPrint('PENDING:${pending.length}');
    for (var waited = 0; waited <= 150; waited += 1) {
      final delivered = await notifications.getActiveNotifications();
      if (delivered.isNotEmpty) {
        debugPrint('DELIVERED:${delivered.length} after ${waited}s');
        debugPrint('SHOT:24-notification');
        await Future<void>.delayed(const Duration(seconds: 6));
        await shot('25-after-notification');
        break;
      }
      await Future<void>.delayed(const Duration(seconds: 1));
    }

    Future<void> variant(String prefix, DevAppearance appearance) async {
      await home();
      devAppearance.value = appearance;
      await settle(14);
      final ru = appearance.locale?.languageCode == 'ru';
      await tap(find.text(ru ? 'Ещё' : 'Boshqa'));
      await tap(
        find.widgetWithText(AppListRow, ru ? 'Мне должны' : 'Nasiyalar'),
        frames: 14,
      );
      await shot('$prefix-owed');
      await tap(find.byType(CustomerRow).first, frames: 14);
      await shot('$prefix-customer');
      await tap(
        find.widgetWithText(
          AppButton,
          ru ? 'Записать оплату' : 'Toʻlovni yozish',
        ),
        frames: 14,
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await shot('$prefix-lump-sum');
      await closeSheet();
      await back();
      await back();
      await tap(
        find.widgetWithText(AppListRow, ru ? 'Расходы' : 'Xarajatlar'),
        frames: 14,
      );
      await shot('$prefix-expenses');
      await tap(row(ru ? 'Упаковка' : 'Qadoqlash'), frames: 14);
      FocusManager.instance.primaryFocus?.unfocus();
      await shot('$prefix-expense-edit');
      await closeSheet();
      await back();
      await tap(
        find.widgetWithText(AppListRow, ru ? 'Настройки' : 'Sozlamalar'),
        frames: 14,
      );
      await shot('$prefix-settings');
      await back();
      await tap(find.text(ru ? 'Товары' : 'Mahsulotlar'));
      await tap(find.widgetWithText(ProductRow, 'Daftar A5, 96 varaq'));
      await tap(
        find.widgetWithText(
          AppButton,
          ru ? 'Скорректировать остаток' : 'Qoldiqni tuzatish',
        ),
        frames: 14,
      );
      await shot('$prefix-adjustment');
      await closeSheet();
      await back();
      await tap(find.text(ru ? 'Главная' : 'Asosiy'));
      await tap(addButton, frames: 14);
      // A software keyboard (Android) rises after the sheet opens and would
      // cover the chips scrolled into view.
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(10);
      await tap(
        inSheet(find.widgetWithText(AppChip, ru ? 'Возврат' : 'Qaytarish')),
        frames: 16,
      );
      await tap(inSheet(find.byType(RecordRow)), frames: 16);
      await shot('$prefix-return');
      await closeSheet();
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
