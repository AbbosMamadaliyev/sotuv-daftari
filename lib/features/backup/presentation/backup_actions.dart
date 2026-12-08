import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/backup/backup_controller.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/features/backup/presentation/backup_cubit.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Plain words for a backup problem.
String backupIssueText(AppLocalizations l10n, BackupIssue issue) =>
    switch (issue) {
      BackupIssue.saveFailed => l10n.backupSaveFailed,
      BackupIssue.notBackup => l10n.backupNotBackup,
      BackupIssue.tooNew => l10n.backupTooNew,
      BackupIssue.damaged => l10n.backupDamaged,
      BackupIssue.restoreFailed => l10n.backupRestoreFailed,
      BackupIssue.safetyCopyFailed => l10n.backupSafetyCopyFailed,
      BackupIssue.safetyCopyUnreadable => l10n.backupSafetyCopyUnreadable,
    };

/// Plain words for a restore that didn't happen (`null` when it did).
String? restoreResultText(AppLocalizations l10n, RestoreResult result) =>
    switch (result) {
      RestoreResult.restored || RestoreResult.busy => null,
      RestoreResult.safetyCopyFailed => l10n.backupSafetyCopyFailed,
      RestoreResult.failed => l10n.backupRestoreFailed,
    };

/// Saves a backup from anywhere (Home's nudge): the share sheet, then a
/// snackbar when the file went somewhere or the saving failed.
Future<void> saveBackup(BuildContext context) async {
  final controller = context.read<BackupController>();
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  final result = await controller.exportBackup(
    shareTitle: l10n.backupShareTitle,
  );
  switch (result) {
    case ExportResult.shared:
      unawaited(AppHaptics.success());
      showMessageSnackBarOn(messenger, l10n.backupSaved);
    case ExportResult.failed:
      showMessageSnackBarOn(messenger, l10n.backupSaveFailed);
    case ExportResult.cancelled:
      break;
  }
}
