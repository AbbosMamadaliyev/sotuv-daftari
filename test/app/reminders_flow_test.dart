import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/app/di.dart';
import 'package:sotuv_daftari/data/platform/reminder_scheduler.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/repositories/product_repository.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';
import 'package:sotuv_daftari/features/owed/presentation/customer_debt_screen.dart';
import 'package:sotuv_daftari/features/settings/presentation/settings_screen.dart';

import '../features/record_flow_utils.dart';
import 'app_test_utils.dart';
import 'fake_reminder_scheduler.dart';

/// "Daftar" in stock; Ali owes 16 000, due 20 December.
Future<void> seedDue() async {
  final daftar = await getIt<ProductRepository>().create(
    const ProductDraft(name: 'Daftar'),
  );
  await getIt<PurchaseRepository>().add(
    PurchaseDraft(
      productId: daftar.id,
      quantity: 10,
      unitPrice: m(10000),
      date: d(2026, 12, 1),
    ),
  );
  await getIt<SaleRepository>().add(
    SaleDraft(
      productId: daftar.id,
      quantity: 1,
      unitPrice: m(16000),
      date: d(2026, 12, 2),
      paymentStatus: PaymentStatus.owed,
      customerName: 'Ali',
      dueDate: d(2026, 12, 20),
    ),
  );
}

Finder get addButton => find.descendant(
  of: find.byType(AppBottomBar),
  matching: find.bySemanticsLabel('Yozuv qoʻshish'),
);

Finder inSheet(Finder finder) =>
    find.descendant(of: find.byType(AppSheet), matching: finder);

Future<void> openSettings(WidgetTester tester) async {
  await tap(tester, find.text('Boshqa'));
  await tap(tester, find.widgetWithText(AppListRow, 'Sozlamalar'));
  expect(find.byType(SettingsScreen), findsOneWidget);
}

Future<void> flipReminders(WidgetTester tester) async {
  await tap(tester, find.widgetWithText(AppSwitchRow, 'Qarz eslatmalari'));
}

/// Quick add: an owed sale of "Daftar" to Vali, due on [day] December.
Future<void> owedSaleWithDueDate(WidgetTester tester, int day) async {
  await tap(tester, addButton);
  await tap(tester, find.widgetWithText(AppChip, 'Daftar'));
  await tester.enterText(find.byType(MoneyField), '15000');
  await settleApp(tester);
  await tap(tester, inSheet(find.text('Koʻproq')));
  await tap(tester, inSheet(find.text('Nasiya')));
  await tester.enterText(
    inSheet(find.widgetWithText(AppTextField, 'Mijoz')),
    'Vali',
  );
  await settleApp(tester);
  await tap(tester, inSheet(find.text('Toʻlov muddati')));
  final dialog = find.byType(DatePickerDialog);
  await tap(tester, find.descendant(of: dialog, matching: find.text('$day')));
  await tap(
    tester,
    find.descendant(of: dialog, matching: find.byType(TextButton)).last,
  );
}

