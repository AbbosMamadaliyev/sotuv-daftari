import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/domain/entities/book.dart';
import 'package:sotuv_daftari/domain/entities/product.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/reports/backup_nudge.dart';

import '../fixtures.dart';

void main() {
  final first = DateTime(2026, 11, 1, 18).toUtc();
  final edited = DateTime(2026, 11, 20, 10).toUtc();
  final activity = BookActivity(firstCreated: first, lastChanged: edited);

  test('activity: the first entry and the last change, edits included', () {
    final fx = Fx(); // createdAt from 2026-01-01 00:00 UTC, 1 s apart
    final bought = fx.buy(1, 2, m(10), d(2026, 1, 1));
    final sold = fx.sell(1, 1, m(20), d(2026, 1, 1));
    final editedSale = Sale(
      id: sold.id,
      productId: 1,
      quantity: 2,
      unitPrice: m(20),
      date: d(2026, 1, 1),
      createdAt: sold.createdAt,
      updatedAt: DateTime.utc(2026, 2),
    );
    final b = Book.empty.copyWith(
      products: [
        Product(id: 1, name: 'Daftar', createdAt: DateTime.utc(2026, 1, 5)),
      ],
      purchases: [bought],
      sales: [editedSale],
    );
    expect(
      BookActivity.of(b),
      BookActivity(
        firstCreated: DateTime.utc(2026),
        lastChanged: DateTime.utc(2026, 2),
      ),
    );
    expect(
      BookActivity.of(Book.empty),
      const BookActivity(firstCreated: null, lastChanged: null),
    );
  });

  test('an empty book needs no backup', () {
    expect(
      backupNudge(
        activity: BookActivity.of(Book.empty),
        lastBackupAt: null,
        today: d(2027, 6, 1),
      ),
      isNull,
    );
  });

  test('never backed up: from 30 days after the first entry', () {
    BackupNudge? on(int month, int day) => backupNudge(
      activity: activity,
      lastBackupAt: null,
      today: d(2026, month, day),
    );
    expect(on(11, 30), isNull); // 29 days
    expect(on(12, 1), const BackupNudge()); // 30 days
    expect(on(12, 25), const BackupNudge());
  });

  test('backed up: 30+ days ago and changed since', () {
    final backup = DateTime(2026, 11, 10, 23, 30).toUtc();
    BackupNudge? on(int month, int day, {DateTime? at}) => backupNudge(
      activity: activity,
      lastBackupAt: at ?? backup,
      today: d(2026, month, day),
    );
    expect(on(12, 9), isNull); // 29 calendar days
    expect(on(12, 10), const BackupNudge(daysSinceBackup: 30));
    expect(on(12, 31), const BackupNudge(daysSinceBackup: 51));
    // Nothing entered or edited since the backup: the file has it all.
    expect(on(12, 31, at: edited), isNull);
    expect(
      on(12, 31, at: edited.subtract(const Duration(milliseconds: 1))),
      const BackupNudge(daysSinceBackup: 41),
    );
  });

  test('days are counted in the phone\'s calendar', () {
    // A backup late in the evening counts for that local day.
    final lateEvening = DateTime(2026, 11, 10, 23, 59).toUtc();
    expect(
      backupNudge(
        activity: activity,
        lastBackupAt: lateEvening,
        today: d(2026, 12, 10),
      ),
      const BackupNudge(daysSinceBackup: 30),
    );
  });
}
