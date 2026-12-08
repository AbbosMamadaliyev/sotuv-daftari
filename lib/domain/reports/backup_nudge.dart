import 'package:equatable/equatable.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/domain/entities/book.dart';

/// Days without a backup after which Home nudges (spec §10).
const int backupNudgeDays = 30;

/// When the book was started and last changed — what the backup nudge
/// needs, computed once per book.
final class BookActivity extends Equatable {
  const BookActivity({required this.firstCreated, required this.lastChanged});

  /// The earliest `createdAt` of a product or record (UTC); `null` for an
  /// empty book.
  final DateTime? firstCreated;

  /// The latest `createdAt` / `updatedAt` of a product or record (UTC).
  final DateTime? lastChanged;

  factory BookActivity.of(Book book) {
    DateTime? first;
    DateTime? last;
    void see(DateTime created, [DateTime? updated]) {
      if (first == null || created.isBefore(first!)) first = created;
      final changed = updated != null && updated.isAfter(created)
          ? updated
          : created;
      if (last == null || changed.isAfter(last!)) last = changed;
    }

    for (final p in book.products) {
      see(p.createdAt);
    }
    for (final r in book.purchases) {
      see(r.createdAt, r.updatedAt);
    }
    for (final r in book.sales) {
      see(r.createdAt, r.updatedAt);
    }
    for (final r in book.returns) {
      see(r.createdAt);
    }
    for (final r in book.adjustments) {
      see(r.createdAt);
    }
    for (final r in book.payments) {
      see(r.createdAt);
    }
    for (final r in book.expenses) {
      see(r.createdAt, r.updatedAt);
    }
    return BookActivity(firstCreated: first, lastChanged: last);
  }

  @override
  List<Object?> get props => [firstCreated, lastChanged];
}

/// Home's "save a backup" nudge.
final class BackupNudge extends Equatable {
  const BackupNudge({this.daysSinceBackup});

  /// Whole days since the last backup; `null` = never backed up.
  final int? daysSinceBackup;

  @override
  List<Object?> get props => [daysSinceBackup];
}

/// The nudge Home shows on [today], or `null`.
///
/// - An empty book needs no backup.
/// - Never backed up: from [backupNudgeDays] days after the first product or
///   record was entered.
/// - Backed up before: when that was at least [backupNudgeDays] days ago and
///   something was entered or edited since (a book nobody touched is still
///   in the last file).
BackupNudge? backupNudge({
  required BookActivity activity,
  required DateTime? lastBackupAt,
  required CalendarDate today,
}) {
  final first = activity.firstCreated;
  final last = activity.lastChanged;
  if (first == null || last == null) return null;
  int daysSince(DateTime instant) {
    final day = CalendarDate.fromDateTime(instant.toLocal());
    return DateTime.utc(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime.utc(day.year, day.month, day.day)).inDays;
  }

  if (lastBackupAt == null) {
    return daysSince(first) >= backupNudgeDays ? const BackupNudge() : null;
  }
  if (!last.isAfter(lastBackupAt)) return null;
  final days = daysSince(lastBackupAt);
  return days >= backupNudgeDays ? BackupNudge(daysSinceBackup: days) : null;
}
