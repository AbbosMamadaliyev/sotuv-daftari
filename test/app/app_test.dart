import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/app/di.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/repositories/product_repository.dart';
import 'package:sotuv_daftari/features/archive/presentation/archive_screen.dart';
import 'package:sotuv_daftari/features/products/presentation/product_detail_screen.dart';
import 'package:sotuv_daftari/features/records/presentation/history_screen.dart';

import 'app_test_utils.dart';

void main() {
  testWidgets('opens on Home with the current month in Uzbek', (tester) async {
    await pumpTestApp(tester);
    expect(find.text('Dekabr 2026'), findsOneWidget);
    expect(find.text('Foyda'), findsOneWidget);
    // The shell: four tabs and the centre "+".
    expect(find.text('Asosiy'), findsOneWidget);
    expect(find.text('Mahsulotlar'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppBottomBar),
        matching: find.bySemanticsLabel('Yozuv qoʻshish'),
      ),
      findsOneWidget,
    );
    // An empty notebook says how to start.
    expect(find.text('Daftaringiz boʻsh'), findsOneWidget);
  });

  testWidgets('speaks Uzbek on a Russian phone until Settings says otherwise', (
    tester,
  ) async {
    await pumpTestApp(tester, deviceLocales: const [Locale('ru', 'RU')]);
    expect(find.text('Dekabr 2026'), findsOneWidget);
    expect(find.text('Foyda'), findsOneWidget);
  });

  testWidgets('opens in the language chosen in Settings', (tester) async {
    await pumpTestApp(tester, language: 'ru');
    expect(find.text('Декабрь 2026'), findsOneWidget);
    expect(find.text('Прибыль'), findsOneWidget);
  });

  testWidgets('tabs keep their own stacks; tapping the open tab goes back', (
    tester,
  ) async {
    await pumpTestApp(
      tester,
      seed: () =>
          getIt<ProductRepository>().create(const ProductDraft(name: 'Daftar')),
    );
    await tester.tap(find.text('Mahsulotlar'));
    await settleApp(tester);
    await tester.tap(find.widgetWithText(ProductRow, 'Daftar'));
    await settleApp(tester);
    expect(find.byType(ProductDetailScreen), findsOneWidget);

    // Archive: no past months yet; More opens History.
    await tester.tap(find.text('Arxiv'));
    await settleApp(tester);
    expect(find.byType(ArchiveScreen), findsOneWidget);
    expect(find.text('Oʻtgan oylar hali yoʻq'), findsOneWidget);
    await tester.tap(find.text('Boshqa'));
    await settleApp(tester);
    await tester.tap(find.widgetWithText(AppListRow, 'Tarix'));
    await settleApp(tester);
    expect(find.byType(HistoryScreen), findsOneWidget);

    // Products kept its detail page…
    await tester.tap(find.text('Mahsulotlar').last);
    await settleApp(tester);
    expect(find.byType(ProductDetailScreen), findsOneWidget);
    // …and a second tap goes back to the list.
    await tester.tap(find.text('Mahsulotlar').last);
    await settleApp(tester);
    expect(find.byType(ProductDetailScreen), findsNothing);
    expect(find.widgetWithText(ProductRow, 'Daftar'), findsOneWidget);
    // More kept History.
    await tester.tap(find.text('Boshqa'));
    await settleApp(tester);
    expect(find.byType(HistoryScreen), findsOneWidget);
  });
}
