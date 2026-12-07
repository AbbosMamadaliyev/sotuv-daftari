import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/app_format.dart';
import 'package:sotuv_daftari/app/today/today_cubit.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/core/money/money_input.dart';
import 'package:sotuv_daftari/core/text/name_key.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/debt_payment.dart';
import 'package:sotuv_daftari/domain/reports/owed.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';
import 'package:sotuv_daftari/features/owed/presentation/lump_sum_cubit.dart';
import 'package:sotuv_daftari/features/owed/presentation/payment_form_cubit.dart';
import 'package:sotuv_daftari/features/records/presentation/record_form.dart';
import 'package:sotuv_daftari/features/records/presentation/record_form_sheet.dart';
import 'package:sotuv_daftari/features/records/presentation/record_text.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// A payment towards one owed sale, or [editing] an existing payment.
Future<void> openPaymentSheet(
  BuildContext context, {
  required int saleId,
  DebtPayment? editing,
}) {
  final drafts = context.read<FormDrafts>();
  final key = 'payment:sale:$saleId';
  final cubit = PaymentFormCubit(
    book: context.read<BookCubit>(),
    payments: context.read<DebtPaymentRepository>(),
    clock: context.read<Clock>(),
    saleId: saleId,
    editing: editing,
    draft: editing == null ? drafts.take<PaymentFormState>(key) : null,
    decimalSeparator: decimalSeparatorOf(AppLocalizations.of(context)),
  );
  return showFormSheet(
    context,
    cubit: cubit,
    sheet: const PaymentSheet(),
    draftKey: editing == null ? key : null,
  );
}

/// A customer's payment towards everything they owe (spec §4.7.6).
Future<void> openLumpSumSheet(BuildContext context, String customerKey) {
  final drafts = context.read<FormDrafts>();
  final key = 'payment:customer:$customerKey';
  final cubit = LumpSumCubit(
    book: context.read<BookCubit>(),
    payments: context.read<DebtPaymentRepository>(),
    clock: context.read<Clock>(),
    customerKey: customerKey,
    draft: drafts.take<LumpSumState>(key),
    decimalSeparator: decimalSeparatorOf(AppLocalizations.of(context)),
  );
  return showFormSheet(
    context,
    cubit: cubit,
    sheet: const LumpSumSheet(),
    draftKey: key,
  );
}

/// Quick add → "Payment": pick who paid, then their payment form.
Future<void> openCustomerPayment(BuildContext context) async {
  final key = await showAppSheet<String>(
    context,
    builder: (_) => const _CustomerPickerSheet(),
  );
  if (key != null && context.mounted) await openLumpSumSheet(context, key);
}

/// The sale, what it still owes, the amount (it starts at everything still
/// owed: "fully paid" is one tap) and the date.
class PaymentSheet extends StatefulWidget {
  const PaymentSheet({super.key});

  @override
  State<PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<PaymentSheet> {
  late final PaymentFormCubit _cubit = context.read<PaymentFormCubit>();
  late final TextEditingController _amount = TextEditingController(
    text: _cubit.state.amount,
  );

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDate(AppLocalizations l10n, BookData data) async {
    final picked = await pickRecordDate(
      context,
      current: _cubit.date,
      today: _cubit.today,
      hint: l10n.paymentDatePickerHint,
      reopenedMonth: data.settings.reopenedMonth,
      earliest: _cubit.sale?.date,
    );
    if (picked != null) _cubit.setDate(picked);
  }

  Future<void> _finish(Future<FormOutcome?> write, String summary) async {
    final outcome = await write;
    if (outcome == null || !mounted) return;
    unawaited(AppHaptics.success());
    Navigator.of(context).pop(SheetResult(outcome, summary));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = context.watch<BookCubit>().state.data;
    final s = context.watch<PaymentFormCubit>().state;
    final sale = _cubit.sale;
    if (data == null) return const SizedBox.shrink();
    final format = AppFormat.of(context, data);
    final today = _cubit.today;
    final issues = s.status.showErrors
        ? _cubit.issues()
        : const <PaymentIssue>[];
    final debt = _cubit.debt;
    final customer = sale?.customerName ?? '';
    final typed = s.amount.trim().isEmpty
        ? null
        : format.money(
            parseMoneyInput(s.amount, allowDecimals: _cubit.allowsDecimals) ??
                Money.zero,
          );
    final summary = [customer, ?typed].join(' · ');
    return AppSheet(
      header: SheetTitle(
        _cubit.isEditing
            ? l10n.paymentEditTitle
            : l10n.paymentFromTitle(customer),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FormProblemBanner(s.status),
          if (issues.contains(PaymentIssue.saleNotOwed))
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s16),
              child: AppBanner(
                message: l10n.errorSaleNotOwed,
                tone: BannerTone.negative,
              ),
            ),
          if (sale != null) ...[
            Builder(
              builder: (context) {
                final (title, details) = describeSale(
                  sale,
                  data,
                  format,
                  today,
                );
                return RecordRow(
                  icon: AppIcons.sold,
                  title: title,
                  subtitle: details,
                  amount: format.money(debt?.total ?? sale.total),
                  divider: false,
                );
              },
            ),
            AmountLine(
              label: _cubit.isEditing
                  ? l10n.paymentOwedWithout
                  : l10n.paymentStillOwed,
              value: format.money(_cubit.owed),
            ),
            const SizedBox(height: AppSpacing.s16),
          ],
          MoneyField(
            controller: _amount,
            symbol: format.currencySymbol,
            allowDecimals: _cubit.allowsDecimals,
            label: l10n.fieldAmountPaid,
            hint: '0',
            errorText: issues.contains(PaymentIssue.amountMissing)
                ? l10n.errorAmountMissing
                : issues.contains(PaymentIssue.amountInvalid)
                ? l10n.amountInvalid
                : issues.contains(PaymentIssue.amountTooLarge)
                ? l10n.errorPaymentTooLarge(format.money(_cubit.owed))
                : null,
            onChanged: _cubit.typeAmount,
          ),
          const SizedBox(height: AppSpacing.s12),
          RecordDateRow(
            date: _cubit.date,
            today: today,
            format: format,
            onTap: () => _pickDate(l10n, data),
          ),
          const SizedBox(height: AppSpacing.s16),
        ],
      ),
      footer: FormFooter(
        status: s.status,
        onSave: () => _finish(_cubit.save(), summary),
        onDelete: _cubit.isEditing
            ? () => _finish(_cubit.delete(), summary)
            : null,
      ),
    );
  }
}

