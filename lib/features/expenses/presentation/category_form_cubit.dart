import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/repositories/expense_repository.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';
import 'package:sotuv_daftari/features/records/presentation/record_form.dart';

final class CategoryFormState extends RecordFormState<CategoryFormState> {
  const CategoryFormState({this.name = '', this.status = const FormStatus()});

  final String name;
  @override
  final FormStatus status;

  @override
  CategoryFormState withStatus(FormStatus status) =>
      CategoryFormState(name: name, status: status);

  @override
  List<Object?> get props => [name, status];
}

/// Adds an expense category, or renames / archives [editing] (spec §5.5:
/// categories are editable; archived, never deleted — §4.7.13).
class CategoryFormCubit extends Cubit<CategoryFormState>
    with RecordFormWrites<CategoryFormState> {
  CategoryFormCubit({
    required this._expenses,
    this.editing,
    String initialName = '',
  }) : _initialName = initialName,
       super(CategoryFormState(name: initialName));

  final ExpenseRepository _expenses;
  final ExpenseCategory? editing;

  /// The name the form opened with (a default category's localized name).
  final String _initialName;

  bool get isEditing => editing != null;

  bool get nameMissing => cleanLine(state.name) == null;

  void typeName(String text) =>
      emitEdited(CategoryFormState(name: text, status: state.status));

  /// Saves the name; `false` when it is empty (shown inline) or refused.
  Future<bool> save() async {
    if (nameMissing) {
      showProblems();
      return false;
    }
    final category = editing;
    // An unchanged name isn't written: a default category keeps its
    // localized name (it follows the app language).
    if (category != null && cleanLine(state.name) == cleanLine(_initialName)) {
      return true;
    }
    final done = await runWrite(FormBusy.saving, () async {
      if (category == null) {
        await _expenses.addCategory(state.name);
      } else {
        await _expenses.renameCategory(category.id, state.name);
      }
      return true;
    });
    return done ?? false;
  }

  /// Moves [editing] to the archive; `false` when refused (the last active
  /// category stays).
  Future<bool> archive() async {
    final category = editing;
    if (category == null) return false;
    final done = await runWrite(FormBusy.deleting, () async {
      await _expenses.setCategoryArchived(category.id, archived: true);
      return true;
    });
    return done ?? false;
  }
}
