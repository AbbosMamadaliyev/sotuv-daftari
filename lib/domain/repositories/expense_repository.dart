import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';

/// Expenses and their categories. Expense writes follow the month lock like
/// every dated record (see `record_repositories.dart`). Methods throw
/// `WriteRejected` when a rule is broken.
abstract interface class ExpenseRepository {
  Future<Expense> add(ExpenseDraft draft);
  Future<Expense> update(int id, ExpenseDraft draft);
  Future<Expense> delete(int id);
  Future<void> undoDelete(Expense expense);

  Future<ExpenseCategory> addCategory(String name);

  /// Renaming a default category replaces its localized name.
  Future<void> renameCategory(int id, String name);

  /// Categories are archived, never deleted (expenses keep pointing at
  /// them). The last active category can't be archived.
  Future<void> setCategoryArchived(int id, {required bool archived});
}
