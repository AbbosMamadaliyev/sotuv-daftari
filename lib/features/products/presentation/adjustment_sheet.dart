import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/app_format.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/format/month_title.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';
import 'package:sotuv_daftari/features/products/presentation/adjustment_form_cubit.dart';
import 'package:sotuv_daftari/features/records/presentation/record_form.dart';
import 'package:sotuv_daftari/features/records/presentation/record_form_sheet.dart';
import 'package:sotuv_daftari/features/records/presentation/record_text.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// A stock correction of [productId], or [editing] an existing one.
Future<void> openAdjustmentSheet(
  BuildContext context, {
  required int productId,
  StockAdjustment? editing,
}) {
  final drafts = context.read<FormDrafts>();
  final key = 'adjustment:product:$productId';
  final cubit = AdjustmentFormCubit(
    book: context.read<BookCubit>(),
    adjustments: context.read<StockAdjustmentRepository>(),
    clock: context.read<Clock>(),
    productId: productId,
    editing: editing,
    draft: editing == null ? drafts.take<AdjustmentFormState>(key) : null,
  );
  return showFormSheet(
    context,
    cubit: cubit,
    sheet: const AdjustmentSheet(),
    draftKey: editing == null ? key : null,
  );
}

/// The product and its stock, the reason, the counted (recount) or
/// written-off pieces, what that's worth at cost, the date and a note.
class AdjustmentSheet extends StatefulWidget {
  const AdjustmentSheet({super.key});

  @override
  State<AdjustmentSheet> createState() => _AdjustmentSheetState();
}

class _AdjustmentSheetState extends State<AdjustmentSheet> {
  late final AdjustmentFormCubit _cubit = context.read<AdjustmentFormCubit>();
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
      hint: l10n.datePickerHint,
      reopenedMonth: data.settings.reopenedMonth,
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
    final s = context.watch<AdjustmentFormCubit>().state;
    if (data == null) return const SizedBox.shrink();
    final format = AppFormat.of(context, data);
    final c = context.colors;
    final today = _cubit.today;
    final date = _cubit.date;
    final name = data.catalog.product(_cubit.productId)?.name ?? '';
    final stock = _cubit.stockBefore(date);
    final delta = _cubit.delta;
    final value = _cubit.value;
    final issues = s.status.showErrors
        ? _cubit.issues()
        : const <AdjustmentIssue>[];
    final summary = '$name · ${format.piecesDelta(delta)}';
    return AppSheet(
      header: SheetTitle(
        _cubit.isEditing ? l10n.adjustmentEditTitle : l10n.adjustmentNewTitle,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FormProblemBanner(s.status),
          Text(name, style: context.type.headline),
          Text(
            date == today
                ? l10n.inStockCount(format.pieces(stock))
                : l10n.inStockOn(
                    format.date(date, today),
                    format.pieces(stock),
                  ),
            style: context.type.callout.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: AppSpacing.s16),
          FieldLabel(l10n.fieldReason),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: [
              for (final reason in AdjustmentReason.values)
                AppChip(
                  label: capitalizeFirst(adjustmentReasonText(l10n, reason)),
                  selected: reason == s.reason,
                  onTap: () => _cubit.pickReason(reason),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          if (s.isRecount) ...[
            FieldLabel(l10n.adjustmentCountedLabel),
            QuantityStepper(
              value: _cubit.countedShown,
              min: 0,
              onChanged: _cubit.setCounted,
            ),
          ] else ...[
            FieldLabel(l10n.adjustmentRemovedLabel),
            QuantityStepper(value: s.removed, onChanged: _cubit.setRemoved),
            if (s.removed > stock)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s12),
                child: AppBanner(
                  tone: BannerTone.warning,
                  message: stock > 0
                      ? l10n.adjustmentMoreThanStock(format.pieces(stock))
                      : l10n.adjustmentNoStock,
                ),
              ),
          ],
          AmountLine(
            label: l10n.adjustmentChangeLabel,
            value: delta == 0
                ? l10n.adjustmentNoChange
                : format.piecesDelta(delta),
            detail: value == null || delta == 0
                ? null
                : delta < 0
                ? l10n.adjustmentLossValue(format.money(-value))
                : l10n.adjustmentGainValue(format.money(value)),
          ),
          if (issues.contains(AdjustmentIssue.noChange))
            FieldError(l10n.errorAdjustmentNoChange),
          if (_cubit.hasNoCost) ...[
            const SizedBox(height: AppSpacing.s12),
            AppBanner(icon: AppIcons.info, message: l10n.adjustmentOpeningHint),
          ],
          const SizedBox(height: AppSpacing.s12),
          RecordDateRow(
            date: date,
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
