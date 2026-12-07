import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/format/app_format.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/features/records/presentation/record_form.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// What a record sheet pops with after a write: the outcome and the
/// record's name for the snackbar ("Delivery · 50 000 soʻm").
final class SheetResult {
  const SheetResult(this.outcome, this.summary);

  final FormOutcome outcome;
  final String summary;
}

/// Opens a record form [sheet] over [cubit] and, after a write, shows the
/// snackbar with Undo. A new record's form ([draftKey] set) keeps what was
/// typed when the sheet is dismissed, and starts from it next time.
Future<void> showFormSheet<C extends Cubit<S>, S extends RecordFormState<S>>(
  BuildContext context, {
  required C cubit,
  required Widget sheet,
  String? draftKey,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final drafts = context.read<FormDrafts>();
  final pristine = cubit.state.withStatus(const FormStatus());
  SheetResult? result;
  try {
    result = await showAppSheet<SheetResult>(
      context,
      // Provided as its own type: the sheet reads `context.read<C>()`.
      builder: (_) => BlocProvider<C>.value(value: cubit, child: sheet),
    );
  } finally {
    if (draftKey != null) {
      final now = cubit.state.withStatus(const FormStatus());
      if (result == null && now != pristine) {
        drafts.keep(draftKey, now);
      } else {
        drafts.drop(draftKey);
      }
    }
    // Undo goes to the repositories only: it works on a closed cubit.
    await cubit.close();
  }
  if (result != null) {
    showFormOutcome(messenger, l10n, result.outcome, result.summary);
  }
}

/// A sheet's title ("New expense").
class SheetTitle extends StatelessWidget {
  const SheetTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Semantics(header: true, child: Text(text, style: context.type.title2));
}

/// The database's refusal or a storage failure, above the fields.
class FormProblemBanner extends StatelessWidget {
  const FormProblemBanner(this.status, {super.key});

  final FormStatus status;

  @override
  Widget build(BuildContext context) {
    final problem = formProblem(AppLocalizations.of(context), status);
    if (problem == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s16),
      child: AppBanner(message: problem, tone: BannerTone.negative),
    );
  }
}

/// "Date — Today ›".
class RecordDateRow extends StatelessWidget {
  const RecordDateRow({
    required this.date,
    required this.today,
    required this.format,
    required this.onTap,
    super.key,
  });

  final CalendarDate date;
  final CalendarDate today;
  final AppFormat format;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppListRow(
    icon: AppIcons.date,
    label: format.l10n.fieldDate,
    value: format.date(date, today),
    padded: false,
    onTap: onTap,
  );
}

/// Save, and Delete next to it when the form edits a record.
class FormFooter extends StatelessWidget {
  const FormFooter({
    required this.status,
    required this.onSave,
    this.onDelete,
    super.key,
  });

  final FormStatus status;
  final VoidCallback onSave;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final save = AppButton(
      label: l10n.actionSave,
      loading: status.saving,
      onPressed: status.deleting ? null : onSave,
    );
    final delete = onDelete;
    if (delete == null) return save;
    return AppButtonBar(
      primary: save,
      secondary: AppButton.destructive(
        label: l10n.actionDelete,
        icon: AppIcons.delete,
        loading: status.deleting,
        onPressed: status.saving ? null : delete,
      ),
    );
  }
}
