import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sotuv_daftari/core/background.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/data/backup/backup_format.dart';
import 'package:sotuv_daftari/data/backup/backup_store.dart';
import 'package:sotuv_daftari/data/platform/device_files.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';

enum ExportResult { shared, cancelled, failed }

sealed class PickResult {
  const PickResult();
}

final class PickedBackup extends PickResult {
  const PickedBackup(this.backup);

  final Backup backup;
}

final class PickProblem extends PickResult {
  const PickProblem(this.problem);

  final BackupProblem problem;
}

final class PickCancelled extends PickResult {
  const PickCancelled();
}

enum RestoreResult {
  restored,

  /// The copy of the current data couldn't be written: nothing restored.
  safetyCopyFailed,

  /// The database refused or failed: rolled back, nothing changed.
  failed,

  /// Another backup or restore is running.
  busy,
}

/// What a finished restore hands to the app.
final class RestoredBackup {
  const RestoredBackup({required this.backup, required this.hasSafetyCopy});

  final Backup backup;

  /// A copy of the replaced data exists, so the restore can be undone.
  final bool hasSafetyCopy;
}

/// Backup and restore (spec §10): saving the whole book as a file through
/// the share sheet, and replacing it with a picked file — after writing a
/// safety copy of the current data, in one transaction, never partially.
final class BackupController {
  BackupController({
    required this._store,
    required this._settings,
    required this._files,
    required this._clock,
    required this._work,
    required this.onRestored,
  });

  final DriftBackupStore _store;
  final SettingsRepository _settings;
  final DeviceFiles _files;
  final Clock _clock;
  final BackgroundWork _work;

  /// Called right after a restore was committed: the app resets its screens
  /// and drafts (their ids now point at other records) and says so.
  final void Function(RestoredBackup restored) onRestored;

  /// When the safety copy was made, or `null` when there is none.
  final ValueNotifier<DateTime?> safetyCopyAt = ValueNotifier(null);

  bool _busy = false;

  /// Reads when the safety copy was made (Backup screen).
  Future<void> refreshSafetyCopy() async {
    try {
      safetyCopyAt.value = await _files.safetyCopySavedAt();
    } on Object catch (error) {
      debugPrint('[backup] safety copy: $error');
    }
  }

  /// Saves the whole book as a file and opens the share sheet; "Last
  /// backup" moves on when the user sends it somewhere.
  Future<ExportResult> exportBackup({required String shareTitle}) async {
    if (_busy) return ExportResult.cancelled;
    _busy = true;
    try {
      final now = _clock.now();
      final current = await _store.read();
      final backup = Backup(
        kind: BackupKind.backup,
        appVersion: await _files.appVersion(),
        exportedAt: now.toUtc(),
        settings: current.settings,
        book: current.book,
      );
      final bytes = await _work.run(() => encodeBackup(backup));
      final shared = await _files.share(
        fileName: backupFileName(CalendarDate.fromDateTime(now)),
        mimeType: 'application/json',
        bytes: bytes,
        title: shareTitle,
      );
      if (!shared) return ExportResult.cancelled;
      await _settings.markBackedUp(now);
      return ExportResult.shared;
    } on Object catch (error, stack) {
      debugPrint('[backup] export failed: $error\n$stack');
      return ExportResult.failed;
    } finally {
      _busy = false;
    }
  }

  /// Lets the user pick a file and reads it as a backup (nothing changes).
  Future<PickResult> pickBackup() async {
    if (_busy) return const PickCancelled();
    final PickedFile? picked;
    try {
      picked = await _files.pick(maxBytes: maxBackupBytes);
    } on FileTooLargeException {
      return const PickProblem(BackupProblem.notBackup);
    } on Object catch (error) {
      debugPrint('[backup] pick failed: $error');
      return const PickProblem(BackupProblem.notBackup);
    }
    if (picked == null) return const PickCancelled();
    final bytes = picked.bytes;
    final result = await _decode(bytes);
    return switch (result) {
      Backup() => PickedBackup(result),
      BackupProblem() => PickProblem(result),
      _ => const PickProblem(BackupProblem.damaged),
    };
  }

  /// The safety copy as a backup, or `null` when there is none or it can't
  /// be read.
  Future<Backup?> readSafetyCopy() async {
    try {
      final bytes = await _files.readSafetyCopy();
      if (bytes == null) return null;
      final result = await _decode(bytes);
      return result is Backup ? result : null;
    } on Object catch (error) {
      debugPrint('[backup] safety copy unreadable: $error');
      return null;
    }
  }

  /// A [Backup] or the [BackupProblem] that stops it.
  Future<Object> _decode(Uint8List bytes) async {
    try {
      return await _work.run(() => _decodeOrProblem(bytes));
    } on Object catch (error) {
      debugPrint('[backup] read failed: $error');
      return BackupProblem.damaged;
    }
  }

  /// Replaces the book with [backup]: first a safety copy of the current
  /// data (skipped when the phone has nothing), then one transaction. On any
  /// failure nothing changes.
  Future<RestoreResult> restore(Backup backup) async {
    if (_busy) return RestoreResult.busy;
    _busy = true;
    try {
      // Undo puts back only a copy made by this restore.
      var hasSafetyCopy = false;
      try {
        final current = await _store.read();
        final copy = Backup(
          kind: BackupKind.safetyCopy,
          appVersion: await _files.appVersion(),
          exportedAt: _clock.now().toUtc(),
          settings: current.settings,
          book: current.book,
        );
        if (!copy.isEmpty) {
          final bytes = await _work.run(() => encodeBackup(copy));
          await _files.writeSafetyCopy(bytes);
          hasSafetyCopy = true;
        }
      } on Object catch (error, stack) {
        debugPrint('[backup] safety copy failed: $error\n$stack');
        return RestoreResult.safetyCopyFailed;
      }
      try {
        await _store.replace(backup);
      } on Object catch (error, stack) {
        debugPrint('[backup] restore failed: $error\n$stack');
        return RestoreResult.failed;
      }
      await refreshSafetyCopy();
      onRestored(RestoredBackup(backup: backup, hasSafetyCopy: hasSafetyCopy));
      return RestoreResult.restored;
    } finally {
      _busy = false;
    }
  }

  void dispose() => safetyCopyAt.dispose();
}

Object _decodeOrProblem(Uint8List bytes) {
  try {
    return decodeBackup(bytes);
  } on BackupException catch (error) {
    debugPrint('[backup] $error');
    return error.problem;
  }
}

/// `sotuv-daftari-backup-2026-12-08.json`.
String backupFileName(CalendarDate date) => 'sotuv-daftari-backup-$date.json';

/// `sotuv-daftari-2026-12.csv`.
String monthCsvFileName(int year, int month) =>
    'sotuv-daftari-$year-${month.toString().padLeft(2, '0')}.csv';
