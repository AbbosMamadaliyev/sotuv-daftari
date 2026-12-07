import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/sale_return.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';
import 'package:sotuv_daftari/domain/rules/sale_rules.dart';
import 'package:sotuv_daftari/features/records/presentation/record_form.dart';

enum ReturnIssue { nothingToReturn, tooMany }

final class ReturnFormState extends RecordFormState<ReturnFormState> {
  const ReturnFormState({
    this.quantity = 1,
    this.date,
    this.note = '',
    this.status = const FormStatus(),
  });

  final int quantity;

  /// `null` = today.
  final CalendarDate? date;
  final String note;
  @override
  final FormStatus status;

  @override
  ReturnFormState withStatus(FormStatus status) => ReturnFormState(
    quantity: quantity,
    date: date,
    note: note,
    status: status,
  );

  ReturnFormState copyWith({
    int? quantity,
    CalendarDate? Function()? date,
    String? note,
  }) => ReturnFormState(
    quantity: quantity ?? this.quantity,
    date: date == null ? this.date : date(),
    note: note ?? this.note,
    status: status,
  );

  @override
  List<Object?> get props => [quantity, date, note, status];
}

/// Goods coming back from a sale (spec §4.7.5): at most the pieces not
/// returned yet, dated on or after the sale in an open month (the sale's own
/// month may be closed — the return is booked in its own month). Stock
/// comes back at the sale's cost; an owed sale's debt shrinks.
class ReturnFormCubit extends Cubit<ReturnFormState>
    with RecordFormWrites<ReturnFormState> {
  ReturnFormCubit({
    required this._book,
    required this._returns,
    required this._clock,
    required this.saleId,
    this.editing,
    ReturnFormState? draft,
  }) : super(const ReturnFormState()) {
    final old = editing;
    var start = old != null
        ? ReturnFormState(
            quantity: old.quantity,
            date: old.date,
            note: old.note ?? '',
          )
        : draft?.withStatus(const FormStatus()) ?? const ReturnFormState();
    final picked = start.date;
    if (picked != null && !isSelectableDate(picked)) {
      start = start.copyWith(date: () => null);
    }
    final max = maxQuantity;
    if (max > 0 && start.quantity > max) start = start.copyWith(quantity: max);
    emit(start);
  }

  final BookCubit _book;
  final SaleReturnRepository _returns;
  final Clock _clock;
  final int saleId;

  /// The return this form changes; `null` for a new one.
  final SaleReturn? editing;

  BookData? get _data => _book.state.data;

  bool get isEditing => editing != null;

  CalendarDate get today => CalendarDate.fromDateTime(_clock.now());

  CalendarDate get date => state.date ?? today;

  Sale? get sale {
    for (final s in _data?.book.sales ?? const <Sale>[]) {
      if (s.id == saleId) return s;
    }
    return null;
  }

  /// Pieces that can still come back (the edited return's own count).
  int get maxQuantity {
    final s = sale;
    if (s == null) return 0;
    return returnableQuantity(
      s,
      _data?.book.returns ?? const [],
      excludingReturnId: editing?.id,
    );
  }

  /// The money the returned pieces were sold for.
  Money get value => (sale?.unitPrice ?? Money.zero) * state.quantity;

  bool isSelectableDate(CalendarDate day) => isRecordDateAllowed(
    day,
    today,
    reopenedMonth: _data?.settings.reopenedMonth,
    earliest: sale?.date,
  );

  void setQuantity(int quantity) =>
      emitEdited(state.copyWith(quantity: quantity));

  void setDate(CalendarDate day) => emitEdited(
    state.copyWith(date: () => day == today && !isEditing ? null : day),
  );

  void typeNote(String text) => emitEdited(state.copyWith(note: text));

  List<ReturnIssue> issues() {
    final max = maxQuantity;
    return [
      if (max == 0)
        ReturnIssue.nothingToReturn
      else if (state.quantity > max)
        ReturnIssue.tooMany,
    ];
  }

  Future<FormOutcome?> save() async {
    if (issues().isNotEmpty) {
      showProblems();
      return null;
    }
    final draft = SaleReturnDraft(
      saleId: saleId,
      quantity: state.quantity,
      date: date,
      note: state.note,
    );
    final old = editing;
    return runWrite(FormBusy.saving, () async {
      if (old != null) {
        await _returns.update(old.id, draft);
        return FormOutcome(
          OutcomeKind.changed,
          () => _returns.update(old.id, SaleReturnDraft.of(old)),
        );
      }
      final added = await _returns.add(draft);
      return FormOutcome(OutcomeKind.added, () => _returns.delete(added.id));
    });
  }

  Future<FormOutcome?> delete() async {
    final old = editing;
    if (old == null) return null;
    return runWrite(FormBusy.deleting, () async {
      final removed = await _returns.delete(old.id);
      return FormOutcome(
        OutcomeKind.deleted,
        () => _returns.undoDelete(removed),
      );
    });
  }
}