/// What the customer owes, the amount (it starts at all of it) and the
/// date; a larger amount is capped, and the form says so.
class LumpSumSheet extends StatefulWidget {
  const LumpSumSheet({super.key});

  @override
  State<LumpSumSheet> createState() => _LumpSumSheetState();
}

class _LumpSumSheetState extends State<LumpSumSheet> {
  late final LumpSumCubit _cubit = context.read<LumpSumCubit>();
  late final TextEditingController _amount = TextEditingController(
    text: _cubit.state.amount,
  );

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDate(AppLocalizations l10n, BookData data) async {
    final picked = await pickRecordDate(
      context,
      current: _cubit.date,
      today: _cubit.today,
      hint: l10n.paymentDatePickerHint,
      reopenedMonth: data.settings.reopenedMonth,
      earliest: _cubit.customer?.since,
    );
    if (picked != null) _cubit.setDate(picked);
  }

  Future<void> _save(String name, AppFormat format) async {
    final saved = await _cubit.save();
    if (saved == null || !mounted) return;
    final (outcome, applied) = saved;
    unawaited(AppHaptics.success());
    Navigator.of(
      context,
    ).pop(SheetResult(outcome, '$name · ${format.money(applied)}'));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = context.watch<BookCubit>().state.data;
    final s = context.watch<LumpSumCubit>().state;
    if (data == null) return const SizedBox.shrink();
    final format = AppFormat.of(context, data);
    final customer = _cubit.customer;
    final name = customer?.name ?? '';
    final issues = s.status.showErrors
        ? _cubit.issues()
        : const <LumpSumIssue>[];
    final owed = _cubit.owedOn(_cubit.date);
    final unapplied = _cubit.unapplied;
    return AppSheet(
      header: SheetTitle(l10n.paymentFromTitle(name)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FormProblemBanner(s.status),
          if (issues.contains(LumpSumIssue.nothingOwed))
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s16),
              child: AppBanner(
                message: l10n.errorNothingOwedOnDate,
                tone: BannerTone.negative,
              ),
            ),
          AmountLine(label: l10n.customerOwes, value: format.money(owed)),
          const SizedBox(height: AppSpacing.s16),
          MoneyField(
            controller: _amount,
            symbol: format.currencySymbol,
            allowDecimals: _cubit.allowsDecimals,
            label: l10n.fieldAmountPaid,
            hint: '0',
            errorText: issues.contains(LumpSumIssue.amountMissing)
                ? l10n.errorAmountMissing
                : issues.contains(LumpSumIssue.amountInvalid)
                ? l10n.amountInvalid
                : null,
            onChanged: _cubit.typeAmount,
          ),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s4),
            child: Text(
              l10n.lumpSumHint,
              style: context.type.callout.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ),
          if (!unapplied.isZero && !owed.isZero) ...[
            const SizedBox(height: AppSpacing.s12),
            AppBanner(
              tone: BannerTone.warning,
              message: l10n.lumpSumCapped(format.money(owed)),
            ),
          ],
          const SizedBox(height: AppSpacing.s12),
          RecordDateRow(
            date: _cubit.date,
            today: _cubit.today,
            format: format,
            onTap: () => _pickDate(l10n, data),
          ),
          const SizedBox(height: AppSpacing.s16),
        ],
      ),
      footer: FormFooter(status: s.status, onSave: () => _save(name, format)),
    );
  }
}

/// "Who paid?": customers who owe something, searchable.
class _CustomerPickerSheet extends StatefulWidget {
  const _CustomerPickerSheet();

  @override
  State<_CustomerPickerSheet> createState() => _CustomerPickerSheetState();
}

class _CustomerPickerSheetState extends State<_CustomerPickerSheet> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = context.watch<BookCubit>().state.data;
    if (data == null) return const SizedBox.shrink();
    final format = AppFormat.of(context, data);
    final today = context.watch<TodayCubit>().state;
    final query = nameKey(_query);
    final customers = [
      for (final c in owedCustomers(data.debtsOf(today)))
        if (!c.outstanding.isZero && (query.isEmpty || c.key.contains(query)))
          c,
    ];
    return AppSheet(
      header: SheetTitle(l10n.customerPickerTitle),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSearchField(
            controller: _search,
            hint: l10n.customerSearchHint,
            onChanged: (text) => setState(() => _query = text),
          ),
          const SizedBox(height: AppSpacing.s8),
          if (customers.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s16),
              child: Text(
                l10n.pickerNoResults,
                style: context.type.callout.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ),
          for (final (i, c) in customers.indexed)
            AppListRow(
              icon: AppIcons.customer,
              label: c.name,
              value: format.money(c.outstanding),
              padded: false,
              divider: i < customers.length - 1,
              onTap: () => Navigator.of(context).pop(c.key),
            ),
          const SizedBox(height: AppSpacing.s16),
        ],
      ),
    );
  }
}
