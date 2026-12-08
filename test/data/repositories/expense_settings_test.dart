import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/domain/entities/currency.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';

import '../db_test_utils.dart';

void main() {
  late Repos r;

  setUp(() => r = Repos.fresh());
  tearDown(() => r.close());

  group('expenses', () {
    test('add, update, delete and undo', () async {
      final e = await r.expenses.add(
        ExpenseDraft(amount: m(30), categoryId: 1, date: d(2026, 12, 7)),
      );
      final u = await r.expenses.update(
        e.id,
        ExpenseDraft(
          amount: m(40),
          categoryId: 2,
          date: d(2026, 12, 6),
          note: ' taxi ',
        ),
      );
      expect(u.amount, m(40));
      expect(u.note, 'taxi');
      expect(u.createdAt, e.createdAt);
      final deleted = await r.expenses.delete(e.id);
      await r.expenses.undoDelete(deleted);
      expect((await r.books.loadBook()).expenses.single, u);
    });

    test('amount > 0, open month, active category', () async {
      await expectLater(
        r.expenses.add(
          ExpenseDraft(amount: m(0), categoryId: 1, date: d(2026, 12, 7)),
        ),
        rejects(WriteRejection.invalidAmount),
      );
      await expectLater(
        r.expenses.add(
          ExpenseDraft(amount: m(1), categoryId: 1, date: d(2026, 11, 7)),
        ),
        rejects(WriteRejection.monthLocked),
      );
      await expectLater(
        r.expenses.add(
          ExpenseDraft(amount: m(1), categoryId: 99, date: d(2026, 12, 7)),
        ),
        rejects(WriteRejection.notFound),
      );
      final old = await r.expenses.add(
        ExpenseDraft(amount: m(1), categoryId: 1, date: d(2026, 12, 7)),
      );
      await r.expenses.setCategoryArchived(1, archived: true);
      await expectLater(
        r.expenses.add(
          ExpenseDraft(amount: m(1), categoryId: 1, date: d(2026, 12, 7)),
        ),
        rejects(WriteRejection.categoryArchived),
      );
      // An existing expense keeps its archived category on edit.
      await r.expenses.update(
        old.id,
        ExpenseDraft(amount: m(2), categoryId: 1, date: d(2026, 12, 7)),
      );
    });

    test(
      'categories: add, rename, archive — never the last active one',
      () async {
        final custom = await r.expenses.addCategory('  Internet  ');
        expect(custom.customName, 'Internet');
        expect(custom.systemKey, isNull);
        await r.expenses.renameCategory(1, 'Yetkazish');
        await expectLater(
          r.expenses.renameCategory(1, ' '),
          rejects(WriteRejection.nameEmpty),
        );
        var categories = (await r.books.loadBook()).expenseCategories;
        expect(categories.first.systemKey, ExpenseCategoryKey.delivery);
        expect(categories.first.customName, 'Yetkazish');

        for (final c in categories.skip(1)) {
          await r.expenses.setCategoryArchived(c.id, archived: true);
        }
        await expectLater(
          r.expenses.setCategoryArchived(1, archived: true),
          rejects(WriteRejection.lastActiveCategory),
        );
        await r.expenses.setCategoryArchived(custom.id, archived: false);
        await r.expenses.setCategoryArchived(1, archived: true);
        categories = (await r.books.loadBook()).expenseCategories;
        expect(categories.where((c) => !c.isArchived).single.id, custom.id);
      },
    );
  });

  group('settings', () {
    test('defaults, changes and the stream', () async {
      final stream = r.settings.watch();
      expect((await r.settings.load()).currencyCode, 'UZS');

      await r.settings.setCurrency(AppCurrency.usd, r'  $ ');
      await r.settings.setLanguage('ru');
      await r.settings.setRemindersEnabled(enabled: false);
      await r.settings.completeOnboarding();
      await r.settings.markBackedUp(DateTime(2026, 12, 7, 9));

      final s = await stream.first;
      expect(s.currencyCode, 'USD');
      expect(s.currencySymbol, r'$');
      expect(s.languageCode, 'ru');
      expect(s.remindersEnabled, isFalse);
      expect(s.onboardingDone, isTrue);
      expect(s.lastBackupAt, DateTime(2026, 12, 7, 9).toUtc());
      expect(s.lastBackupAt!.isUtc, isTrue);

      await r.settings.setLanguage(null);
      expect((await r.settings.load()).languageCode, isNull);
    });

    test("a language's own currency sign follows the language; other signs "
        'stay', () async {
      // The book starts in so'm, written in Uzbek.
      expect((await r.settings.load()).currencySymbol, 'soʻm');
      await r.settings.setLanguage('ru');
      expect((await r.settings.load()).currencySymbol, 'сум');
      await r.settings.setLanguage(null);
      expect((await r.settings.load()).currencySymbol, 'soʻm');

      // Kyrgyz som is written per language too; the dollar isn't.
      await r.settings.setCurrency(AppCurrency.kgs, 'som');
      await r.settings.setLanguage('ru');
      expect((await r.settings.load()).currencySymbol, 'сом');
      await r.settings.setCurrency(AppCurrency.usd, r'$');
      await r.settings.setLanguage('uz');
      expect((await r.settings.load()).currencySymbol, r'$');

      // A sign from elsewhere (an old backup) is never rewritten.
      await r.settings.setCurrency(AppCurrency.uzs, 'UZS');
      await r.settings.setLanguage('ru');
      final s = await r.settings.load();
      expect(s.currencySymbol, 'UZS');
      expect(s.languageCode, 'ru');
    });

    test('rejects bad symbols and unknown languages', () async {
      await expectLater(
        r.settings.setCurrency(AppCurrency.uzs, '  '),
        rejects(WriteRejection.invalidSetting),
      );
      await expectLater(
        r.settings.setCurrency(AppCurrency.uzs, 'x' * 9),
        rejects(WriteRejection.invalidSetting),
      );
      await expectLater(
        r.settings.setLanguage('en'),
        rejects(WriteRejection.invalidSetting),
      );
    });

    test('reopen: only closed months, one at a time', () async {
      await expectLater(
        r.settings.reopenMonth(YearMonth(2026, 12)),
        rejects(WriteRejection.monthNotLocked),
      );
      await r.settings.reopenMonth(YearMonth(2026, 10));
      await r.settings.reopenMonth(YearMonth(2026, 11));
      expect((await r.settings.load()).reopenedMonth, YearMonth(2026, 11));
      // Re-reopening the open one is not a closed month any more.
      await expectLater(
        r.settings.reopenMonth(YearMonth(2026, 11)),
        rejects(WriteRejection.monthNotLocked),
      );
      await r.settings.closeReopenedMonth();
      await r.settings.closeReopenedMonth();
      expect((await r.settings.load()).reopenedMonth, isNull);
    });

    test('November stays open during the grace days', () async {
      r.clock.time = DateTime(2026, 12, 5, 12);
      await expectLater(
        r.settings.reopenMonth(YearMonth(2026, 11)),
        rejects(WriteRejection.monthNotLocked),
      );
    });
  });
}
