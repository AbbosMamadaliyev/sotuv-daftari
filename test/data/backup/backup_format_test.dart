import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/data/backup/backup_format.dart';
import 'package:sotuv_daftari/domain/entities/app_settings.dart';
import 'package:sotuv_daftari/domain/entities/book.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/entities/product.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';

import '../../domain/fixtures.dart';

/// A book with every record type and every optional field both set and
/// empty.
Book sampleBook() {
  final fx = Fx();
  final created = DateTime.utc(2026, 11, 1, 8, 30, 15, 123);
  final products = [
    Product(id: 1, name: 'Daftar 48 varaq', createdAt: created),
    Product(
      id: 2,
      name: 'Ruchka “Pilot”; koʻk',
      sku: 'PL-01',
      minStock: 0,
      isArchived: true,
      createdAt: created,
    ),
  ];
  final opening = fx.buy(1, 10, m(10000), d(2026, 11, 1), opening: true);
  final bought = fx.buy(
    2,
    5,
    const Money(1250),
    d(2026, 11, 2),
    supplier: 'Chorsu',
    note: 'Ikki qator\nizoh',
  );
  final paid = fx.sell(
    1,
    2,
    m(15000),
    d(2026, 11, 3),
    channel: 'Instagram',
    note: 'Tez',
  );
  final owed = fx.sell(
    2,
    3,
    m(3000),
    d(2026, 11, 4),
    owed: true,
    customer: 'Ali aka',
    due: d(2026, 12, 20),
  );
  return Book(
    products: products,
    purchases: [opening, bought],
    sales: [paid, owed],
    returns: [fx.ret(owed, 1, d(2026, 11, 5))],
    adjustments: [
      fx.adj(1, -1, d(2026, 11, 6), reason: AdjustmentReason.damaged),
      fx.adj(2, 4, d(2026, 11, 7)),
    ],
    payments: [fx.pay(owed, m(2000), d(2026, 11, 8))],
    expenseCategories: const [
      ExpenseCategory(id: 1, systemKey: ExpenseCategoryKey.delivery),
      ExpenseCategory(
        id: 2,
        systemKey: ExpenseCategoryKey.ads,
        customName: 'Target',
        isArchived: true,
      ),
      ExpenseCategory(id: 7, customName: 'Soliq'),
    ],
    expenses: [
      fx.expense(m(7000), d(2026, 11, 9), note: 'Taksi'),
      fx.expense(const Money(99), d(2026, 11, 10), categoryId: 7),
    ],
  );
}

final AppSettings sampleSettings = AppSettings(
  currencyCode: 'USD',
  currencySymbol: r'$',
  languageCode: 'ru',
  lastBackupAt: DateTime.utc(2026, 10, 1, 12),
  reopenedMonth: YearMonth(2026, 10),
  remindersEnabled: false,
  onboardingDone: true,
);

Backup sampleBackup({BackupKind kind = BackupKind.backup}) => Backup(
  kind: kind,
  appVersion: '1.0.0+1',
  exportedAt: DateTime.utc(2026, 12, 8, 9, 15),
  settings: sampleSettings,
  book: sampleBook(),
);

/// The sample file as a JSON map, for corrupting one field at a time.
Map<String, Object?> sampleJson() =>
    jsonDecode(utf8.decode(encodeBackup(sampleBackup())))
        as Map<String, Object?>;

Uint8List bytesOf(Object? json) => utf8.encode(jsonEncode(json));

List<Map<String, Object?>> table(Map<String, Object?> json, String name) =>
    ((json['tables']! as Map<String, Object?>)[name]! as List<Object?>)
        .cast<Map<String, Object?>>();

Matcher problem(BackupProblem problem) => throwsA(
  isA<BackupException>().having((e) => e.problem, 'problem', problem),
);

void expectSameBook(Book actual, Book expected) {
  expect(actual.products, expected.products);
  expect(actual.purchases, expected.purchases);
  expect(actual.sales, expected.sales);
  expect(actual.returns, expected.returns);
  expect(actual.adjustments, expected.adjustments);
  expect(actual.payments, expected.payments);
  expect(actual.expenseCategories, expected.expenseCategories);
  expect(actual.expenses, expected.expenses);
}

