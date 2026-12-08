import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/backup/backup_controller.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/app_format.dart';
import 'package:sotuv_daftari/app/today/today_cubit.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/features/backup/presentation/backup_actions.dart';
import 'package:sotuv_daftari/features/backup/presentation/backup_cubit.dart';
import 'package:sotuv_daftari/features/backup/presentation/restore_preview_sheet.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Backup and restore (spec §5.10, §10), from Settings: when the last backup
/// was made, "Save a backup" (share sheet), "Restore from a file", and the
/// data from before the last restore when the app kept a copy.
class BackupScreen extends StatelessWidget {
  const BackupScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => BackupCubit(context.read<BackupController>()),
    child: const _BackupView(),
  );
}

class _BackupView extends StatelessWidget {
  const _BackupView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = context.watch<BookCubit>().state.data;
    final today = context.watch<TodayCubit>().state;
    final state = context.watch<BackupCubit>().state;
    final controller = context.read<BackupController>();
    final c = context.colors;
    final format = data == null ? null : AppFormat.of(context, data);
    final last = data?.settings.lastBackupAt;
    final issue = state.issue;

    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        children: [
          ScreenHeader(l10n.sectionBackup),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              0,
              AppSpacing.gutter,
              AppSpacing.s8,
            ),
            child: Text(
              l10n.backupIntro,
              style: context.type.callout.copyWith(color: c.textSecondary),
            ),
          ),
          AppListRow(
            label: l10n.backupLastLabel,
            value: last == null || format == null
                ? l10n.backupNever
                : format.date(CalendarDate.fromDateTime(last.toLocal()), today),
            divider: false,
          ),
          if (issue != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.s8,
                AppSpacing.gutter,
                0,
              ),
              child: AppBanner(
                tone: BannerTone.negative,
                message: backupIssueText(l10n, issue),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.s16,
              AppSpacing.gutter,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppButton(
                  label: l10n.backupSave,
                  icon: AppIcons.share,
                  loading: state.task == BackupTask.saving,
                  onPressed: state.busy ? null : () => _save(context),
                ),
                const SizedBox(height: AppSpacing.s12),
                AppButton.secondary(
                  label: l10n.backupRestore,
                  icon: AppIcons.restore,
                  loading: state.task == BackupTask.reading,
                  onPressed: state.busy ? null : () => _pick(context),
                ),
              ],
            ),
          ),
          ValueListenableBuilder<DateTime?>(
            valueListenable: controller.safetyCopyAt,
            builder: (context, savedAt, _) {
              if (savedAt == null || format == null) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s24),
                child: AppListRow(
                  icon: AppIcons.undo,
                  label: l10n.backupSafetyCopyRow,
                  value: format.dateTime(savedAt, today),
                  divider: false,
                  onTap: state.busy ? null : () => _putBack(context),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.s32),
        ],
      ),
    );
  }

  Future<void> _save(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final result = await context.read<BackupCubit>().save(
      shareTitle: l10n.backupShareTitle,
    );
    if (result == ExportResult.shared) {
      unawaited(AppHaptics.success());
      showMessageSnackBarOn(messenger, l10n.backupSaved);
    }
  }

  Future<void> _pick(BuildContext context) async {
    final cubit = context.read<BackupCubit>();
    final backup = await cubit.pick();
    if (backup == null || !context.mounted) return;
    await showRestorePreview(context, cubit: cubit, backup: backup);
  }

  Future<void> _putBack(BuildContext context) async {
    final cubit = context.read<BackupCubit>();
    final copy = await cubit.safetyCopy();
    if (copy == null || !context.mounted) return;
    await showRestorePreview(context, cubit: cubit, backup: copy);
  }
}
