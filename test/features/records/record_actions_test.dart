import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';
import 'package:sotuv_daftari/domain/ledger/ledger.dart';
import 'package:sotuv_daftari/domain/records/record_feed.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';
import 'package:sotuv_daftari/features/dashboard/presentation/home_cubit.dart';
import 'package:sotuv_daftari/features/records/presentation/history_cubit.dart';
import 'package:sotuv_daftari/features/records/presentation/record_actions.dart';
import 'package:sotuv_daftari/features/records/presentation/record_text.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

import '../../data/db_test_utils.dart';

void main() {
  late Repos repos;
  late RecordActions actions;

  setUp(() {
    repos = Repos.fresh();
    actions = RecordActions(
      sales: repos.sales,
      purchases: repos.purchases,
      returns: repos.returns,
      adjustments: repos.adjustments,
      payments: repos.payments,
      expenses: repos.expenses,
    );
  });

  tearDown(() async {
    await repos.books.dispose();
    await repos.close();
  });

  Future<RecordFeed> feed() async {
    final book = await repos.books.loadBook();
    return RecordFeed.build(
      book,
      Ledger.compute(
        purchases: book.purchases,
        sales: book.sales,
        returns: book.returns,
        adjustments: book.adjustments,
      ),
    );
  }

  test('every record type is deleted and restored with its id', () async {
    final cup = await repos.product('Cup');
    await repos.purchases.add(
      PurchaseDraft(
        productId: cup,
        quantity: 5,
        unitPrice: m(100),
        date: d(2026, 12, 1),
      ),
    );
    final sale = await repos.sell(
      cup,
      2,
      m(150),
      d(2026, 12, 2),
      owedBy: 'Ali',
      paidNow: m(100),
    );
    await repos.returns.add(
      SaleReturnDraft(saleId: sale.id, quantity: 1, date: d(2026, 12, 3)),
    );
    await repos.adjustments.add(
      StockAdjustmentDraft(
        productId: cup,
        quantityDelta: -1,
        reason: AdjustmentReason.damaged,
        date: d(2026, 12, 3),
      ),
    );
    final category = (await repos.books.loadBook()).expenseCategories.first;
    await repos.expenses.add(
      ExpenseDraft(
        amount: m(40),
        categoryId: category.id,
        date: d(2026, 12, 4),
      ),
    );
    final original = await repos.books.loadBook();

    // Everything but the sale (it would take its return and payment along).
    final entries = (await feed()).entries;
    expect(entries.map((e) => e.kind).toSet(), RecordKind.values.toSet());
    for (final entry in entries.where((e) => e.kind != RecordKind.sale)) {
      final deleted = await actions.delete(entry);
      final keys = (await feed()).entries.map((e) => e.key);
      expect(keys, isNot(contains(entry.key)), reason: entry.key);
      await actions.undo(deleted);
      final restored = await repos.books.loadBook();
      expect(restored.purchases, original.purchases);
      expect(restored.returns, original.returns);
      expect(restored.adjustments, original.adjustments);
      expect(restored.payments, original.payments);
      expect(restored.expenses, original.expenses);
      // Undoing twice changes nothing.
      await actions.undo(deleted);
      expect((await repos.books.loadBook()).recordCount, original.recordCount);
    }

    final saleEntry = entries.firstWhere((e) => e.kind == RecordKind.sale);
    final deleted = await actions.delete(saleEntry) as DeletedSaleRecord;
    expect(deleted.hadLinked, isTrue);
    expect((await repos.books.loadBook()).recordCount, 3);
    await actions.undo(deleted);
    final restored = await repos.books.loadBook();
    expect(restored.sales, original.sales);
    expect(restored.payments, original.payments);
    expect(restored.returns, original.returns);
  });

  test('a record of a closed month is not deleted', () async {
    final cup = await repos.product('Cup');
    repos.clock.time = DateTime(2026, 11, 20, 9);
    await repos.purchases.add(
      PurchaseDraft(
        productId: cup,
        quantity: 5,
        unitPrice: m(100),
        date: d(2026, 11, 20),
      ),
    );
    repos.clock.time = DateTime(2026, 12, 7, 10);
    final entry = (await feed()).entries.single;
    await expectLater(
      actions.delete(entry),
      rejects(WriteRejection.monthLocked),
    );
  });

  test('a sale without returns or payments has nothing linked', () async {
    final cup = await repos.product('Cup');
    await repos.sell(cup, 1, m(10), d(2026, 12, 2));
    final entry = (await feed()).entries.single;
    final deleted = await actions.delete(entry) as DeletedSaleRecord;
    expect(deleted.hadLinked, isFalse);
  });

  test('Home keeps "current" unstored and never shows the future', () {
    final cubit = HomeCubit();
    final dec = YearMonth(2026, 12);
    expect(cubit.state.shown(dec), dec);
    cubit.show(YearMonth(2026, 11), current: dec);
    expect(cubit.state.month, YearMonth(2026, 11));
    expect(cubit.state.shown(dec), YearMonth(2026, 11));
    // A new month started: still the picked one.
    expect(cubit.state.shown(YearMonth(2027, 1)), YearMonth(2026, 11));
    cubit.show(dec, current: dec);
    expect(cubit.state.month, isNull);
    // The clock went back: show the current month.
    cubit.show(YearMonth(2027, 2), current: YearMonth(2027, 2));
    expect(cubit.state.month, isNull);
    expect(HomeState(month: YearMonth(2027, 3)).shown(dec), dec);
    cubit.close();
  });

  test('History filter actions', () {
    final cubit = HistoryCubit()
      ..search('cup')
      ..setKind(RecordKind.sale)
      ..setProduct(3)
      ..setMonth(YearMonth(2026, 12))
      ..toggleNeedsReview();
    expect(
      cubit.state,
      RecordFilter(
        query: 'cup',
        kind: RecordKind.sale,
        productId: 3,
        month: YearMonth(2026, 12),
        needsReviewOnly: true,
      ),
    );
    cubit.clearFilters();
    expect(cubit.state, const RecordFilter(query: 'cup'));
    cubit.close();
  });

  test('expense categories: localized default name, or the user’s own', () {
    final uz = lookupAppLocalizations(const Locale('uz'));
    final ru = lookupAppLocalizations(const Locale('ru'));
    const rent = ExpenseCategory(id: 1, systemKey: ExpenseCategoryKey.rent);
    expect(expenseCategoryName(uz, rent), 'Ijara');
    expect(expenseCategoryName(ru, rent), 'Аренда');
    expect(
      expenseCategoryName(
        uz,
        const ExpenseCategory(
          id: 2,
          systemKey: ExpenseCategoryKey.ads,
          customName: 'Instagram reklama',
        ),
      ),
      'Instagram reklama',
    );
    expect(
      expenseCategoryName(
        uz,
        const ExpenseCategory(id: 3, customName: 'Soliq'),
      ),
      'Soliq',
    );
  });
}