void main() {
  test('round trip keeps every record, field and setting', () {
    final original = sampleBackup();
    final restored = decodeBackup(encodeBackup(original));
    expectSameBook(restored.book, original.book);
    expect(restored.settings, sampleSettings);
    expect(restored.kind, BackupKind.backup);
    expect(restored.schemaVersion, backupSchemaVersion);
    expect(restored.appVersion, '1.0.0+1');
    expect(restored.exportedAt, DateTime.utc(2026, 12, 8, 9, 15));
    expect(restored.exportedAt.isUtc, isTrue);
    // Millisecond timestamps survive (same-date order, spec §4.7.1).
    expect(
      restored.book.products.first.createdAt,
      DateTime.utc(2026, 11, 1, 8, 30, 15, 123),
    );
  });

  test('the file names its format, versions, scale and currency', () {
    final json = sampleJson();
    expect(json['format'], 'sotuv_daftari_backup');
    expect(json['kind'], 'backup');
    expect(json['schemaVersion'], 1);
    expect(json['appVersion'], '1.0.0+1');
    expect(json['exportedAt'], '2026-12-08T09:15:00.000Z');
    expect(json['moneyScale'], 2);
    expect(json['currency'], 'USD');
    // Readable rows: dates as yyyymmdd, money in minor units, no empty keys.
    final purchase = table(json, 'purchases').first;
    expect(purchase['date'], 20261101);
    expect(purchase['unitPrice'], 1000000);
    expect(purchase.containsKey('note'), isFalse);
    // Derived values are not stored.
    expect(table(json, 'products').first.containsKey('nameKey'), isFalse);
  });

  test('preview numbers', () {
    final backup = sampleBackup();
    expect(backup.book.products, hasLength(2));
    expect(backup.book.recordCount, 10);
    expect(backup.dateRange, (d(2026, 11, 1), d(2026, 11, 10)));
    expect(backup.isEmpty, isFalse);
    final empty = Backup(
      kind: BackupKind.safetyCopy,
      appVersion: '',
      exportedAt: DateTime.utc(2026),
      settings: sampleSettings,
      book: Book.empty,
    );
    expect(empty.isEmpty, isTrue);
    expect(empty.dateRange, isNull);
  });

  test(
    '"last backup" after restoring: the file itself, or the copy\'s own',
    () {
      expect(
        sampleBackup().lastBackupAfterRestore,
        DateTime.utc(2026, 12, 8, 9, 15),
      );
      final copy = decodeBackup(
        encodeBackup(sampleBackup(kind: BackupKind.safetyCopy)),
      );
      expect(copy.kind, BackupKind.safetyCopy);
      expect(copy.lastBackupAfterRestore, DateTime.utc(2026, 10, 1, 12));
    },
  );

  test('a restored book counts as set up; unknown language follows the '
      'device', () {
    final json = sampleJson();
    (json['settings']! as Map<String, Object?>)['languageCode'] = 'de';
    final backup = decodeBackup(bytesOf(json));
    expect(backup.settings.onboardingDone, isTrue);
    expect(backup.settings.languageCode, isNull);
  });

  test('a BOM added by an editor is fine', () {
    final bytes = Uint8List.fromList([
      ...utf8.encode('﻿'),
      ...encodeBackup(sampleBackup()),
    ]);
    expect(decodeBackup(bytes).book.sales, hasLength(2));
  });

  group('not a backup', () {
    test('another file', () {
      expect(
        () => decodeBackup(utf8.encode('%PDF-1.7 binary…')),
        problem(BackupProblem.notBackup),
      );
      expect(
        () => decodeBackup(Uint8List.fromList([0xff, 0xfe, 0x00, 0x81])),
        problem(BackupProblem.notBackup),
      );
      expect(
        () => decodeBackup(bytesOf({'hello': 'world'})),
        problem(BackupProblem.notBackup),
      );
      expect(
        () => decodeBackup(bytesOf([1, 2, 3])),
        problem(BackupProblem.notBackup),
      );
      expect(
        () => decodeBackup(Uint8List(0)),
        problem(BackupProblem.notBackup),
      );
    });

    test('too large', () {
      expect(
        () => decodeBackup(Uint8List(maxBackupBytes + 1)),
        problem(BackupProblem.notBackup),
      );
    });
  });

  test('a newer schema asks for an app update', () {
    final json = sampleJson()..['schemaVersion'] = backupSchemaVersion + 1;
    expect(() => decodeBackup(bytesOf(json)), problem(BackupProblem.tooNew));
  });

  group('damaged', () {
    void expectDamaged(void Function(Map<String, Object?> json) corrupt) {
      final json = sampleJson();
      corrupt(json);
      expect(() => decodeBackup(bytesOf(json)), problem(BackupProblem.damaged));
    }

    test('cut off in the middle', () {
      final bytes = encodeBackup(sampleBackup());
      expect(
        () => decodeBackup(Uint8List.sublistView(bytes, 0, bytes.length ~/ 2)),
        problem(BackupProblem.damaged),
      );
    });

    test('file header', () {
      expectDamaged((j) => j['schemaVersion'] = 0);
      expectDamaged((j) => j['schemaVersion'] = '1');
      expectDamaged((j) => j['moneyScale'] = 3);
      expectDamaged((j) => j['kind'] = 'mystery');
      expectDamaged((j) => j['exportedAt'] = 'yesterday');
      expectDamaged((j) => j.remove('settings'));
      expectDamaged((j) => j.remove('tables'));
      expectDamaged(
        (j) => (j['tables']! as Map<String, Object?>).remove('sales'),
      );
    });

    test('settings', () {
      Map<String, Object?> s(Map<String, Object?> j) =>
          j['settings']! as Map<String, Object?>;
      expectDamaged((j) => s(j)['currencySymbol'] = '');
      expectDamaged((j) => s(j)['currencySymbol'] = 'ninechars');
      expectDamaged((j) => s(j).remove('currencyCode'));
      expectDamaged((j) => s(j)['reopenedMonth'] = 202613);
      expectDamaged((j) => s(j)['remindersEnabled'] = 'yes');
    });

    test('field types and ranges', () {
      expectDamaged((j) => table(j, 'products').first['id'] = 0);
      expectDamaged((j) => table(j, 'products').first['name'] = '  ');
      expectDamaged((j) => table(j, 'products').first['createdAt'] = 'now');
      expectDamaged((j) => table(j, 'purchases').first['quantity'] = 0);
      expectDamaged((j) => table(j, 'purchases').first['quantity'] = 1000000);
      expectDamaged((j) => table(j, 'purchases').first['unitPrice'] = -1);
      expectDamaged((j) => table(j, 'purchases').first['unitPrice'] = 1.5);
      expectDamaged(
        (j) => table(j, 'purchases').first['unitPrice'] = 1000000000000,
      );
      expectDamaged((j) => table(j, 'purchases').first['date'] = 20260230);
      expectDamaged((j) => table(j, 'sales').first['paymentStatus'] = 'maybe');
      expectDamaged((j) => table(j, 'sales').last['dueDate'] = 20261340);
      expectDamaged((j) => table(j, 'debtPayments').first['amount'] = 0);
      expectDamaged(
        (j) => table(j, 'stockAdjustments').first['quantityDelta'] = 0,
      );
      expectDamaged(
        (j) => table(j, 'stockAdjustments').first['reason'] = 'stolen',
      );
      expectDamaged((j) => table(j, 'expenses').first['amount'] = 0);
      expectDamaged((j) => table(j, 'expenses').first['note'] = 5);
      expectDamaged(
        (j) => (j['tables']! as Map<String, Object?>)['sales'] = [1, 2],
      );
    });

    test('links, ids and names', () {
      expectDamaged((j) => table(j, 'purchases').first['productId'] = 99);
      expectDamaged((j) => table(j, 'debtPayments').first['saleId'] = 99);
      expectDamaged((j) => table(j, 'saleReturns').first['saleId'] = 99);
      expectDamaged((j) => table(j, 'expenses').first['categoryId'] = 99);
      expectDamaged(
        (j) => table(j, 'sales').last['id'] = table(j, 'sales').first['id'],
      );
      // Names are unique like in the app: case, spaces and apostrophes.
      expectDamaged(
        (j) => table(j, 'products').last['name'] = 'DAFTAR   48 varaq',
      );
      expectDamaged(
        (j) => table(j, 'expenseCategories').last['systemKey'] = 'delivery',
      );
      expectDamaged((j) {
        table(j, 'expenseCategories').last
          ..remove('customName')
          ..remove('systemKey');
      });
      // Expenses always need an active category to pick.
      expectDamaged((j) {
        for (final c in table(j, 'expenseCategories')) {
          c['isArchived'] = true;
        }
      });
    });
  });
}
