import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';
import 'package:sotuv_daftari/features/records/presentation/record_form.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

final class _State extends RecordFormState<_State> {
  const _State({this.text = '', this.status = const FormStatus()});

  final String text;
  @override
  final FormStatus status;

  @override
  _State withStatus(FormStatus status) => _State(text: text, status: status);

  @override
  List<Object?> get props => [text, status];
}

final class _Cubit extends Cubit<_State> with RecordFormWrites<_State> {
  _Cubit() : super(const _State());

  void type(String text) =>
      emitEdited(_State(text: text, status: state.status));
}

CalendarDate d(int y, int m, int day) => CalendarDate(y, m, day);

void main() {
  group('writes', () {
    test('a refusal is kept until a field changes', () async {
      final cubit = _Cubit();
      addTearDown(cubit.close);
      final result = await cubit.runWrite<int>(
        FormBusy.saving,
        () async => throw const WriteRejected(WriteRejection.monthLocked),
      );
      expect(result, isNull);
      expect(
        cubit.state.status,
        const FormStatus(
          showErrors: true,
          rejection: WriteRejection.monthLocked,
        ),
      );
      cubit.type('a');
      expect(cubit.state.status, const FormStatus(showErrors: true));
    });

    test('another failure says nothing was written', () async {
      final cubit = _Cubit();
      addTearDown(cubit.close);
      await cubit.runWrite<void>(
        FormBusy.deleting,
        () async => throw StateError('disk'),
      );
      expect(cubit.state.status.failed, isTrue);
      expect(cubit.state.status.isBusy, isFalse);
    });

    test('a second tap while writing does nothing', () async {
      final cubit = _Cubit();
      addTearDown(cubit.close);
      var writes = 0;
      final first = cubit.runWrite(FormBusy.saving, () async {
        writes++;
        await Future<void>.delayed(Duration.zero);
        return 1;
      });
      expect(cubit.state.status.saving, isTrue);
      expect(await cubit.runWrite(FormBusy.saving, () async => 2), isNull);
      expect(await first, 1);
      expect(writes, 1);
      expect(cubit.state.status, const FormStatus());
    });

    test('problems show after the first Save', () {
      final cubit = _Cubit();
      addTearDown(cubit.close);
      cubit.showProblems();
      expect(cubit.state.status.showErrors, isTrue);
    });
  });

  test('banner text for a refusal or failure', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('uz'));
    expect(formProblem(l10n, const FormStatus()), isNull);
    expect(
      formProblem(l10n, const FormStatus(failed: true)),
      l10n.errorSaveFailed,
    );
    expect(
      formProblem(
        l10n,
        const FormStatus(rejection: WriteRejection.paymentTooLarge),
      ),
      l10n.errorPaymentTooLargeNow,
    );
    expect(decimalSeparatorOf(l10n), ',');
  });

  test('record dates: open months, not ahead, within the bounds', () {
    final today = d(2026, 12, 7);
    expect(isRecordDateAllowed(today, today), isTrue);
    expect(isRecordDateAllowed(d(2026, 12, 8), today), isFalse);
    expect(isRecordDateAllowed(d(2026, 11, 30), today), isFalse);
    expect(
      isRecordDateAllowed(
        d(2026, 11, 30),
        today,
        reopenedMonth: YearMonth(2026, 11),
      ),
      isTrue,
    );
    expect(
      isRecordDateAllowed(d(2026, 12, 2), today, earliest: d(2026, 12, 3)),
      isFalse,
    );
    expect(
      isRecordDateAllowed(d(2026, 12, 5), today, latest: d(2026, 12, 4)),
      isFalse,
    );
  });

  test('prefilled amounts: grouped, decimals only where allowed', () {
    String text(Money amount, {bool decimals = false}) =>
        moneyInputText(amount, allowDecimals: decimals, decimalSeparator: ',');
    expect(text(const Money.major(15000)), '15\u00A0000');
    expect(text(const Money(1250)), '');
    expect(text(const Money(1250), decimals: true), '12,50');
    expect(text(const Money(105), decimals: true), '1,05');
  });

  test('drafts are taken once and only with the right type', () {
    final drafts = FormDrafts()..keep('a', const _State(text: 'x'));
    expect(drafts.take<String>('a'), isNull);
    drafts.keep('a', const _State(text: 'x'));
    expect(drafts.take<_State>('a'), const _State(text: 'x'));
    expect(drafts.take<_State>('a'), isNull);
    drafts
      ..keep('b', const _State())
      ..drop('b');
    expect(drafts.take<_State>('b'), isNull);
  });
}
