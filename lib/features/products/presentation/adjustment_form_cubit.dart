import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';
import 'package:sotuv_daftari/features/records/presentation/record_form.dart';

enum AdjustmentIssue { noChange }

final class AdjustmentFormState extends RecordFormState<AdjustmentFormState> {
  const AdjustmentFormState({
    this.reason = AdjustmentReason.countCorrection,
    this.counted,
    this.removed = 1,
    this.date,
    this.note = '',
    this.status = const FormStatus(),
  });

  final AdjustmentReason reason;

  /// Recount: the pieces actually there; `null` = the stock on the date
  /// (nothing changed yet).
  final int? counted;

  /// Damaged / lost / gift / other: pieces that left.
  final int removed;

  /// `null` = today.
  final CalendarDate? date;
  final String note;
  @override
  final FormStatus status;

  bool get isRecount => reason == AdjustmentReason.countCorrection;

  @override
  AdjustmentFormState withStatus(FormStatus status) => AdjustmentFormState(
    reason: reason,
    counted: counted,
    removed: removed,
    date: date,
    note: note,
    status: status,
  );

  AdjustmentFormState copyWith({
    AdjustmentReason? reason,
    int? Function()? counted,
    int? removed,
    CalendarDate? Function()? date,
    String? note,
  }) => AdjustmentFormState(
    reason: reason ?? this.reason,
    counted: counted == null ? this.counted : counted(),
    removed: removed ?? this.removed,
    date: date == null ? this.date : date(),
    note: note ?? this.note,
    status: status,
  );

  @override
  List<Object?> get props => [reason, counted, removed, date, note, status];
}

/// A stock correction from the product page (spec §4.7.4, §5.3). "Recount"
/// takes the pieces actually on the shelf and records the difference (up
/// or down); damaged, lost, gift and other write pieces off. Losses are
/// valued at the average cost and lower the month's profit; a recount that
/// finds more adds stock at the average cost.
class AdjustmentFormCubit extends Cubit<AdjustmentFormState>
    with RecordFormWrites<AdjustmentFormState> {
  AdjustmentFormCubit({
    required this._book,
    required this._adjustments,
    required this._clock,
    required this.productId,
    this.editing,
    AdjustmentFormState? draft,
  }) : super(const AdjustmentFormState()) {
    final old = editing;
    var start = old == null
        ? draft?.withStatus(const FormStatus()) ?? const AdjustmentFormState()
        : _editState(old);
    final picked = start.date;
    if (picked != null && !isSelectableDate(picked)) {
      start = start.copyWith(date: () => null);
    }
    emit(start);
  }

  final BookCubit _book;
  final StockAdjustmentRepository _adjustments;
  final Clock _clock;
  final int productId;

  /// The adjustment this form changes; `null` for a new one.
  final StockAdjustment? editing;

  BookData? get _data => _book.state.data;

  bool get isEditing => editing != null;

  CalendarDate get today => CalendarDate.fromDateTime(_clock.now());

  CalendarDate get date => state.date ?? today;

  /// Pieces in stock at the end of [date] without this correction (an
  /// edited one's own change left out).
  int stockBefore(CalendarDate date) {
    final level = _data?.ledger.stockOf(productId, asOf: date).quantity ?? 0;
    final old = editing;
    if (old != null && old.productId == productId && !old.date.isAfter(date)) {
      return level - old.quantityDelta;
    }
    return level;
  }

  /// The pieces a recount starts from: the stock on the record date.
  int get countedShown => state.counted ?? stockBefore(date);

  /// The change this form records (negative = pieces leave).
  int get delta =>
      state.isRecount ? countedShown - stockBefore(date) : -state.removed;

  /// The change valued at the average cost on the date (`null` when the
  /// product never had a cost — it was never bought).
  Money? get value {
    final cost = _data?.ledger.stockOf(productId, asOf: date).averageCost;
    return cost == null ? null : cost * delta;
  }

  /// The product was never bought: a recount up would add stock at no
  /// cost — "Bought → Opening stock" is the way for goods already there.
  bool get hasNoCost =>
      _data?.ledger.stockOf(productId, asOf: date).averageCost == null;

  bool isSelectableDate(CalendarDate day) => isRecordDateAllowed(
    day,
    today,
    reopenedMonth: _data?.settings.reopenedMonth,
  );

  void pickReason(AdjustmentReason reason) =>
      emitEdited(state.copyWith(reason: reason));

  void setCounted(int counted) =>
      emitEdited(state.copyWith(counted: () => counted));

  void setRemoved(int removed) => emitEdited(state.copyWith(removed: removed));

  /// A recount keeps the counted pieces; a new date only moves the stock it
  /// is compared with.
  void setDate(CalendarDate day) => emitEdited(
    state.copyWith(date: () => day == today && !isEditing ? null : day),
  );

  void typeNote(String text) => emitEdited(state.copyWith(note: text));

  List<AdjustmentIssue> issues() => [if (delta == 0) AdjustmentIssue.noChange];

  Future<FormOutcome?> save() async {
    if (issues().isNotEmpty) {
      showProblems();
      return null;
    }
    final draft = StockAdjustmentDraft(
      productId: productId,
      quantityDelta: delta,
      reason: state.reason,
      date: date,
      note: state.note,
    );
    final old = editing;
    return runWrite(FormBusy.saving, () async {
      if (old != null) {
        await _adjustments.update(old.id, draft);
        return FormOutcome(
          OutcomeKind.changed,
          () => _adjustments.update(old.id, StockAdjustmentDraft.of(old)),
        );
      }
      final added = await _adjustments.add(draft);
      return FormOutcome(
        OutcomeKind.added,
        () => _adjustments.delete(added.id),
      );
    });
  }

  Future<FormOutcome?> delete() async {
    final old = editing;
    if (old == null) return null;
    return runWrite(FormBusy.deleting, () async {
      final removed = await _adjustments.delete(old.id);
      return FormOutcome(
        OutcomeKind.deleted,
        () => _adjustments.undoDelete(removed),
      );
    });
  }

  /// An edited correction opens as it was entered: a recount shows the
  /// counted pieces, a write-off the pieces that left. One that added
  /// pieces under another reason (not made by this form) opens as a
  /// recount.
  AdjustmentFormState _editState(StockAdjustment old) {
    final recount =
        old.reason == AdjustmentReason.countCorrection || old.quantityDelta > 0;
    return AdjustmentFormState(
      reason: recount ? AdjustmentReason.countCorrection : old.reason,
      counted: recount ? stockBefore(old.date) + old.quantityDelta : null,
      removed: recount ? 1 : -old.quantityDelta,
      date: old.date,
      note: old.note ?? '',
    );
  }
}