void main() {
  testWidgets('pending reminders follow the book; nothing asked at launch', (
    tester,
  ) async {
    final phone = FakeReminderScheduler(permitted: true);
    await pumpTestApp(tester, seed: seedDue, reminders: phone);
    expect(phone.permissionRequests, 0);
    expect(phone.channelName, 'Qarz eslatmalari');
    expect(phone.pending, [
      ScheduledReminder(
        id: phone.pending.first.id,
        at: DateTime(2026, 12, 19, 9),
        title: 'Ali: toʻlov muddati ertaga',
        body: 'Qarzi 16${nb}000${nb}soʻm. Koʻrish uchun bosing.',
        payload: 'ali',
      ),
      ScheduledReminder(
        id: phone.pending.first.id + 1,
        at: DateTime(2026, 12, 20, 9),
        title: 'Ali: toʻlov muddati bugun',
        body: 'Qarzi 16${nb}000${nb}soʻm. Koʻrish uchun bosing.',
        payload: 'ali',
      ),
    ]);

    // A partial payment changes the amount; paying it all cancels them.
    final sale = (await loadBook(tester)).sales.single;
    final payments = getIt<DebtPaymentRepository>();
    await drive(
      tester,
      () =>
          payments.add(saleId: sale.id, amount: m(6000), date: d(2026, 12, 7)),
    );
    await settleApp(tester);
    expect(phone.pending.map((r) => r.body).toSet(), {
      'Qarzi 10${nb}000${nb}soʻm. Koʻrish uchun bosing.',
    });
    await drive(
      tester,
      () =>
          payments.add(saleId: sale.id, amount: m(10000), date: d(2026, 12, 7)),
    );
    await settleApp(tester);
    expect(phone.pending, isEmpty);
  });

  testWidgets('the first due date asks once; refused → the form says so', (
    tester,
  ) async {
    final phone = FakeReminderScheduler(grantOnRequest: false);
    await pumpTestApp(tester, seed: seedDue, reminders: phone);
    expect(phone.permissionRequests, 0);

    await owedSaleWithDueDate(tester, 24);
    expect(phone.permissionRequests, 1);
    expect(
      find.text('Telefon sozlamalarida bildirishnomalar oʻchirilgan'),
      findsOneWidget,
    );
    // Another due date in the same run doesn't ask again.
    await tap(tester, inSheet(find.text('Toʻlov muddati')));
    final dialog = find.byType(DatePickerDialog);
    await tap(tester, find.descendant(of: dialog, matching: find.text('25')));
    await tap(
      tester,
      find.descendant(of: dialog, matching: find.byType(TextButton)).last,
    );
    expect(phone.permissionRequests, 1);
    await tap(tester, inSheet(find.widgetWithText(AppButton, 'Saqlash')));
    // Saved and planned anyway: the phone just won't show them.
    expect(phone.pending.where((r) => r.payload == 'vali'), hasLength(2));
  });

  testWidgets('granted at the first due date: the caption tells when', (
    tester,
  ) async {
    final prompt = Completer<bool>();
    final phone = FakeReminderScheduler()..prompt = prompt;
    await pumpTestApp(tester, seed: seedDue, reminders: phone);
    await owedSaleWithDueDate(tester, 24);
    expect(phone.permissionRequests, 1);
    // The system prompt is up: nothing is "off" yet.
    expect(
      find.text('Eslatma: bir kun oldin va shu kuni, soat 9:00 atrofida'),
      findsOneWidget,
    );
    expect(
      find.text('Telefon sozlamalarida bildirishnomalar oʻchirilgan'),
      findsNothing,
    );
    final calls = phone.replaceCalls;
    prompt.complete(true);
    await settleApp(tester);
    // Allowed now: the reminders go to the phone again.
    expect(phone.replaceCalls, greaterThan(calls));
    expect(
      find.text('Eslatma: bir kun oldin va shu kuni, soat 9:00 atrofida'),
      findsOneWidget,
    );
  });

  testWidgets('refused in an earlier run: Settings says so at once; '
      'allowed in the phone settings → gone on return', (tester) async {
    final phone = FakeReminderScheduler(asked: true);
    await pumpTestApp(tester, seed: seedDue, reminders: phone);
    await openSettings(tester);
    expect(find.text('Sozlamalarni ochish'), findsOneWidget);

    phone.permitted = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settleApp(tester);
    expect(find.text('Sozlamalarni ochish'), findsNothing);
    expect(phone.permissionRequests, 0);
  });

  testWidgets('Settings: off clears every reminder; on asks when needed', (
    tester,
  ) async {
    final phone = FakeReminderScheduler(grantOnRequest: false);
    await pumpTestApp(tester, seed: seedDue, reminders: phone);
    expect(phone.pending, hasLength(2));
    await openSettings(tester);
    // Never asked on this phone: nothing is "off" yet.
    expect(find.text('Sozlamalarni ochish'), findsNothing);

    await flipReminders(tester);
    expect(phone.pending, isEmpty);
    expect(
      (await drive(
        tester,
        () => getIt<SettingsRepository>().load(),
      )).remindersEnabled,
      isFalse,
    );
    expect(phone.permissionRequests, 0);

    // On again: asks; refused → a banner leads to the phone's settings.
    await flipReminders(tester);
    expect(phone.permissionRequests, 1);
    expect(phone.pending, hasLength(2));
    expect(
      find.text(
        'Telefon sozlamalarida bu ilova bildirishnomalari oʻchirilgan — '
        'eslatmalar chiqmaydi.',
      ),
      findsOneWidget,
    );
    await tap(tester, find.text('Sozlamalarni ochish'));
    expect(phone.settingsOpened, 1);

    // Off hides the banner; on asks again and, allowed now, it's gone.
    await flipReminders(tester);
    expect(find.text('Sozlamalarni ochish'), findsNothing);
    phone.grantOnRequest = true;
    await flipReminders(tester);
    expect(phone.permissionRequests, 2);
    expect(phone.pending, hasLength(2));
    expect(find.text('Sozlamalarni ochish'), findsNothing);
  });

  testWidgets('a tapped reminder opens the customer', (tester) async {
    final phone = FakeReminderScheduler(permitted: true);
    await pumpTestApp(tester, seed: seedDue, reminders: phone);
    phone.tap('ali');
    await settleApp(tester);
    expect(find.byType(CustomerDebtScreen), findsOneWidget);
    expect(statTiles(tester), {'Qarzi': '16${nb}000${nb}soʻm'});
  });

  testWidgets('a reminder that launched the app opens the customer', (
    tester,
  ) async {
    final phone = FakeReminderScheduler(permitted: true)..launchedWith = 'ali';
    await pumpTestApp(tester, seed: seedDue, reminders: phone);
    expect(find.byType(CustomerDebtScreen), findsOneWidget);
  });
}
