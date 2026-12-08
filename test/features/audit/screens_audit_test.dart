// Phase 10.3: every screen, empty and full of long text, in both languages,
// on small phones with large text. A layout that overflows fails the test
// (Flutter reports it as an error); empty screens must explain themselves.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/app/routes.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/text/name_key.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';

import '../../app/app_test_utils.dart';
import '../record_flow_utils.dart';
import 'audit_utils.dart';

void main() {
  for (final language in ['uz', 'ru']) {
    for (final screen in screens) {
      final name =
          '$language ${screen.size.width.toInt()}×'
          '${screen.size.height.toInt()} ${screen.textScale}×';

      testWidgets('$name: first launch fits', (tester) async {
        useScreen(tester, screen);
        await pumpTestApp(tester, setUp: false, language: language);
        for (final location in [
          AppRoutes.welcome,
          AppRoutes.welcomeCurrency,
          AppRoutes.welcomeProduct,
        ]) {
          await visit(tester, location);
        }
      });

      testWidgets('$name: an empty book — every screen fits and says what '
          'to do', (tester) async {
        useScreen(tester, screen);
        await pumpTestApp(tester, language: language);
        for (final location in tabRoutes) {
          await visit(tester, location);
        }
        // The empty lists each have their own empty state.
        for (final location in [
          AppRoutes.home,
          AppRoutes.products,
          AppRoutes.archive,
          AppRoutes.moreHistory,
          AppRoutes.moreExpenses,
          AppRoutes.moreOwed,
          AppRoutes.moreExport,
        ]) {
          await visit(tester, location);
          expect(
            find.byType(EmptyState),
            findsOneWidget,
            reason: '$location has no empty state',
          );
        }
      });

      testWidgets('$name: long names and big numbers fit everywhere', (
        tester,
      ) async {
        useScreen(tester, screen);
        await pumpTestApp(tester, language: language, seed: seedLong);
        final book = await loadBook(tester);
        final product = book.products.first;
        // The pages are really laid out with the long texts.
        await visit(tester, AppRoutes.product(product.id), scroll: false);
        expect(find.textContaining('Футболка хлопковая'), findsWidgets);
        await visit(
          tester,
          AppRoutes.owedCustomer(nameKey(longCustomer)),
          scroll: false,
        );
        expect(find.textContaining('Abdurahmonov Abdulaziz'), findsWidgets);

        for (final location in [
          ...tabRoutes,
          AppRoutes.product(product.id),
          AppRoutes.product(book.products.last.id),
          AppRoutes.archiveMonth(YearMonth(2026, 11)),
          AppRoutes.owedCustomer(nameKey(longCustomer)),
          AppRoutes.history(needsReview: true),
        ]) {
          await visit(tester, location);
        }
        // Sheets: quick add, a record opened for editing, the product form,
        // the language and currency choices.
        final ru = language == 'ru';
        await visit(tester, AppRoutes.home);
        await tester.tap(
          find.bySemanticsLabel(ru ? 'Добавить запись' : 'Yozuv qoʻshish'),
        );
        await settleApp(tester);
        expect(find.byType(AppSheet), findsOneWidget);
        await closeSheet(tester);

        // The newest record (December: open, so it opens for editing).
        await visit(tester, AppRoutes.moreHistory, scroll: false);
        await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
        await settleApp(tester);
        await tap(tester, find.byType(RecordRow).first);
        expect(find.byType(AppSheet), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(AppSheet),
            matching: find.textContaining('Суперводонепроницаемый'),
          ),
          findsWidgets,
        );
        await closeSheet(tester);

        await visit(tester, AppRoutes.product(product.id), scroll: false);
        await tester.tap(find.byTooltip(ru ? 'Изменить' : 'Tahrirlash'));
        await settleApp(tester);
        await closeSheet(tester);

        await visit(tester, AppRoutes.moreSettings, scroll: false);
        for (final row in ru ? ['Язык', 'Валюта'] : ['Til', 'Valyuta']) {
          await tap(tester, find.widgetWithText(AppListRow, row));
          expect(find.byType(AppSheet), findsOneWidget);
          await closeSheet(tester);
        }
      });
    }
  }
}
