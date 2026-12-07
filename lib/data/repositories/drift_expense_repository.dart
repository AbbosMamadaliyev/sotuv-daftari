import 'package:drift/drift.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/data/db/app_database.dart';
import 'package:sotuv_daftari/data/db/mappers.dart';
import 'package:sotuv_daftari/data/repositories/write_support.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/repositories/expense_repository.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';

final class DriftExpenseRepository implements ExpenseRepository {
  DriftExpenseRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  @override
  Future<Expense> add(ExpenseDraft draft) => _db.transaction(() async {
    final context = await _db.loadWriteContext(_clock);
    throwIfRejected(validateExpenseDraft(draft, context));
    await _requireCategory(draft.categoryId, active: true);
    final now = nowUtc(_clock);
    final row = await _db
        .into(_db.expenses)
        .insertReturning(
          ExpensesCompanion.insert(
            amount: draft.amount,
            categoryId: draft.categoryId,
            date: draft.date,
            note: Value(cleanNote(draft.note)),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return row.toEntity();
  });

  @override
  Future<Expense> update(int id, ExpenseDraft draft) =>
      _db.transaction(() async {
        final context = await _db.loadWriteContext(_clock);
        final old = await _require(id);
        throwIfRejected(context.checkExistingDate(old.date));
        throwIfRejected(validateExpenseDraft(draft, context));
        await _requireCategory(
          draft.categoryId,
          active: draft.categoryId != old.categoryId,
        );
        final rows =
            await (_db.update(
              _db.expenses,
            )..where((e) => e.id.equals(id))).writeReturning(
              ExpensesCompanion(
                amount: Value(draft.amount),
                categoryId: Value(draft.categoryId),
                date: Value(draft.date),
                note: Value(cleanNote(draft.note)),
                updatedAt: Value(nowUtc(_clock)),
              ),
            );
        return rows.single.toEntity();
      });

  @override
  Future<Expense> delete(int id) => _db.transaction(() async {
    final context = await _db.loadWriteContext(_clock);
    final old = await _require(id);
    throwIfRejected(context.checkExistingDate(old.date));
    await (_db.delete(_db.expenses)..where((e) => e.id.equals(id))).go();
    return old.toEntity();
  });

  @override
  Future<void> undoDelete(Expense expense) => _db.transaction(() async {
    if (await _find(expense.id) != null) return;
    await _requireCategory(expense.categoryId);
    await _db
        .into(_db.expenses)
        .insert(
          ExpensesCompanion.insert(
            id: Value(expense.id),
            amount: expense.amount,
            categoryId: expense.categoryId,
            date: expense.date,
            note: Value(expense.note),
            createdAt: expense.createdAt,
            updatedAt: expense.updatedAt,
          ),
        );
  });

  @override
  Future<ExpenseCategory> addCategory(String name) => _db.transaction(() async {
    throwIfRejected(validateCategoryName(name));
    final row = await _db
        .into(_db.expenseCategories)
        .insertReturning(
          ExpenseCategoriesCompanion.insert(customName: Value(cleanLine(name))),
        );
    return row.toEntity();
  });

  @override
  Future<void> renameCategory(int id, String name) => _db.transaction(() async {
    throwIfRejected(validateCategoryName(name));
    await _requireCategory(id);
    await (_db.update(_db.expenseCategories)..where((c) => c.id.equals(id)))
        .write(ExpenseCategoriesCompanion(customName: Value(cleanLine(name))));
  });

  @override
  Future<void> setCategoryArchived(int id, {required bool archived}) =>
      _db.transaction(() async {
        final category = await _requireCategory(id);
        if (archived && !category.isArchived) {
          final othersActive =
              await (_db.select(_db.expenseCategories)..where(
                    (c) => c.isArchived.equals(false) & c.id.equals(id).not(),
                  ))
                  .get();
          if (othersActive.isEmpty) {
            throw const WriteRejected(WriteRejection.lastActiveCategory);
          }
        }
        await (_db.update(_db.expenseCategories)..where((c) => c.id.equals(id)))
            .write(ExpenseCategoriesCompanion(isArchived: Value(archived)));
      });

  Future<ExpenseCategoryRow> _requireCategory(
    int id, {
    bool active = false,
  }) async {
    final row = await (_db.select(
      _db.expenseCategories,
    )..where((c) => c.id.equals(id))).getSingleOrNull();
    if (row == null) throw const WriteRejected(WriteRejection.notFound);
    if (active && row.isArchived) {
      throw const WriteRejected(WriteRejection.categoryArchived);
    }
    return row;
  }

  Future<ExpenseRow?> _find(int id) => (_db.select(
    _db.expenses,
  )..where((e) => e.id.equals(id))).getSingleOrNull();

  Future<ExpenseRow> _require(int id) async =>
      await _find(id) ?? (throw const WriteRejected(WriteRejection.notFound));
}
