import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/app/di.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';
import 'package:sotuv_daftari/features/settings/presentation/settings_screen.dart';

import '../../app/app_test_utils.dart';
import '../../app/fake_reminder_scheduler.dart';
import '../../app/reminders_flow_test.dart' show seedDue;
import '../record_flow_utils.dart';

Finder inSheet(Finder finder) =>
    find.descendant(of: find.byType(AppSheet), matching: finder);

String? rowValue(WidgetTester tester, String label) =>
    tester.widget<AppListRow>(find.widgetWithText(AppListRow, label)).value;

/// The options of the open language sheet: (name, selected).
List<(String, bool)> options(WidgetTester tester) => [
  for (final row in tester.widgetList<AppChoiceRow>(
    inSheet(find.byType(AppChoiceRow)),
  ))
    (row.label, row.selected),
];

Future<String?> storedLanguage(WidgetTester tester) => drive(
  tester,
  () async => (await getIt<SettingsRepository>().load()).languageCode,
);

void main() {
  testWidgets('Settings switches the language at once, on the same screen', (
    tester,
  ) async {
    usePhone(tester);
    final phone = FakeReminderScheduler(permitted: true);
    // A Russian phone still starts in Uzbek.
    await pumpTestApp(
      tester,
      deviceLocales: const [Locale('ru', 'RU')],
      seed: seedDue,
      reminders: phone,
    );
    await tap(tester, find.text('Boshqa'));
    await tap(tester, find.widgetWithText(AppListRow, 'Sozlamalar'));
    expect(rowValue(tester, 'Til'), 'Oʻzbekcha');
    expect(phone.pending.first.title, 'Ali: toʻlov muddati ertaga');

    await tap(tester, find.widgetWithText(AppListRow, 'Til'));
    // Each language in its own words, the current one checked.
    expect(options(tester), [('Oʻzbekcha', true), ('Русский', false)]);
    await tap(tester, inSheet(find.text('Русский')));

    expect(find.byType(AppSheet), findsNothing);
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('Настройки'), findsOneWidget);
    expect(rowValue(tester, 'Язык'), 'Русский');
    expect(await storedLanguage(tester), 'ru');
    // Reminders already waiting on the phone are rewritten too.
    expect(phone.pending.map((r) => r.title), [
      'Ali: срок оплаты завтра',
      'Ali: срок оплаты сегодня',
    ]);

    // Back on Home, everything speaks Russian.
    await tap(tester, find.text('Главная'));
    expect(find.text('Декабрь 2026'), findsOneWidget);

    await tap(tester, find.text('Ещё'));
    await tap(tester, find.widgetWithText(AppListRow, 'Язык'));
    expect(options(tester), [('Oʻzbekcha', false), ('Русский', true)]);
    await tap(tester, inSheet(find.text('Oʻzbekcha')));
    expect(rowValue(tester, 'Til'), 'Oʻzbekcha');
    expect(await storedLanguage(tester), 'uz');
  });

  testWidgets('closing the sheet or picking the same language changes '
      'nothing', (tester) async {
    usePhone(tester);
    await pumpTestApp(tester);
    await tap(tester, find.text('Boshqa'));
    await tap(tester, find.widgetWithText(AppListRow, 'Sozlamalar'));

    await tap(tester, find.widgetWithText(AppListRow, 'Til'));
    await tap(tester, inSheet(find.text('Oʻzbekcha')));
    expect(find.byType(AppSheet), findsNothing);
    // Still the default: nothing was written.
    expect(await storedLanguage(tester), isNull);

    await tap(tester, find.widgetWithText(AppListRow, 'Til'));
    await tester.tapAt(const Offset(200, 100));
    await settleApp(tester);
    expect(find.byType(AppSheet), findsNothing);
    expect(await storedLanguage(tester), isNull);
  });
}
