import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sotuv_daftari/app/format/messages.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/core/money/money_formatter.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/rules/month_lock.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

// Shared pieces of the record forms (expense, payment, return, stock
// correction): their save/delete progress, the result they hand back for the
// Undo snackbar, the record date picker and the kept drafts.

/// What a form is writing.
enum FormBusy { none, saving, deleting }

/// Progress and problems of a record form. Problems show inline after the
/// first Save tap (spec §6.2); a database refusal shows as a banner.
final class FormStatus extends Equatable {
  const FormStatus({
    this.showErrors = false,
    this.busy = FormBusy.none,
    this.rejection,
    this.failed = false,
  });

  final bool showErrors;
  final FormBusy busy;

  /// Why the database refused the last write.
  final WriteRejection? rejection;

  /// The last write failed for another reason; nothing was written.
  final bool failed;

  bool get saving => busy == FormBusy.saving;
  bool get deleting => busy == FormBusy.deleting;
  bool get isBusy => busy != FormBusy.none;

  /// The user changed a field: the last refusal may no longer apply.
  FormStatus get edited => FormStatus(showErrors: showErrors);

  @override
  List<Object?> get props => [showErrors, busy, rejection, failed];
}

/// A record form's state: it carries a [FormStatus].
abstract class RecordFormState<S extends RecordFormState<S>> extends Equatable {
  const RecordFormState();

  FormStatus get status;

  S withStatus(FormStatus status);
}

/// How a form's write reads in the snackbar.
enum OutcomeKind { added, changed, deleted }

/// What a form wrote, for the snackbar: [kind] picks the message and [undo]
/// reverses the write (a new record is deleted again, an edit is put back,
/// a deleted record comes back with its ids).
final class FormOutcome {
  const FormOutcome(this.kind, this.undo);

  final OutcomeKind kind;
  final Future<void> Function() undo;
}

/// Writes and their refusals for a record form cubit.
mixin RecordFormWrites<S extends RecordFormState<S>> on Cubit<S> {
  /// Shows the form's problems inline instead of writing.
  void showProblems() => emit(
    state.withStatus(FormStatus(showErrors: true, busy: state.status.busy)),
  );

  /// Clears the last refusal after the user changed a field.
  void emitEdited(S next) => emit(next.withStatus(next.status.edited));

  /// Runs [write] once (a second tap while busy does nothing). A refusal or
  /// a failure is kept in the state for the form to explain; returns
  /// `null` then.
  Future<T?> runWrite<T>(FormBusy busy, Future<T> Function() write) async {
    if (state.status.isBusy) return null;
    final showErrors = state.status.showErrors;
    emit(state.withStatus(FormStatus(showErrors: showErrors, busy: busy)));
    try {
      final result = await write();
      if (!isClosed) {
        emit(state.withStatus(FormStatus(showErrors: showErrors)));
      }
      return result;
    } on WriteRejected catch (e) {
      if (!isClosed) {
        emit(
          state.withStatus(FormStatus(showErrors: true, rejection: e.reason)),
        );
      }
    } on Object catch (error, stack) {
      debugPrint('[form] write failed: $error\n$stack');
      if (!isClosed) {
        emit(
          state.withStatus(FormStatus(showErrors: showErrors, failed: true)),
        );
      }
    }
    return null;
  }
}

/// The banner text for a form's last refusal or failure, if any.
String? formProblem(AppLocalizations l10n, FormStatus status) {
  if (status.failed) return l10n.errorSaveFailed;
  final rejection = status.rejection;
  return rejection == null ? null : writeRejectionMessage(l10n, rejection);
}

/// "Saved: …" / "Changes saved" / "Deleted: …" with Undo, shown on
/// [messenger] (the sheet is gone by then). [summary] names the record.
void showFormOutcome(
  ScaffoldMessengerState messenger,
  AppLocalizations l10n,
  FormOutcome outcome,
  String summary,
) {
  showUndoSnackBarOn(
    messenger,
    message: switch (outcome.kind) {
      OutcomeKind.added => l10n.recordSaved(summary),
      OutcomeKind.changed => l10n.changesSaved,
      OutcomeKind.deleted => l10n.recordDeleted(summary),
    },
    undoLabel: l10n.actionUndo,
    onUndo: () async {
      try {
        await outcome.undo();
      } on WriteRejected catch (e) {
        // Deleting a new record that is already gone is a done undo.
        if (outcome.kind == OutcomeKind.added &&
            e.reason == WriteRejection.notFound) {
          return;
        }
        showMessageSnackBarOn(
          messenger,
          e.reason == WriteRejection.monthLocked
              ? l10n.undoFailedMonthClosed
              : l10n.undoFailed,
        );
      } on Object catch (error) {
        debugPrint('[form] undo failed: $error');
        showMessageSnackBarOn(messenger, l10n.undoFailed);
      }
    },
  );
}

