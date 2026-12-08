import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/features/export/presentation/export_screen.dart';

import '../../app/app_test_utils.dart';
import '../../app/fake_device_files.dart';
import '../record_flow_utils.dart';

Future<void> openExport(WidgetTester tester, {String more = 'Boshqa'}) async {
  await tap(tester, find.text(more));
  await tap(tester, find.byIcon(AppIcons.csv));
  expect(find.byType(ExportScreen), findsOneWidget);
}

String? rowValue(WidgetTester tester, String label) =>
    tester.widget<AppListRow>(find.widgetWithText(AppListRow, label)).value;

/// "−3 500 soʻm" → -3500: a money tile (whole so'm).
int shownSom(String shown) => int.parse(
  shown.replaceAll(nb, '').replaceAll('soʻm', '').replaceAll('−', '-').trim(),
);

/// "100384,61" → 100385: the CSV keeps the tiyins; the app shows whole
/// so'm, rounded half away from zero.
int csvSom(String field) {
  final [whole, ...fraction] = field.split(',');
  final minor =
      int.parse(whole) * 100 +
      (fraction.isEmpty ? 0 : int.parse(fraction.single)) *
          (whole.startsWith('-') ? -1 : 1);
  return minor.sign * ((minor.abs() + 50) ~/ 100);
}

void main() {
  testWidgets('a month goes out as an Excel CSV with the same numbers as '
      'Home', (tester) async {
    usePhone(tester);
    final files = FakeDeviceFiles();
    await pumpTestApp(tester, seed: seedMonth, files: files);
    final home = statTiles(tester);

    await openExport(tester);
    final rows = [
      for (final row in tester.widgetList<AppListRow>(find.byType(AppListRow)))
        (row.label, row.value),
    ];
    // Newest month first.
    expect(rows.map((r) => r.$1), ['Dekabr 2026', 'Noyabr 2026']);
    expect(rows.last.$2, '2 ta yozuv');

    await tap(tester, find.widgetWithText(AppListRow, 'Dekabr 2026'));
    final file = files.shared.single;
    expect(file.fileName, 'sotuv-daftari-2026-12.csv');
    expect(file.mimeType, 'text/csv');
    expect(file.title, 'Sotuv daftari — Dekabr 2026');
    // A UTF-8 BOM, so Excel reads the Cyrillic and ʻ right.
    expect(file.bytes.take(3), [0xEF, 0xBB, 0xBF]);
    final csv = utf8.decode(file.bytes); // drops the BOM
    expect(csv, startsWith('Sotuv daftari — Dekabr 2026 (soʻm)\r\n'));

    final lines = csv.split('\r\n');
    String number(String label) =>
        lines.firstWhere((l) => l.startsWith('$label;')).split(';')[1];
    for (final label in ['Sotuv', 'Olindi', 'Qoldiq', 'Xarajat', 'Sof foyda']) {
      expect(csvSom(number(label)), shownSom(home[label]!), reason: label);
    }
    final header = lines.indexWhere((l) => l.startsWith('Sana;Turi;'));
    expect(lines[header - 1], isEmpty);
    // One row per record (the last line ends with CRLF).
    final records = lines.sublist(header + 1, lines.length - 1);
    expect('${records.length} ta yozuv', rows.first.$2);
    expect(records.first, startsWith('01.12.2026;'));
    expect(records.last, startsWith('07.12.2026;'));
  });

  testWidgets('the CSV speaks the app language (ru)', (tester) async {
    usePhone(tester);
    final files = FakeDeviceFiles();
    await pumpTestApp(
      tester,
      deviceLocales: const [Locale('ru')],
      seed: seedMonth,
      files: files,
    );
    await openExport(tester, more: 'Ещё');
    await tap(tester, find.widgetWithText(AppListRow, 'Ноябрь 2026'));
    final csv = utf8.decode(files.shared.single.bytes);
    expect(files.shared.single.fileName, 'sotuv-daftari-2026-11.csv');
    // The symbol is the one set in Settings, as everywhere in the app.
    expect(csv, startsWith('Sotuv daftari — Ноябрь 2026 (soʻm)\r\n'));
    expect(csv, contains('\r\nДата;'));
  });

  testWidgets('a failed share says so', (tester) async {
    usePhone(tester);
    final files = FakeDeviceFiles()..shareFails = true;
    await pumpTestApp(tester, seed: seedMonth, files: files);
    await openExport(tester);
    await tap(tester, find.widgetWithText(AppListRow, 'Dekabr 2026'));
    expect(
      find.text('Fayl tayyorlanmadi. Qaytadan urinib koʻring.'),
      findsOneWidget,
    );
  });

  testWidgets('an empty book has nothing to export', (tester) async {
    usePhone(tester);
    await pumpTestApp(tester);
    await openExport(tester);
    expect(find.text('Hali eksport qilinadigan narsa yoʻq'), findsOneWidget);
    expect(find.byType(AppListRow), findsNothing);
  });
}
