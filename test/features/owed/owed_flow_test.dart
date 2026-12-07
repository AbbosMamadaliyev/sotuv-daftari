import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/app/di.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/repositories/book_repository.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';
import 'package:sotuv_daftari/features/owed/presentation/customer_debt_screen.dart';
import 'package:sotuv_daftari/features/owed/presentation/owed_screen.dart';

import '../../app/app_test_utils.dart';
import '../record_flow_utils.dart';

/// [seedMonth] (Ali owes 12 000 on a sale of 2 December) plus Vali, who
/// was to pay 15 000 yesterday, and a second sale to Ali due 20 December.
Future<void> seedOwed() async {
  await seedMonth();
  final daftar = (await getIt<BookRepository>().loadBook()).products.firstWhere(
    (p) => p.name == 'Daftar',
  );
  final sales = getIt<SaleRepository>();
  await sales.add(
    SaleDraft(
      productId: daftar.id,
      quantity: 1,
      unitPrice: m(15000),
      date: d(2026, 12, 6),
      paymentStatus: PaymentStatus.owed,
      customerName: 'Vali',
      dueDate: d(2026, 12, 6),
    ),
  );
  await sales.add(
    SaleDraft(
      productId: daftar.id,
      quantity: 1,
      unitPrice: m(16000),
      date: d(2026, 12, 6),
      paymentStatus: PaymentStatus.owed,
      customerName: 'ali',
      dueDate: d(2026, 12, 20),
    ),
  );
}

Finder inSheet(Finder finder) =>
    find.descendant(of: find.byType(AppSheet), matching: finder);

Finder customerRow(String name) => find.widgetWithText(CustomerRow, name);

