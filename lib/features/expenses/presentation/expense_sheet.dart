import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/app_format.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/money/money_input.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/repositories/expense_repository.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';
import 'package:sotuv_daftari/features/expenses/presentation/expense_form_cubit.dart';
import 'package:sotuv_daftari/features/records/presentation/record_form.dart';
import 'package:sotuv_daftari/features/records/presentation/record_form_sheet.dart';
import 'package:sotuv_daftari/features/records/presentation/record_text.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

const String _newExpenseDraft = 'expense:new';

/// Opens the expense form: a new expense, or [editing] an existing one.
/// After Save or Delete a snackbar offers Undo.
Future<void> openExpenseSheet(BuildContext context, {Expense? editing}) {
  final drafts = context.read<FormDrafts>();
  final cubit = ExpenseFormCubit(
    book: context.read<BookCubit>(),
    expenses: context.read<ExpenseRepository>(),
    clock: context.read<Clock>(),
    editing: editing,
    draft: editing == null
        ? drafts.take<ExpenseFormState>(_newExpenseDraft)
        : null,
    decimalSeparator: decimalSeparatorOf(AppLocalizations.of(context)),
  );
  return showFormSheet(
    context,
    cubit: cubit,
    sheet: const ExpenseSheet(),
    draftKey: editing == null ? _newExpenseDraft : null,
  );
}

/// Amount, category, date, note — one screen, one Save (spec §6.1).
class ExpenseSheet extends StatefulWidget {
  const ExpenseSheet({super.key});

  @override
  State<ExpenseSheet> createState() => _ExpenseSheetState();
}

class _ExpenseSheetState extends State<ExpenseSheet> {
  late final ExpenseFormCubit _cubit = context.read<ExpenseFormCubit>();
  late final TextEditingController _amount = TextEditingController(
    text: _cubit.state.amount,
  );
  late final TextEditingController _note = TextEditingController(
    text: _cubit.state.note,
  );

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate(AppLocalizations l10n, BookData data) async {
    final picked = await pickRecordDate(
      context,
      current: _cubit.date,
      today: _cubit.today,
      hint: l10n.datePickerHint,
      reopenedMonth: data.settings.reopenedMonth,
    );
    if (picked != null) _cubit.setDate(picked);
  }

  Future<void> _finish(
    Future<FormOutcome?> write,
    String Function() summary,
  ) async {
    // The summary is taken first: a deleted record leaves the book.
    final name = summary();
    final outcome = await write;
    if (outcome == null || !mounted) return;
    unawaited(AppHaptics.success());
    Navigator.of(context).pop(SheetResult(outcome, name));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = context.watch<BookCubit>().state.data;
    if (data == null) return const SizedBox.shrink();
    final s = context.watch<ExpenseFormCubit>().state;
    final format = AppFormat.of(context, data);
    final issues = s.status.showErrors
        ? _cubit.issues()
        : const <ExpenseIssue>[];
    String summary() {
      final category = _cubit.categories
          .where((c) => c.id == s.categoryId)
          .firstOrNull;
      final amount = parseMoneyInput(
        s.amount,
        allowDecimals: _cubit.allowsDecimals,
      );
      return [
        if (category != null) expenseCategoryName(l10n, category),
        if (amount != null) format.money(amount),
      ].join(' · ');
    }

    return AppSheet(
      header: SheetTitle(
        _cubit.isEditing ? l10n.expenseEditTitle : l10n.expenseNewTitle,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FormProblemBanner(s.status),
          MoneyField(
            controller: _amount,
            symbol: format.currencySymbol,
            allowDecimals: _cubit.allowsDecimals,
            label: l10n.fieldAmount,
            hint: '0',
            autofocus: !_cubit.isEditing,
            errorText: issues.contains(ExpenseIssue.amountMissing)
                ? l10n.errorAmountMissing
                : issues.contains(ExpenseIssue.amountInvalid)
                ? l10n.amountInvalid
                : null,
            onChanged: _cubit.typeAmount,
          ),
          const SizedBox(height: AppSpacing.s16),
          FieldLabel(l10n.fieldCategory),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: [
              for (final category in _cubit.categories)
                AppChip(
                  label: expenseCategoryName(l10n, category),
                  selected: category.id == s.categoryId,
                  onTap: () => _cubit.pickCategory(category.id),
                ),
            ],
          ),
          if (issues.contains(ExpenseIssue.categoryMissing))
            FieldError(l10n.errorCategoryMissing),
          const SizedBox(height: AppSpacing.s12),
          RecordDateRow(
            date: _cubit.date,
            today: _cubit.today,
            format: format,
            onTap: () => _pickDate(l10n, data),
          ),
          const SizedBox(height: AppSpacing.s12),
          AppTextField(
            controller: _note,
            label: l10n.fieldNote,
            multiline: true,
            maxLength: TextLimits.note,
            onChanged: _cubit.typeNote,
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