/// Whether [day] can be a record's date: not in the future, not in a closed
/// month, and within [earliest] … [latest] when given (a payment or return
/// is dated on or after its sale).
bool isRecordDateAllowed(
  CalendarDate day,
  CalendarDate today, {
  YearMonth? reopenedMonth,
  CalendarDate? earliest,
  CalendarDate? latest,
}) =>
    (earliest == null || !day.isBefore(earliest)) &&
    (latest == null || !day.isAfter(latest)) &&
    isSelectableRecordDate(day, today, reopenedMonth: reopenedMonth);

/// The record date picker (spec §4.7.14): a calendar from the first open
/// month to today with closed days, days before [earliest] and after
/// [latest] disabled, and [hint] saying why. `null` when nothing was picked.
Future<CalendarDate?> pickRecordDate(
  BuildContext context, {
  required CalendarDate current,
  required CalendarDate today,
  required String hint,
  YearMonth? reopenedMonth,
  CalendarDate? earliest,
  CalendarDate? latest,
}) async {
  var first = today.yearMonth.firstDay;
  final previous = today.yearMonth.previous;
  if (!isMonthLocked(previous, today, reopenedMonth: reopenedMonth)) {
    first = previous.firstDay;
  }
  if (reopenedMonth != null && reopenedMonth.firstDay.isBefore(first)) {
    first = reopenedMonth.firstDay;
  }
  if (earliest != null) first = CalendarDate.max(first, earliest);
  final last = latest == null ? today : CalendarDate.min(latest, today);
  bool allowed(CalendarDate day) =>
      !day.isBefore(first) &&
      isRecordDateAllowed(
        day,
        today,
        reopenedMonth: reopenedMonth,
        earliest: earliest,
        latest: last,
      );
  final initial = [
    CalendarDate.max(CalendarDate.min(current, last), first),
    last,
    today,
  ].where(allowed).firstOrNull;
  if (initial == null) return null;
  final picked = await showAppDatePicker(
    context,
    initial: initial.toLocalDateTime(),
    first: first.toLocalDateTime(),
    last: last.toLocalDateTime(),
    selectable: (day) => allowed(CalendarDate.fromDateTime(day)),
    hint: hint,
  );
  return picked == null ? null : CalendarDate.fromDateTime(picked);
}

/// Unsaved form drafts, kept in memory while the app runs (spec §6.3: a
/// sheet dismissed by accident keeps what was typed). Keyed by what the
/// form is for: "a new expense", "a payment on sale 12"…
final class FormDrafts {
  final Map<String, Object> _drafts = {};

  /// The draft kept under [key] (and forgets it), if it has that type.
  T? take<T extends Object>(String key) {
    final draft = _drafts.remove(key);
    return draft is T ? draft : null;
  }

  void keep(String key, Object draft) => _drafts[key] = draft;

  void drop(String key) => _drafts.remove(key);

  /// Forgets every draft (after a restore their ids mean other records).
  void clear() => _drafts.clear();
}

/// The decimal mark of the app language, for prefilled amounts ("12,50").
String decimalSeparatorOf(AppLocalizations l10n) =>
    NumberFormat.decimalPattern(l10n.localeName).symbols.DECIMAL_SEP;

/// [amount] as a money field shows it while typing ("15 000", "12,50"). An
/// amount with a fraction the field can't hold ([allowDecimals] off) isn't
/// prefilled at all: the user types it.
String moneyInputText(
  Money amount, {
  required bool allowDecimals,
  required String decimalSeparator,
}) {
  final minor = amount.minorUnits.abs();
  final fraction = minor % Money.minorPerMajor;
  if (fraction != 0 && !allowDecimals) return '';
  // Same grouping as the money field types (no-break space).
  final whole = groupDigits('${minor ~/ Money.minorPerMajor}', '\u00A0');
  if (fraction == 0) return whole;
  return '$whole$decimalSeparator${fraction.toString().padLeft(2, '0')}';
}
