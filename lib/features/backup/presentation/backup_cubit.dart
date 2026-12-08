import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/backup/backup_controller.dart';
import 'package:sotuv_daftari/data/backup/backup_format.dart';

/// What the Backup screen is busy with.
enum BackupTask { none, saving, reading, restoring }

/// A problem the Backup screen explains (nothing was changed in any case).
enum BackupIssue {
  saveFailed,
  notBackup,
  tooNew,
  damaged,
  restoreFailed,
  safetyCopyFailed,
  safetyCopyUnreadable,
}

final class BackupState extends Equatable {
  const BackupState({this.task = BackupTask.none, this.issue});

  final BackupTask task;
  final BackupIssue? issue;

  bool get busy => task != BackupTask.none;

  @override
  List<Object?> get props => [task, issue];
}

/// The Backup screen (spec §10): save a backup, pick a file to restore, put
/// back the data from before the last restore. The work itself is done by
/// the app-scoped [BackupController].
class BackupCubit extends Cubit<BackupState> {
  BackupCubit(this._controller) : super(const BackupState()) {
    unawaited(_controller.refreshSafetyCopy());
  }

  final BackupController _controller;

  /// Builds the file and opens the share sheet.
  Future<ExportResult> save({required String shareTitle}) async {
    if (state.busy) return ExportResult.cancelled;
    _set(const BackupState(task: BackupTask.saving));
    final result = await _controller.exportBackup(shareTitle: shareTitle);
    _set(
      BackupState(
        issue: result == ExportResult.failed ? BackupIssue.saveFailed : null,
      ),
    );
    return result;
  }

  /// A picked file read as a backup; `null` when cancelled or unusable (the
  /// problem is in the state).
  Future<Backup?> pick() async {
    if (state.busy) return null;
    _set(const BackupState(task: BackupTask.reading));
    final result = await _controller.pickBackup();
    switch (result) {
      case PickedBackup(:final backup):
        _set(const BackupState());
        return backup;
      case PickProblem(:final problem):
        _set(BackupState(issue: _issueOf(problem)));
      case PickCancelled():
        _set(const BackupState());
    }
    return null;
  }

  /// The copy kept before the last restore; `null` when it can't be read.
  Future<Backup?> safetyCopy() async {
    if (state.busy) return null;
    _set(const BackupState(task: BackupTask.reading));
    final copy = await _controller.readSafetyCopy();
    _set(
      BackupState(
        issue: copy == null ? BackupIssue.safetyCopyUnreadable : null,
      ),
    );
    return copy;
  }

  /// Replaces the book with [backup]. On success the app starts over on
  /// Home (this screen goes away); otherwise the problem is in the state.
  Future<RestoreResult> restore(Backup backup) async {
    if (state.busy) return RestoreResult.busy;
    _set(const BackupState(task: BackupTask.restoring));
    final result = await _controller.restore(backup);
    _set(
      BackupState(
        issue: switch (result) {
          RestoreResult.restored || RestoreResult.busy => null,
          RestoreResult.safetyCopyFailed => BackupIssue.safetyCopyFailed,
          RestoreResult.failed => BackupIssue.restoreFailed,
        },
      ),
    );
    return result;
  }

  /// The screen may be gone when a restore finishes.
  void _set(BackupState next) {
    if (!isClosed) emit(next);
  }

  static BackupIssue _issueOf(BackupProblem problem) => switch (problem) {
    BackupProblem.notBackup => BackupIssue.notBackup,
    BackupProblem.tooNew => BackupIssue.tooNew,
    BackupProblem.damaged => BackupIssue.damaged,
  };
}
