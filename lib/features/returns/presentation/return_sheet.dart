import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/app_format.dart';
import 'package:sotuv_daftari/app/today/today_cubit.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/money/money_formatter.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/sale_return.dart';
import 'package:sotuv_daftari/domain/records/record_feed.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';
import 'package:sotuv_daftari/features/records/presentation/record_form.dart';
import 'package:sotuv_daftari/features/records/presentation/record_form_sheet.dart';
import 'package:sotuv_daftari/features/records/presentation/record_text.dart';
import 'package:sotuv_daftari/features/returns/presentation/return_form_cubit.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// A return from the sale [saleId], or [editing] an existing return.
Future<void> openReturnSheet(
  BuildContext context, {
  required int saleId,
  SaleReturn? editing,
}) {
  final drafts = context.read<FormDrafts>();
  final key = 'return:sale:$saleId';
  final cubit = ReturnFormCubit(
    book: context.read<BookCubit>(),
    returns: context.read<SaleReturnRepository>(),
    clock: context.read<Clock>(),
    saleId: saleId,
    editing: editing,
    draft: editing == null ? drafts.take<ReturnFormState>(key) : null,
  );
  return showFormSheet(
    context,
    cubit: cubit,
    sheet: const ReturnSheet(),
    draftKey: editing == null ? key : null,
  );
}

/// Quick add → "Return": pick the sale, then the return form.
Future<void> openReturnFromPicker(BuildContext context) async {
  final saleId = await showAppSheet<int>(
    context,
    builder: (_) => const _SalePickerSheet(),
  );
  if (saleId != null && context.mounted) {
    await openReturnSheet(context, saleId: saleId);
  }
}

/// The sale, how many pieces come back (at most what's left), what they
/// were sold for, the date and a note.
class ReturnSheet extends StatefulWidget {
  const ReturnSheet({super.key});

  @override
  State<ReturnSheet> createState() => _ReturnSheetState();
}

class _ReturnSheetState extends State<ReturnSheet> {
  late final ReturnFormCubit _cubit = context.read<ReturnFormCubit>();
  late final TextEditingController _note = TextEditingController(
    text: _cubit.state.note,
  );

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate(AppLocalizations l10n, BookData data) async {
    final picked = await pickRecordDate(
      context,
      current: _cubit.date,
      today: _cubit.today,
      hint: l10n.returnDatePickerHint,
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
    final s = context.watch<ReturnFormCubit>().state;
    final sale = _cubit.sale;
    if (data == null) return const SizedBox.shrink();
    final format = AppFormat.of(context, data);
    final today = _cubit.today;
    final issues = s.status.showErrors
        ? _cubit.issues()
        : const <ReturnIssue>[];
    final max = _cubit.maxQuantity;
    final productName = sale == null
        ? ''
        : data.catalog.product(sale.productId)?.name ?? '';
    final summary = '$productName × ${groupDigits('${s.quantity}', '\u00A0')}';
    return AppSheet(
      header: SheetTitle(
        _cubit.isEditing ? l10n.returnEditTitle : l10n.returnNewTitle,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FormProblemBanner(s.status),
          if (sale != null)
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
                  subtitle: [details, ?sale.customerName].join(' · '),
                  amount: format.money(sale.total),
                  divider: false,
                );
              },
            ),
          const SizedBox(height: AppSpacing.s12),
          if (max == 0)
            AppBanner(
              tone: BannerTone.negative,
              message: l10n.errorNothingToReturn,
            )
          else ...[
            FieldLabel(l10n.returnQuantityLabel(format.pieces(max))),
            QuantityStepper(
              value: s.quantity,
              max: max,
              onChanged: _cubit.setQuantity,
            ),
            if (issues.contains(ReturnIssue.tooMany))
              FieldError(l10n.errorReturnTooMany(format.pieces(max))),
            AmountLine(
              label: l10n.returnValueLabel,
              value: format.money(_cubit.value),
              detail: sale != null && sale.isOwed
                  ? l10n.returnReducesDebt(sale.customerName ?? '')
                  : null,
            ),
          ],
          const SizedBox(height: AppSpacing.s12),
          RecordDateRow(
            date: _cubit.date,
            today: today,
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

/// "Which sale?": sales with pieces that can still come back, newest
/// first, searchable by product, code, customer or note.
class _SalePickerSheet extends StatefulWidget {
  const _SalePickerSheet();

  @override
  State<_SalePickerSheet> createState() => _SalePickerSheetState();
}

class _SalePickerSheetState extends State<_SalePickerSheet> {
  /// Rows shown at once; searching finds older sales.
  static const int _shown = 50;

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
    final returnable = [
      for (final e in data.records.entries)
        if (e is SaleEntry && e.returnedQuantity < e.sale.quantity) e,
    ];
    final matches = filterRecords(
      returnable,
      RecordFilter(query: _query),
      products: data.book.products,
      categories: const [],
      categoryName: (_) => '',
    ).cast<SaleEntry>();
    final shown = matches.take(_shown).toList();
    return AppSheet(
      header: SheetTitle(l10n.salePickerTitle),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSearchField(
            controller: _search,
            hint: l10n.historySearchHint,
            onChanged: (text) => setState(() => _query = text),
          ),
          const SizedBox(height: AppSpacing.s8),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s16),
              child: Text(
                l10n.pickerNoResults,
                style: context.type.callout.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ),
          for (final (i, e) in shown.indexed)
            Builder(
              builder: (context) {
                final (title, details) = describeSale(
                  e.sale,
                  data,
                  format,
                  today,
                );
                return RecordRow(
                  icon: AppIcons.sold,
                  title: title,
                  subtitle: [
                    details,
                    ?e.sale.customerName,
                    if (e.returnedQuantity > 0)
                      l10n.saleReturnedCount(format.pieces(e.returnedQuantity)),
                  ].join(' · '),
                  amount: format.money(e.sale.total),
                  divider: i < shown.length - 1,
                  onTap: () => Navigator.of(context).pop(e.sale.id),
                );
              },
            ),
          if (matches.length > shown.length)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
              child: Text(
                l10n.salePickerMore,
                style: context.type.callout.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.s16),
        ],
      ),
    );
  }
}
