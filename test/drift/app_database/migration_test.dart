import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sotuv_daftari/data/db/app_database.dart';
import 'package:sotuv_daftari/data/db/open_database.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';

import '../../data/db_test_utils.dart';
import 'generated/schema.dart';

void main() {
  late SchemaVerifier verifier;

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('a new database matches the exported schema v1', () async {
    final connection = await verifier.startAt(1);
    final db = AppDatabase(connection);
    await verifier.migrateAndValidate(db, 1);
    await db.close();
  });

  test('a new database has the settings row and default categories', () async {
    final db = memoryDatabase();
    addTearDown(db.close);
    final settings = await db.select(db.appSettingsTable).getSingle();
    expect(settings.currencyCode, 'UZS');
    expect(settings.currencySymbol, 'soʻm');
    expect(settings.onboardingDone, isFalse);
    expect(settings.remindersEnabled, isTrue);
    expect(settings.reopenedMonth, isNull);
    final categories = await db.select(db.expenseCategories).get();
    expect(categories.map((c) => c.systemKey), ExpenseCategoryKey.values);
  });

  test('foreign keys are enforced', () async {
    final db = memoryDatabase();
    addTearDown(db.close);
    final fk = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(fk.read<int>('foreign_keys'), 1);
  });

  test(
    'a file from a newer app version is refused and left untouched',
    () async {
      final dir = await Directory.systemTemp.createTemp('sotuv_db_test');
      addTearDown(() => dir.delete(recursive: true));
      final file = File(p.join(dir.path, 'db.sqlite'));

      final first = AppDatabase(NativeDatabase(file));
      await first.customStatement(
        "INSERT INTO products (name, name_key, created_at) VALUES ('A', 'a', 0)",
      );
      await first.customStatement('PRAGMA user_version = 99');
      await first.close();

      final second = AppDatabase(NativeDatabase(file));
      await expectLater(
        second.customSelect('SELECT 1').get(),
        throwsA(isA<DatabaseTooNewException>()),
      );
      await second.close();

      final raw = AppDatabase(
        NativeDatabase(file, setup: (db) => db.userVersion = 1),
      );
      // Reading it raw (version forced back) shows the data is still there.
      final rows = await raw.customSelect('SELECT name FROM products').get();
      expect(rows.single.read<String>('name'), 'A');
      await raw.close();
    },
  );

  test(
    'the newer-file error is recognized through the background isolate',
    () async {
      final dir = await Directory.systemTemp.createTemp('sotuv_db_test');
      addTearDown(() => dir.delete(recursive: true));
      final file = File(p.join(dir.path, 'db.sqlite'));
      final first = AppDatabase(NativeDatabase(file));
      await first.customStatement('PRAGMA user_version = 99');
      await first.close();

      final db = AppDatabase(NativeDatabase.createInBackground(file));
      Object? error;
      try {
        await db.ensureOpen();
      } on Object catch (e) {
        error = e;
      }
      await db.close();
      expect(error, isNotNull);
      expect(isDatabaseTooNew(error!), isTrue);
      expect(isDatabaseTooNew(StateError('other')), isFalse);
    },
  );

  group('CHECK constraints', () {
    late AppDatabase db;

    setUp(() async {
      db = memoryDatabase();
      await db.customStatement(
        'INSERT INTO products (id, name, name_key, created_at) '
        "VALUES (1, 'A', 'a', 0)",
      );
      await db.customStatement(
        'INSERT INTO sales (id, product_id, quantity, unit_price, date, '
        'payment_status, created_at, updated_at) VALUES (1, 1, 1, 100, '
        "20261207, 'owed', 0, 0)",
      );
    });

    tearDown(() => db.close());

    Future<void> expectRejected(String sql) =>
        expectLater(db.customStatement(sql), throwsA(anything), reason: sql);

    test('reject impossible values', () async {
      await expectRejected(
        "INSERT INTO products (name, name_key, created_at) VALUES ('', 'x', 0)",
      );
      await expectRejected(
        "INSERT INTO products (name, name_key, created_at) VALUES ('B', 'a', 0)",
      );
      await expectRejected(
        'INSERT INTO products (name, name_key, min_stock, created_at) '
        "VALUES ('B', 'b', -1, 0)",
      );
      await expectRejected(
        'INSERT INTO purchases (product_id, quantity, unit_price, date, '
        'created_at, updated_at) VALUES (1, 0, 100, 20261207, 0, 0)',
      );
      await expectRejected(
        'INSERT INTO purchases (product_id, quantity, unit_price, date, '
        'created_at, updated_at) VALUES (1, 1, -1, 20261207, 0, 0)',
      );
      await expectRejected(
        'INSERT INTO purchases (product_id, quantity, unit_price, date, '
        'created_at, updated_at) VALUES (2, 1, 100, 20261207, 0, 0)',
      );
      await expectRejected(
        'INSERT INTO sales (product_id, quantity, unit_price, date, '
        'payment_status, created_at, updated_at) VALUES (1, 1, 100, 20261207, '
        "'later', 0, 0)",
      );
      await expectRejected(
        'INSERT INTO debt_payments (sale_id, amount, date, created_at) '
        'VALUES (1, 0, 20261207, 0)',
      );
      await expectRejected(
        'INSERT INTO sale_returns (sale_id, quantity, date, created_at) '
        'VALUES (1, 0, 20261207, 0)',
      );
      await expectRejected(
        'INSERT INTO stock_adjustments (product_id, quantity_delta, reason, '
        "date, created_at) VALUES (1, 0, 'lost', 20261207, 0)",
      );
      await expectRejected(
        'INSERT INTO stock_adjustments (product_id, quantity_delta, reason, '
        "date, created_at) VALUES (1, 1, 'stolen', 20261207, 0)",
      );
      await expectRejected(
        'INSERT INTO expenses (amount, category_id, date, created_at, '
        'updated_at) VALUES (0, 1, 20261207, 0, 0)',
      );
      await expectRejected(
        'INSERT INTO expense_categories (system_key, custom_name) '
        'VALUES (NULL, NULL)',
      );
      await expectRejected(
        "INSERT INTO expense_categories (system_key) VALUES ('rent')",
      );
      await expectRejected(
        'INSERT INTO app_settings (id, currency_code, currency_symbol) '
        "VALUES (2, 'UZS', 'x')",
      );
    });

    test('a parent with children cannot be deleted', () async {
      await expectRejected('DELETE FROM products WHERE id = 1');
      await db.customStatement(
        'INSERT INTO debt_payments (sale_id, amount, date, created_at) '
        'VALUES (1, 50, 20261207, 0)',
      );
      await expectRejected('DELETE FROM sales WHERE id = 1');
    });
  });
}
