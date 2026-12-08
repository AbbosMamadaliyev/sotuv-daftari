import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/backup/backup_controller.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/app_format.dart';
import 'package:sotuv_daftari/app/today/today_cubit.dart';
import 'package:sotuv_daftari/data/backup/backup_format.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/features/backup/presentation/backup_cubit.dart';
import 'package:sotuv_daftari/features/records/presentation/record_form_sheet.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Shows what [backup] holds and asks before replacing the book with it
/// (spec §4.5, §10). Closes only through its buttons; while the restore
/// runs nothing can be touched. A successful restore takes the app back to
/// Home, so the sheet only closes itself on Cancel or a failure.
Future<void> showRestorePreview(
  BuildContext context, {
  required BackupCubit cubit,
  required Backup backup,
}) => showAppSheet<void>(
  context,
  dismissible: false,
  builder: (_) => BlocProvider.value(
    value: cubit,
    child: RestorePreviewSheet(backup: backup),
  ),
);

class RestorePreviewSheet extends StatelessWidget {
  const RestorePreviewSheet({required this.backup, super.key});

  final Backup backup;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = context.watch<BookCubit>().state.data;
    final today = context.watch<TodayCubit>().state;
    final restoring = context.select(
      (BackupCubit c) => c.state.task == BackupTask.restoring,
    );
    if (data == null) return const SizedBox.shrink();
    final format = AppFormat.of(context, data);
    final phoneHasData =
        data.book.products.isNotEmpty || data.book.recordCount > 0;
    final range = backup.dateRange;
    final settings = backup.settings;
    final putBack = backup.kind == BackupKind.safetyCopy;

    Widget row(String label, String value, {bool divider = true}) =>
        AppListRow(label: label, value: value, padded: false, divider: divider);

    return PopScope(
      canPop: !restoring,
      child: AppSheet(
        header: SheetTitle(
          putBack ? l10n.restorePutBackTitle : l10n.restoreTitle,
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            row(l10n.restoreSavedAt, format.dateTime(backup.exportedAt, today)),
            row(l10n.tabProducts, format.count(backup.book.products.length)),
            row(l10n.restoreRecords, format.count(backup.book.recordCount)),
            if (range != null)
              row(
                l10n.restoreDates,
                l10n.restoreDateRange(
                  format.calendarDate(range.$1, today),
                  format.calendarDate(range.$2, today),
                ),
              ),
            row(
              l10n.restoreCurrency,
              '${settings.currencySymbol} (${settings.currencyCode})',
              divider: false,
            ),
            if (phoneHasData) ...[
              const SizedBox(height: AppSpacing.s12),
              AppBanner(
                tone: BannerTone.warning,
                message: l10n.restoreReplaceWarning,
              ),
            ],
            const SizedBox(height: AppSpacing.s8),
          ],
        ),
        footer: AppButtonBar(
          primary: AppButton.destructive(
            label: l10n.restoreAction,
            loading: restoring,
            onPressed: () => _restore(context),
          ),
          secondary: AppButton.secondary(
            label: l10n.actionCancel,
            onPressed: restoring ? null : () => Navigator.of(context).pop(),
          ),
        ),
      ),
    );
  }

  Future<void> _restore(BuildContext context) async {
    final navigator = Navigator.of(context);
    final result = await context.read<BackupCubit>().restore(backup);
    // Restored: the app has started over on Home and this sheet is gone.
    if (result != RestoreResult.restored && result != RestoreResult.busy) {
      if (navigator.mounted) navigator.pop();
    }
  }
}