void main() {
  testWidgets('Home → Owed: totals, overdue first, a customer page', (
    tester,
  ) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedOwed);
    await tap(tester, find.widgetWithText(StatTile, 'Nasiya'));
    expect(find.byType(OwedScreen), findsOneWidget);
    expect(statTiles(tester), {
      'Nasiya': '43${nb}000${nb}soʻm',
      'Muddati oʻtgan': '15${nb}000${nb}soʻm',
    });
    final names = [
      for (final row in tester.widgetList<CustomerRow>(
        find.byType(CustomerRow),
      ))
        row.customer.name,
    ];
    expect(names, ['Vali', 'ali']);
    final vali = tester.widget<RecordRow>(
      find.descendant(
        of: customerRow('Vali'),
        matching: find.byType(RecordRow),
      ),
    );
    expect(vali.warning, 'Muddati oʻtdi: Kecha');
    expect(vali.subtitle, '6 dekabrdan beri');
    final ali = tester.widget<RecordRow>(
      find.descendant(of: customerRow('ali'), matching: find.byType(RecordRow)),
    );
    expect(ali.subtitle, '2 dekabrdan beri · Muddat: 20 dekabr');
    expect(ali.amount, '28${nb}000${nb}soʻm');

    await tap(tester, customerRow('ali'));
    expect(find.byType(CustomerDebtScreen), findsOneWidget);
    expect(statTiles(tester), {'Qarzi': '28${nb}000${nb}soʻm'});
    expect(recordTitles(tester), ['Daftar', 'Daftar', 'Toʻlov']);
  });

  testWidgets('record payment: spread oldest first, Undo takes it back', (
    tester,
  ) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedOwed);
    await tap(tester, find.widgetWithText(StatTile, 'Nasiya'));
    await tap(tester, customerRow('ali'));
    await tap(tester, find.widgetWithText(AppButton, 'Toʻlovni yozish'));
    expect(find.text('Toʻlov: ali'), findsOneWidget);
    // Prefilled with everything owed; a larger amount is capped.
    expect(find.widgetWithText(MoneyField, '28${nb}000'), findsOneWidget);
    await tester.enterText(find.byType(MoneyField), '30000');
    await settleApp(tester);
    expect(
      find.text('Bu qarzdan koʻp. 28${nb}000${nb}soʻm yoziladi.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(MoneyField), '15000');
    await settleApp(tester);
    await tap(tester, inSheet(find.widgetWithText(AppButton, 'Saqlash')));

    expect(find.text('Saqlandi: ali · 15${nb}000${nb}soʻm'), findsOneWidget);
    expect(statTiles(tester), {'Qarzi': '13${nb}000${nb}soʻm'});
    final payments = (await loadBook(tester)).payments;
    // 12 000 closes the 2 December sale, 3 000 goes to the newer one.
    expect(payments.map((p) => p.amount).toList()..sort(), [
      m(3000),
      m(12000),
      m(20000),
    ]);

    await tap(tester, find.text('Bekor qilish'));
    expect((await loadBook(tester)).payments, hasLength(1));
    expect(statTiles(tester), {'Qarzi': '28${nb}000${nb}soʻm'});
  });

  testWidgets('pay one sale in full: the customer is paid up', (tester) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedOwed);
    await tap(tester, find.widgetWithText(StatTile, 'Nasiya'));
    await tap(tester, customerRow('Vali'));
    expect(find.text('Muddati oʻtdi: Kecha'), findsWidgets);
    await tap(tester, find.widgetWithText(RecordRow, 'Daftar'));
    expect(find.text('Toʻlov: Vali'), findsOneWidget);
    expect(find.widgetWithText(MoneyField, '15${nb}000'), findsOneWidget);
    await tester.enterText(find.byType(MoneyField), '16000');
    await settleApp(tester);
    await tap(tester, inSheet(find.widgetWithText(AppButton, 'Saqlash')));
    expect(find.text('Qarzdan koʻp (15${nb}000${nb}soʻm)'), findsOneWidget);
    await tester.enterText(find.byType(MoneyField), '15000');
    await settleApp(tester);
    await tap(tester, inSheet(find.widgetWithText(AppButton, 'Saqlash')));

    expect(find.text('Hammasi toʻlangan'), findsOneWidget);
    expect(recordTitles(tester), ['Toʻlov']);

    // Back on Owed, Vali is gone.
    await tester.tap(find.byType(BackButton));
    await settleApp(tester);
    expect(customerRow('Vali'), findsNothing);
    expect(statTiles(tester), {'Nasiya': '28${nb}000${nb}soʻm'});
  });

  testWidgets('a payment opens from the customer page: edit, delete, Undo', (
    tester,
  ) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedOwed);
    await tap(tester, find.widgetWithText(StatTile, 'Nasiya'));
    await tap(tester, customerRow('ali'));
    await tap(tester, find.widgetWithText(RecordRow, 'Toʻlov'));
    expect(find.text('Toʻlovni tahrirlash'), findsOneWidget);
    expect(find.text('Bu toʻlovsiz qarz'), findsOneWidget);
    expect(find.widgetWithText(MoneyField, '20${nb}000'), findsOneWidget);
    await tester.enterText(find.byType(MoneyField), '25000');
    await settleApp(tester);
    await tap(tester, inSheet(find.widgetWithText(AppButton, 'Saqlash')));
    expect(find.text('Oʻzgarishlar saqlandi'), findsOneWidget);
    expect((await loadBook(tester)).payments.single.amount, m(25000));
    expect(statTiles(tester), {'Qarzi': '23${nb}000${nb}soʻm'});

    await tap(tester, find.widgetWithText(RecordRow, 'Toʻlov'));
    await tap(tester, inSheet(find.widgetWithText(AppButton, 'Oʻchirish')));
    expect((await loadBook(tester)).payments, isEmpty);
    expect(statTiles(tester), {'Qarzi': '48${nb}000${nb}soʻm'});
    await tap(tester, find.text('Bekor qilish'));
    expect((await loadBook(tester)).payments.single.amount, m(25000));
  });

  for (final (locale, more, owed, since) in [
    (const Locale('uz'), 'Boshqa', 'Nasiyalar', 'Bugundan beri'),
    (const Locale('ru'), 'Ещё', 'Мне должны', 'Долг с сегодняшнего дня'),
  ]) {
    testWidgets('a debt from today: "$since"', (tester) async {
      await pumpTestApp(
        tester,
        deviceLocales: [locale],
        seed: () async {
          await seedMonth();
          final daftar = (await getIt<BookRepository>().loadBook()).products
              .firstWhere((p) => p.name == 'Daftar');
          await getIt<SaleRepository>().add(
            SaleDraft(
              productId: daftar.id,
              quantity: 1,
              unitPrice: m(15000),
              date: d(2026, 12, 7),
              paymentStatus: PaymentStatus.owed,
              customerName: 'Sardor',
            ),
          );
        },
      );
      await tap(tester, find.text(more));
      await tap(tester, find.widgetWithText(AppListRow, owed));
      final sardor = tester.widget<RecordRow>(
        find.descendant(
          of: customerRow('Sardor'),
          matching: find.byType(RecordRow),
        ),
      );
      expect(sardor.subtitle, since);
    });
  }

  testWidgets('More → Owed; empty when nobody owes', (tester) async {
    await pumpTestApp(tester);
    await tap(tester, find.text('Boshqa'));
    await tap(tester, find.widgetWithText(AppListRow, 'Nasiyalar'));
    expect(find.text('Hech kim qarzdor emas'), findsOneWidget);
  });
}
