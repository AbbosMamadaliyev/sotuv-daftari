import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/core/money/money_input.dart';
import 'package:sotuv_daftari/domain/entities/debt_payment.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/reports/debts.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';
import 'package:sotuv_daftari/features/records/presentation/record_form.dart';

enum PaymentIssue { amountMissing, amountInvalid, amountTooLarge, saleNotOwed }

final class PaymentFormState extends RecordFormState<PaymentFormState> {
  const PaymentFormState({
    this.amount = '',
    this.date,
    this.status = const FormStatus(),
  });

  /// As typed.
  final String amount;

  /// `null` = today.
  final CalendarDate? date;
  @override
  final FormStatus status;

  @override
  PaymentFormState withStatus(FormStatus status) =>
      PaymentFormState(amount: amount, date: date, status: status);

  PaymentFormState copyWith({String? amount, CalendarDate? Function()? date}) =>
      PaymentFormState(
        amount: amount ?? this.amount,
        date: date == null ? this.date : date(),
        status: status,
      );

  @override
  List<Object?> get props => [amount, date, status];
}

/// A payment towards one owed sale (spec §5.6: partial payment or "fully
/// paid" — the amount starts at what is still owed), or [editing] an
/// existing payment. Dated on or after the sale, in an open month.
class PaymentFormCubit extends Cubit<PaymentFormState>
    with RecordFormWrites<PaymentFormState> {
  PaymentFormCubit({
    required this._book,
    required this._payments,
    required this._clock,
    required this.saleId,
    this.editing,
    PaymentFormState? draft,
    String decimalSeparator = ',',
  }) : super(const PaymentFormState()) {
    final payment = editing;
    final start = payment != null
        ? PaymentFormState(
            amount: _text(payment.amount, decimalSeparator),
            date: payment.date,
          )
        : draft?.withStatus(const FormStatus()) ??
              PaymentFormState(amount: _text(owed, decimalSeparator));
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

  /// The owed sale this payment belongs to.
  final int saleId;

  /// The payment this form changes; `null` for a new one.
  final DebtPayment? editing;

  BookData? get _data => _book.state.data;

  bool get isEditing => editing != null;

  CalendarDate get today => CalendarDate.fromDateTime(_clock.now());

  CalendarDate get date => state.date ?? today;

  /// The sale as the book has it now (`null` once deleted).
  Sale? get sale {
    for (final s in _data?.book.sales ?? const <Sale>[]) {
      if (s.id == saleId) return s;
    }
    return null;
  }

  /// The sale's debt now; `null` when it isn't owed (any more).
  DebtStatus? get debt {
    final data = _data;
    if (data == null) return null;
    for (final d in data.debtsOf(today)) {
      if (d.sale.id == saleId) return d;
    }
    return null;
  }

  /// What the sale still owes, without the edited payment.
  Money get owed {
    final d = debt;
    if (d == null) return Money.zero;
    final paid = d.paid - (editing?.amount ?? Money.zero);
    return Money.max(d.total - paid, Money.zero);
  }

  bool get allowsDecimals =>
      (_data?.currency.allowsDecimals ?? false) ||
      _hasFraction(owed) ||
      _hasFraction(editing?.amount);

  static bool _hasFraction(Money? amount) =>
      amount != null && amount.minorUnits % Money.minorPerMajor != 0;

  String _text(Money amount, String decimalSeparator) => moneyInputText(
    amount,
    allowDecimals: allowsDecimals,
    decimalSeparator: decimalSeparator,
  );

  bool isSelectableDate(CalendarDate day) => isRecordDateAllowed(
    day,
    today,
    reopenedMonth: _data?.settings.reopenedMonth,
    earliest: sale?.date,
  );

  void typeAmount(String text) => emitEdited(state.copyWith(amount: text));

  void setDate(CalendarDate day) => emitEdited(
    state.copyWith(date: () => day == today && !isEditing ? null : day),
  );

  Money? get _amount =>
      parseMoneyInput(state.amount, allowDecimals: allowsDecimals);

  List<PaymentIssue> issues() {
    if (debt == null) return const [PaymentIssue.saleNotOwed];
    final amount = _amount;
    return [
      if (state.amount.trim().isEmpty)
        PaymentIssue.amountMissing
      else if (amount == null || !amount.isPositive)
        PaymentIssue.amountInvalid
      else if (amount > owed)
        PaymentIssue.amountTooLarge,
    ];
  }

  Future<FormOutcome?> save() async {
    if (issues().isNotEmpty) {
      showProblems();
      return null;
    }
    final amount = _amount!;
    final old = editing;
    return runWrite(FormBusy.saving, () async {
      if (old != null) {
        await _payments.update(old.id, amount: amount, date: date);
        return FormOutcome(
          OutcomeKind.changed,
          () => _payments.update(old.id, amount: old.amount, date: old.date),
        );
      }
      final added = await _payments.add(
        saleId: saleId,
        amount: amount,
        date: date,
      );
      return FormOutcome(OutcomeKind.added, () => _payments.delete([added.id]));
    });
  }

  Future<FormOutcome?> delete() async {
    final old = editing;
    if (old == null) return null;
    return runWrite(FormBusy.deleting, () async {
      final removed = await _payments.delete([old.id]);
      return FormOutcome(
        OutcomeKind.deleted,
        () => _payments.undoDelete(removed),
      );
    });
  }
}
