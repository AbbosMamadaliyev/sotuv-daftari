import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/repositories/expense_repository.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';
import 'package:sotuv_daftari/features/expenses/presentation/category_form_cubit.dart';
import 'package:sotuv_daftari/features/records/presentation/record_form_sheet.dart';
import 'package:sotuv_daftari/features/records/presentation/record_text.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Expense categories (spec §5.5): rename, add, move to the archive and
/// restore. Archived ones keep their expenses and aren't offered for new
/// ones; the last active category can't be archived (§4.7.13).
class ExpenseCategoriesScreen extends StatelessWidget {
  const ExpenseCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = context.watch<BookCubit>().state.data;
    final categories =
        data?.book.expenseCategories ?? const <ExpenseCategory>[];
    final active = [
      for (final c in categories)
        if (!c.isArchived) c,
    ];
    final archived = [
      for (final c in categories)
        if (c.isArchived) c,
    ];
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        children: [
          ScreenHeader(
            l10n.expenseCategoriesTitle,
            actions: [
              IconButton(
                tooltip: l10n.categoryAddAction,
                onPressed: () => _openForm(context),
                icon: Icon(AppIcons.add, color: context.colors.accent),
              ),
            ],
          ),
          for (final (i, c) in active.indexed)
            AppListRow(
              label: expenseCategoryName(l10n, c),
              icon: AppIcons.expense,
              trailingIcon: AppIcons.edit,
              divider: i < active.length - 1,
              onTap: () => _openForm(context, editing: c),
            ),
          if (archived.isNotEmpty) ...[
            ListHeader(l10n.filterArchived),
            for (final (i, c) in archived.indexed)
              AppListRow(
                label: expenseCategoryName(l10n, c),
                icon: AppIcons.archive,
                value: l10n.productRestore,
                trailingIcon: AppIcons.undo,
                divider: i < archived.length - 1,
                onTap: () => _restore(context, c),
              ),
          ],
          const SizedBox(height: AppSpacing.s32),
        ],
      ),
    );
  }

  Future<void> _restore(BuildContext context, ExpenseCategory category) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<ExpenseRepository>().setCategoryArchived(
        category.id,
        archived: false,
      );
      unawaited(AppHaptics.success());
      showMessageSnackBarOn(
        messenger,
        l10n.productRestoredMessage(expenseCategoryName(l10n, category)),
      );
    } on Object catch (error) {
      debugPrint('[categories] restore failed: $error');
      showMessageSnackBarOn(messenger, l10n.errorSaveGeneric);
    }
  }

  Future<void> _openForm(
    BuildContext context, {
    ExpenseCategory? editing,
  }) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final expenses = context.read<ExpenseRepository>();
    final cubit = CategoryFormCubit(
      expenses: expenses,
      editing: editing,
      initialName: editing == null ? '' : expenseCategoryName(l10n, editing),
    );
    final archived = await showAppSheet<bool>(
      context,
      builder: (_) =>
          BlocProvider.value(value: cubit, child: const _CategorySheet()),
    );
    await cubit.close();
    if (archived != true || editing == null) return;
    showUndoSnackBarOn(
      messenger,
      message: l10n.productArchivedMessage(expenseCategoryName(l10n, editing)),
      undoLabel: l10n.actionUndo,
      onUndo: () async {
        try {
          await expenses.setCategoryArchived(editing.id, archived: false);
        } on Object catch (error) {
          debugPrint('[categories] undo failed: $error');
          showMessageSnackBarOn(messenger, l10n.undoFailed);
        }
      },
    );
  }
}

/// Name, Save; an existing category also offers "Move to archive".
class _CategorySheet extends StatefulWidget {
  const _CategorySheet();

  @override
  State<_CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends State<_CategorySheet> {
  late final CategoryFormCubit _cubit = context.read<CategoryFormCubit>();
  late final TextEditingController _name = TextEditingController(
    text: _cubit.state.name,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!await _cubit.save() || !mounted) return;
    unawaited(AppHaptics.success());
    Navigator.of(context).pop(false);
  }

  Future<void> _archive() async {
    if (!await _cubit.archive() || !mounted) return;
    unawaited(AppHaptics.success());
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = context.watch<CategoryFormCubit>().state;
    final status = s.status;
    final rejection = status.rejection;
    final save = AppButton(
      label: l10n.actionSave,
      loading: status.saving,
      onPressed: status.deleting ? null : _save,
    );
    return AppSheet(
      header: SheetTitle(
        _cubit.isEditing ? l10n.categoryEditTitle : l10n.categoryNewTitle,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (rejection == WriteRejection.lastActiveCategory)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s16),
              child: AppBanner(
                message: l10n.errorLastActiveCategory,
                tone: BannerTone.negative,
              ),
            )
          else
            FormProblemBanner(status),
          AppTextField(
            controller: _name,
            label: l10n.fieldName,
            autofocus: true,
            maxLength: TextLimits.line,
            textInputAction: TextInputAction.done,
            errorText: status.showErrors && _cubit.nameMissing
                ? l10n.errorNameEmpty
                : null,
            onChanged: _cubit.typeName,
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: AppSpacing.s16),
        ],
      ),
      footer: _cubit.isEditing
          ? AppButtonBar(
              primary: save,
              secondary: AppButton.secondary(
                label: l10n.productArchive,
                icon: AppIcons.archive,
                loading: status.deleting,
                onPressed: status.saving ? null : _archive,
              ),
            )
          : save,
    );
  }
}
