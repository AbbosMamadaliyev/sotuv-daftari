import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/core/money/money_input.dart';
import 'package:sotuv_daftari/domain/reports/debts.dart';
import 'package:sotuv_daftari/domain/reports/owed.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';
import 'package:sotuv_daftari/features/records/presentation/record_form.dart';

enum LumpSumIssue { amountMissing, amountInvalid, nothingOwed }

final class LumpSumState extends RecordFormState<LumpSumState> {
  const LumpSumState({
    this.amount = '',
    this.date,
    this.status = const FormStatus(),
  });

  final String amount;

  /// `null` = today.
  final CalendarDate? date;
  @override
  final FormStatus status;

  @override
  LumpSumState withStatus(FormStatus status) =>
      LumpSumState(amount: amount, date: date, status: status);

  LumpSumState copyWith({String? amount, CalendarDate? Function()? date}) =>
      LumpSumState(
        amount: amount ?? this.amount,
        date: date == null ? this.date : date(),
        status: status,
      );

  @override
  List<Object?> get props => [amount, date, status];
}

/// A customer pays an amount towards everything they owe (spec §4.7.6):
/// it goes to their oldest owed sales first, one payment per sale, and is
/// capped at what they owe on sales dated on or before the payment — the
/// form says so when the amount is larger. The amount starts at everything
/// they owe ("paid it all").
class LumpSumCubit extends Cubit<LumpSumState>
    with RecordFormWrites<LumpSumState> {
  LumpSumCubit({
    required this._book,
    required this._payments,
    required this._clock,
    required this.customerKey,
    LumpSumState? draft,
    String decimalSeparator = ',',
  }) : super(const LumpSumState()) {
    final start =
        draft?.withStatus(const FormStatus()) ??
        LumpSumState(
          amount: moneyInputText(
            owedOn(today),
            allowDecimals: allowsDecimals,
            decimalSeparator: decimalSeparator,
          ),
        );
    final picked = start.date;
    emit(
      picked != null && !isSelectableDate(picked)
          ? start.copyWith(date: () => null)
          : start,
    );
  }

  final BookCubit _book;
  final DebtPaymentRepository _payments;
  final Clock _clock;

  /// `nameKey` of the customer.
  final String customerKey;

  BookData? get _data => _book.state.data;

  CalendarDate get today => CalendarDate.fromDateTime(_clock.now());

  CalendarDate get date => state.date ?? today;

  /// What the customer owes now; `null` once they owe nothing.
  CustomerDebt? get customer {
    final data = _data;
    if (data == null) return null;
    final debt = customerDebt(data.debtsOf(today), customerKey);
    return debt == null || debt.outstanding.isZero ? null : debt;
  }

  /// Owed on the customer's sales dated on or before [day] — what a payment
  /// on [day] can cover.
  Money owedOn(CalendarDate day) => Money.sum([
    for (final d in customer?.open ?? const <DebtStatus>[])
      if (!d.sale.date.isAfter(day)) d.outstanding,
  ]);

  bool get allowsDecimals =>
      (_data?.currency.allowsDecimals ?? false) ||
      owedOn(today).minorUnits % Money.minorPerMajor != 0;

  bool isSelectableDate(CalendarDate day) => isRecordDateAllowed(
    day,
    today,
    reopenedMonth: _data?.settings.reopenedMonth,
    earliest: customer?.since,
  );

  void typeAmount(String text) => emitEdited(state.copyWith(amount: text));

  void setDate(CalendarDate day) =>
      emitEdited(state.copyWith(date: () => day == today ? null : day));

  Money? get amount =>
      parseMoneyInput(state.amount, allowDecimals: allowsDecimals);

  /// The part of the typed amount above what is owed; it isn't recorded.
  Money get unapplied {
    final typed = amount;
    if (typed == null || !typed.isPositive) return Money.zero;
    return Money.max(typed - owedOn(date), Money.zero);
  }

  List<LumpSumIssue> issues() {
    final typed = amount;
    return [
      if (owedOn(date).isZero)
        LumpSumIssue.nothingOwed
      else if (state.amount.trim().isEmpty)
        LumpSumIssue.amountMissing
      else if (typed == null || !typed.isPositive)
        LumpSumIssue.amountInvalid,
    ];
  }

  /// Saves; the outcome's undo deletes every payment row it made.
  Future<(FormOutcome, Money)?> save() async {
    if (issues().isNotEmpty) {
      showProblems();
      return null;
    }
    final typed = amount!;
    return runWrite(FormBusy.saving, () async {
      final result = await _payments.addLumpSum(
        customerKey: customerKey,
        amount: typed,
        date: date,
      );
      final ids = [for (final p in result.payments) p.id];
      return (
        FormOutcome(OutcomeKind.added, () => _payments.delete(ids)),
        Money.sum(result.payments.map((p) => p.amount)),
      );
    });
  }
}
