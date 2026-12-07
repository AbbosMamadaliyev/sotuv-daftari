import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/core/money/money_input.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/repositories/expense_repository.dart';
import 'package:sotuv_daftari/features/records/presentation/record_form.dart';

/// A problem the user must fix before the expense saves.
enum ExpenseIssue { amountMissing, amountInvalid, categoryMissing }

final class ExpenseFormState extends RecordFormState<ExpenseFormState> {
  const ExpenseFormState({
    this.amount = '',
    this.categoryId,
    this.date,
    this.note = '',
    this.status = const FormStatus(),
  });

  /// As typed ("50 000").
  final String amount;
  final int? categoryId;

  /// `null` = today (a kept draft never sticks to yesterday).
  final CalendarDate? date;
  final String note;
  @override
  final FormStatus status;

  ExpenseFormState copyWith({
    String? amount,
    int? Function()? categoryId,
    CalendarDate? Function()? date,
    String? note,
  }) => ExpenseFormState(
    amount: amount ?? this.amount,
    categoryId: categoryId == null ? this.categoryId : categoryId(),
    date: date == null ? this.date : date(),
    note: note ?? this.note,
    status: status,
  );

  @override
  ExpenseFormState withStatus(FormStatus status) => ExpenseFormState(
    amount: amount,
    categoryId: categoryId,
    date: date,
    note: note,
    status: status,
  );

  @override
  List<Object?> get props => [amount, categoryId, date, note, status];
}

/// The expense form (spec §5.5): amount, category, date, note. With
/// [editing] it changes an existing expense and can delete it.
class ExpenseFormCubit extends Cubit<ExpenseFormState>
    with RecordFormWrites<ExpenseFormState> {
  ExpenseFormCubit({
    required this._book,
    required this._expenses,
    required this._clock,
    this.editing,
    ExpenseFormState? draft,
    String decimalSeparator = ',',
  }) : super(const ExpenseFormState()) {
    final expense = editing;
    emit(
      expense != null
          ? ExpenseFormState(
              amount: moneyInputText(
                expense.amount,
                allowDecimals: allowsDecimals,
                decimalSeparator: decimalSeparator,
              ),
              categoryId: expense.categoryId,
              date: expense.date,
              note: expense.note ?? '',
            )
          : _fresh(draft?.withStatus(const FormStatus())),
    );
  }

  final BookCubit _book;
  final ExpenseRepository _expenses;
  final Clock _clock;

  /// The expense this form changes; `null` for a new one.
  final Expense? editing;

  BookData? get _data => _book.state.data;

  bool get isEditing => editing != null;

  CalendarDate get today => CalendarDate.fromDateTime(_clock.now());

  CalendarDate get date => state.date ?? today;

  /// The currency's rule, or an edited amount that already has a fraction
  /// (left from a symbol-only currency change).
  bool get allowsDecimals {
    if (_data?.currency.allowsDecimals ?? false) return true;
    final amount = editing?.amount;
    return amount != null && amount.minorUnits % Money.minorPerMajor != 0;
  }

  /// Categories to choose from: the active ones, plus an edited expense's
  /// archived category (it keeps its own).
  List<ExpenseCategory> get categories => [
    for (final c in _data?.book.expenseCategories ?? const <ExpenseCategory>[])
      if (!c.isArchived || c.id == editing?.categoryId) c,
  ];

  bool isSelectableDate(CalendarDate day) => isRecordDateAllowed(
    day,
    today,
    reopenedMonth: _data?.settings.reopenedMonth,
  );

  /// A new expense starts with the last used active category; a kept draft
  /// loses a date whose month closed and a category archived meanwhile.
  ExpenseFormState _fresh(ExpenseFormState? draft) {
    var s = draft ?? const ExpenseFormState();
    final picked = s.date;
    if (picked != null && !isSelectableDate(picked)) {
      s = s.copyWith(date: () => null);
    }
    final active = categories;
    if (!active.any((c) => c.id == s.categoryId)) {
      s = s.copyWith(categoryId: () => _lastUsedCategory(active));
    }
    return s;
  }

  int? _lastUsedCategory(List<ExpenseCategory> active) {
    final ids = {for (final c in active) c.id};
    final expenses = _data?.book.expenses ?? const <Expense>[];
    Expense? last;
    for (final e in expenses) {
      if (!ids.contains(e.categoryId)) continue;
      if (last == null || e.createdAt.isAfter(last.createdAt)) last = e;
    }
    return last?.categoryId ?? active.firstOrNull?.id;
  }

  void typeAmount(String text) => emitEdited(state.copyWith(amount: text));

  void pickCategory(int id) => emitEdited(state.copyWith(categoryId: () => id));

  void setDate(CalendarDate day) => emitEdited(
    state.copyWith(date: () => day == today && !isEditing ? null : day),
  );

  void typeNote(String text) => emitEdited(state.copyWith(note: text));

  Money? get _amount =>
      parseMoneyInput(state.amount, allowDecimals: allowsDecimals);

  List<ExpenseIssue> issues() => [
    if (state.amount.trim().isEmpty)
      ExpenseIssue.amountMissing
    else if (!(_amount?.isPositive ?? false))
      ExpenseIssue.amountInvalid,
    if (state.categoryId == null) ExpenseIssue.categoryMissing,
  ];

  /// Saves; `null` when something must be fixed first (shown inline) or the
  /// database refused (shown as a banner).
  Future<FormOutcome?> save() async {
    if (issues().isNotEmpty) {
      showProblems();
      return null;
    }
    final draft = ExpenseDraft(
      amount: _amount!,
      categoryId: state.categoryId!,
      date: date,
      note: state.note,
    );
    final old = editing;
    return runWrite(FormBusy.saving, () async {
      if (old != null) {
        await _expenses.update(old.id, draft);
        return FormOutcome(
          OutcomeKind.changed,
          () => _expenses.update(old.id, ExpenseDraft.of(old)),
        );
      }
      final added = await _expenses.add(draft);
      return FormOutcome(OutcomeKind.added, () => _expenses.delete(added.id));
    });
  }

  Future<FormOutcome?> delete() async {
    final old = editing;
    if (old == null) return null;
    return runWrite(FormBusy.deleting, () async {
      final removed = await _expenses.delete(old.id);
      return FormOutcome(
        OutcomeKind.deleted,
        () => _expenses.undoDelete(removed),
      );
    });
  }
}
