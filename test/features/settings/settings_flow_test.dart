import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/features/expenses/presentation/categories_screen.dart';
import 'package:sotuv_daftari/features/settings/presentation/about_screen.dart';
import 'package:sotuv_daftari/features/settings/presentation/privacy_screen.dart';
import 'package:sotuv_daftari/features/settings/presentation/settings_screen.dart';

import '../../app/app_test_utils.dart';
import '../backup/backup_flow_test.dart' show settingsOf;
import '../record_flow_utils.dart';
import 'language_flow_test.dart' show inSheet, rowValue;

Future<void> openSettings(WidgetTester tester, {String more = 'Boshqa'}) async {
  await tap(tester, find.text(more));
  await tap(
    tester,
    find.widgetWithText(AppListRow, more == 'Ещё' ? 'Настройки' : 'Sozlamalar'),
  );
  expect(find.byType(SettingsScreen), findsOneWidget);
}

void main() {
  testWidgets('Settings lists every setting in one place', (tester) async {
    usePhone(tester);
    await pumpTestApp(tester);
    await openSettings(tester);
    expect(
      [
        for (final row in tester.widgetList<AppListRow>(
          find.byType(AppListRow),
        ))
          row.label,
      ],
      [
        'Til',
        'Valyuta',
        'Zaxira nusxa',
        'Xarajat toifalari',
        'Ilova haqida',
        'Maxfiylik siyosati',
      ],
    );
    expect(find.text('Qarz eslatmalari'), findsOneWidget);
    expect(rowValue(tester, 'Valyuta'), 'Oʻzbek soʻmi');
  });

  testWidgets('the currency changes only the sign, after a warning', (
    tester,
  ) async {
    usePhone(tester);
    await pumpTestApp(tester, seed: seedMonth);
    expect(statTiles(tester)['Sotuv'], endsWith('soʻm'));
    final before = statTiles(tester)['Sotuv']!.replaceAll(RegExp(r'\D'), '');

    await openSettings(tester);
    await tap(tester, find.widgetWithText(AppListRow, 'Valyuta'));
    expect(
      inSheet(find.textContaining('hech narsa konvertatsiya qilinmaydi')),
      findsOneWidget,
    );
    final rows = tester
        .widgetList<AppChoiceRow>(inSheet(find.byType(AppChoiceRow)))
        .toList();
    expect(rows, hasLength(8));
    expect(
      (rows.first.label, rows.first.value, rows.first.selected),
      ('Oʻzbek soʻmi', 'soʻm', true),
    );
    await tap(tester, inSheet(find.text('AQSh dollari')));

    expect(find.byType(AppSheet), findsNothing);
    expect(rowValue(tester, 'Valyuta'), 'AQSh dollari');
    final settings = await settingsOf(tester);
    expect((settings.currencyCode, settings.currencySymbol), ('USD', r'$'));

    // Home shows the same number with the new sign — nothing converted.
    await tap(tester, find.text('Asosiy'));
    final sales = statTiles(tester)['Sotuv']!;
    expect(sales, contains(r'$'));
    expect(sales, isNot(contains('soʻm')));
    expect(sales.replaceAll(RegExp(r'\D'), ''), '${before}00');
  });

  testWidgets('picking the current currency or closing the sheet writes '
      'nothing', (tester) async {
    usePhone(tester);
    await pumpTestApp(tester);
    await openSettings(tester);
    await tap(tester, find.widgetWithText(AppListRow, 'Valyuta'));
    await tap(tester, inSheet(find.text('Oʻzbek soʻmi')));
    expect(find.byType(AppSheet), findsNothing);
    await tap(tester, find.widgetWithText(AppListRow, 'Valyuta'));
    await tester.tapAt(const Offset(10, 10));
    await settleApp(tester);
    expect(find.byType(AppSheet), findsNothing);
    final settings = await settingsOf(tester);
    expect((settings.currencyCode, settings.currencySymbol), ('UZS', 'soʻm'));
  });

  testWidgets('in Russian the sign is written in Russian', (tester) async {
    usePhone(tester);
    await pumpTestApp(tester, language: 'ru', seed: seedMonth);
    expect(statTiles(tester)['Продажи'], endsWith('сум'));
    await openSettings(tester, more: 'Ещё');
    expect(rowValue(tester, 'Валюта'), 'Узбекский сум');
  });

  testWidgets('expense categories, about and the privacy policy open from '
      'Settings', (tester) async {
    usePhone(tester);
    await pumpTestApp(tester);
    await openSettings(tester);

    await tap(tester, find.widgetWithText(AppListRow, 'Xarajat toifalari'));
    expect(find.byType(ExpenseCategoriesScreen), findsOneWidget);
    await tap(tester, find.byType(BackButton));
    expect(find.byType(SettingsScreen), findsOneWidget);

    await tap(tester, find.widgetWithText(AppListRow, 'Ilova haqida'));
    expect(find.byType(AboutScreen), findsOneWidget);
    expect(find.text('Versiya 1.0.0 (1)'), findsOneWidget);
    expect(
      find.textContaining('Hisob, internet va reklama yoʻq'),
      findsOneWidget,
    );
    await tap(tester, find.widgetWithText(AppListRow, 'Litsenziyalar'));
    expect(find.byType(LicensePage), findsOneWidget);
    await tap(tester, find.byType(BackButton));
    await tap(tester, find.byType(BackButton));

    await tap(tester, find.widgetWithText(AppListRow, 'Maxfiylik siyosati'));
    expect(find.byType(PrivacyScreen), findsOneWidget);
    for (final heading in [
      'Ilova nimani saqlaydi',
      'Ilova nima qilmaydi',
      'Zaxira nusxalar',
      'Eslatmalar',
      'Maʼlumotlarni oʻchirish',
    ]) {
      await reveal(tester, find.text(heading));
      expect(find.text(heading), findsOneWidget);
    }
  });

  test('versions read the way people do', () {
    expect(displayVersion('1.0.0+1'), '1.0.0 (1)');
    expect(displayVersion('1.2.3'), '1.2.3');
  });
}
