import 'dart:convert';
import 'dart:typed_data';

import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/core/money/money_input.dart';
import 'package:sotuv_daftari/core/text/name_key.dart';
import 'package:sotuv_daftari/domain/entities/app_settings.dart';
import 'package:sotuv_daftari/domain/entities/book.dart';
import 'package:sotuv_daftari/domain/entities/debt_payment.dart';
import 'package:sotuv_daftari/domain/entities/expense.dart';
import 'package:sotuv_daftari/domain/entities/product.dart';
import 'package:sotuv_daftari/domain/entities/purchase.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/sale_return.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';

// The backup file (spec §10, PLAN.md §5): one UTF-8 JSON document
//
//   { "format": "sotuv_daftari_backup", "kind": "backup", "schemaVersion": 1,
//     "appVersion": "1.0.0+1", "exportedAt": "2026-12-08T09:00:00.000Z",
//     "moneyScale": 2, "currency": "UZS", "settings": {…},
//     "tables": { "products": [{…}], "purchases": […], … } }
//
// Rows use the entities' field names. Money is integer minor units (scale 2),
// record dates `yyyymmdd`, months `yyyymm`, timestamps UTC epoch
// milliseconds; empty optional fields are left out. Derived values (name
// keys, costs, stock) are never stored: restore recomputes them.
//
// Reading is strict: every row is checked (types, ranges, enum names, ids,
// links between tables, unique names) before anything is written, so a
// damaged or hand-edited file is refused as a whole.

/// The `format` value of every backup file.
const String backupFormatId = 'sotuv_daftari_backup';

/// The database schema the tables follow. A file from a newer schema is
/// refused ("update the app"); an older one is upgraded step by step on
/// reading (none yet — v1 is the first).
const int backupSchemaVersion = 1;

/// Every amount is stored with two decimals (spec §4.6).
const int backupMoneyScale = 2;

/// The largest file restore reads (a 50 000-record book is ≈ 8 MB).
const int maxBackupBytes = 64 * 1024 * 1024;

/// A file the user saved, or the copy the app keeps of the data it replaces
/// when restoring.
enum BackupKind { backup, safetyCopy }

/// Why a file can't be restored. Nothing is changed in any of these cases.
enum BackupProblem {
  /// Not a backup of this app (another file, or an unreadable one).
  notBackup,

  /// Written by a newer app version.
  tooNew,

  /// A backup, but broken or edited by hand.
  damaged,
}

final class BackupException implements Exception {
  const BackupException(this.problem, [this.detail = '']);

  final BackupProblem problem;

  /// Where it went wrong (logs only).
  final String detail;

  @override
  String toString() => 'BackupException(${problem.name}): $detail';
}

/// The whole book with its settings, as a file holds it.
final class Backup {
  const Backup({
    required this.kind,
    required this.appVersion,
    required this.exportedAt,
    required this.settings,
    required this.book,
    this.schemaVersion = backupSchemaVersion,
  });

  final BackupKind kind;

  /// Schema the file was written with (the reader upgrades older ones).
  final int schemaVersion;
  final String appVersion;

  /// UTC.
  final DateTime exportedAt;

  /// Everything but `onboardingDone` (a restored book is set up).
  final AppSettings settings;
  final Book book;

  /// Whether there is anything to keep (a safety copy of an empty book
  /// would only overwrite a useful one).
  bool get isEmpty => book.products.isEmpty && book.recordCount == 0;

  /// Dates of the oldest and the newest record, or `null` without records.
  (CalendarDate, CalendarDate)? get dateRange {
    CalendarDate? first;
    CalendarDate? last;
    void see(CalendarDate date) {
      if (first == null || date.isBefore(first!)) first = date;
      if (last == null || date.isAfter(last!)) last = date;
    }

    for (final r in book.purchases) {
      see(r.date);
    }
    for (final r in book.sales) {
      see(r.date);
    }
    for (final r in book.returns) {
      see(r.date);
    }
    for (final r in book.adjustments) {
      see(r.date);
    }
    for (final r in book.payments) {
      see(r.date);
    }
    for (final r in book.expenses) {
      see(r.date);
    }
    return first == null ? null : (first!, last!);
  }

  /// "Last backup" after this file is restored: a saved file is itself a
  /// backup made at [exportedAt]; a safety copy keeps the phone's own date.
  DateTime? get lastBackupAfterRestore => switch (kind) {
    BackupKind.backup => exportedAt,
    BackupKind.safetyCopy => settings.lastBackupAt,
  };
}

/// [backup] as the bytes of a file (UTF-8 JSON, no BOM).
Uint8List encodeBackup(Backup backup) {
  final book = backup.book;
  final settings = backup.settings;
  final json = <String, Object?>{
    'format': backupFormatId,
    'kind': backup.kind.name,
    'schemaVersion': backup.schemaVersion,
    'appVersion': backup.appVersion,
    'exportedAt': backup.exportedAt.toUtc().toIso8601String(),
    'moneyScale': backupMoneyScale,
    'currency': settings.currencyCode,
    'settings': _compact({
      'currencyCode': settings.currencyCode,
      'currencySymbol': settings.currencySymbol,
      'languageCode': settings.languageCode,
      'lastBackupAt': settings.lastBackupAt?.millisecondsSinceEpoch,
      'reopenedMonth': settings.reopenedMonth?.key,
      'remindersEnabled': settings.remindersEnabled,
    }),
    'tables': {
      'products': [
        for (final p in book.products)
          _compact({
            'id': p.id,
            'name': p.name,
            'sku': p.sku,
            'minStock': p.minStock,
            'isArchived': p.isArchived,
            'createdAt': p.createdAt.millisecondsSinceEpoch,
          }),
      ],
      'purchases': [
        for (final r in book.purchases)
          _compact({
            'id': r.id,
            'productId': r.productId,
            'quantity': r.quantity,
            'unitPrice': r.unitPrice.minorUnits,
            'date': r.date.key,
            'note': r.note,
            'supplier': r.supplier,
            'isOpeningStock': r.isOpeningStock,
            'createdAt': r.createdAt.millisecondsSinceEpoch,
            'updatedAt': r.updatedAt.millisecondsSinceEpoch,
          }),
      ],
      'sales': [
        for (final r in book.sales)
          _compact({
            'id': r.id,
            'productId': r.productId,
            'quantity': r.quantity,
            'unitPrice': r.unitPrice.minorUnits,
            'date': r.date.key,
            'paymentStatus': r.paymentStatus.name,
            'channel': r.channel,
            'customerName': r.customerName,
            'dueDate': r.dueDate?.key,
            'note': r.note,
            'createdAt': r.createdAt.millisecondsSinceEpoch,
            'updatedAt': r.updatedAt.millisecondsSinceEpoch,
          }),
      ],
      'debtPayments': [
        for (final r in book.payments)
          {
            'id': r.id,
            'saleId': r.saleId,
            'amount': r.amount.minorUnits,
            'date': r.date.key,
            'createdAt': r.createdAt.millisecondsSinceEpoch,
          },
      ],
      'saleReturns': [
        for (final r in book.returns)
          _compact({
            'id': r.id,
            'saleId': r.saleId,
            'quantity': r.quantity,
            'date': r.date.key,
            'note': r.note,
            'createdAt': r.createdAt.millisecondsSinceEpoch,
          }),
      ],
      'stockAdjustments': [
        for (final r in book.adjustments)
          _compact({
            'id': r.id,
            'productId': r.productId,
            'quantityDelta': r.quantityDelta,
            'reason': r.reason.name,
            'date': r.date.key,
            'note': r.note,
            'createdAt': r.createdAt.millisecondsSinceEpoch,
          }),
      ],
      'expenseCategories': [
        for (final c in book.expenseCategories)
          _compact({
            'id': c.id,
            'systemKey': c.systemKey?.name,
            'customName': c.customName,
            'isArchived': c.isArchived,
          }),
      ],
      'expenses': [
        for (final r in book.expenses)
          _compact({
            'id': r.id,
            'amount': r.amount.minorUnits,
            'categoryId': r.categoryId,
            'date': r.date.key,
            'note': r.note,
            'createdAt': r.createdAt.millisecondsSinceEpoch,
            'updatedAt': r.updatedAt.millisecondsSinceEpoch,
          }),
      ],
    },
  };
  return utf8.encode(jsonEncode(json));
}

Map<String, Object?> _compact(Map<String, Object?> row) =>
    row..removeWhere((_, value) => value == null);

/// Reads a backup file. Throws [BackupException] when it can't be restored;
/// a returned [Backup] is complete and consistent (ids unique, every link
/// points at an existing row, names unique, at least one active expense
/// category).
Backup decodeBackup(Uint8List bytes) {
  if (bytes.length > maxBackupBytes) {
    throw const BackupException(BackupProblem.notBackup, 'too large');
  }
  final String text;
  try {
    text = utf8.decode(bytes);
  } on FormatException {
    throw const BackupException(BackupProblem.notBackup, 'not UTF-8');
  }
  // A file opened and saved in an editor may have gained a BOM.
  final body = text.startsWith('﻿') ? text.substring(1) : text;
  final Object? json;
  try {
    json = jsonDecode(body);
  } on FormatException catch (error) {
    // A cut-off or edited backup still names its format near the top.
    final looksLikeBackup = body.contains('"$backupFormatId"');
    throw BackupException(
      looksLikeBackup ? BackupProblem.damaged : BackupProblem.notBackup,
      'JSON: ${error.message}',
    );
  }
  if (json is! Map<String, Object?> || json['format'] != backupFormatId) {
    throw const BackupException(BackupProblem.notBackup, 'format');
  }
  final top = _Fields(json, 'file');
  final version = top.integer('schemaVersion', min: 1);
  if (version > backupSchemaVersion) {
    throw BackupException(BackupProblem.tooNew, 'schema v$version');
  }
  // Older schemas would be upgraded here, one step at a time.
  if (top.integer('moneyScale') != backupMoneyScale) {
    throw const BackupException(BackupProblem.damaged, 'moneyScale');
  }
  final kindName = top.optionalText('kind') ?? BackupKind.backup.name;
  final kind = BackupKind.values.where((k) => k.name == kindName).firstOrNull;
  if (kind == null) throw const BackupException(BackupProblem.damaged, 'kind');
  final exportedAt = DateTime.tryParse(top.text('exportedAt'));
  if (exportedAt == null) {
    throw const BackupException(BackupProblem.damaged, 'exportedAt');
  }
  final settings = _decodeSettings(top.object('settings'));
  final book = _decodeBook(top.object('tables'));
  return Backup(
    kind: kind,
    schemaVersion: version,
    appVersion: top.optionalText('appVersion') ?? '',
    exportedAt: exportedAt.toUtc(),
    settings: settings,
    book: book,
  );
}

/// Longest stored currency symbol (spec §4.7.13).
const int _maxSymbolLength = 8;

AppSettings _decodeSettings(_Fields f) {
  final code = f.text('currencyCode');
  final symbol = f.text('currencySymbol').trim();
  if (code.isEmpty || symbol.isEmpty || symbol.length > _maxSymbolLength) {
    throw const BackupException(BackupProblem.damaged, 'settings currency');
  }
  final language = f.optionalText('languageCode');
  final reopened = f.optionalInt('reopenedMonth');
  return AppSettings(
    currencyCode: code,
    currencySymbol: symbol,
    // An unknown language falls back to the default rather than fail the
    // restore.
    languageCode: const {'uz', 'ru'}.contains(language) ? language : null,
    lastBackupAt: f.optionalInstant('lastBackupAt'),
    reopenedMonth: reopened == null ? null : f.month('reopenedMonth'),
    remindersEnabled: f.flag('remindersEnabled', fallback: true),
    onboardingDone: true,
  );
}

Book _decodeBook(_Fields tables) {
  final productKeys = <String>{};
  final products = tables.rows('products', (f) {
    final name = normalizeDisplayName(f.text('name'));
    if (name.isEmpty || !productKeys.add(nameKey(name))) {
      throw BackupException(BackupProblem.damaged, '${f.where}: name');
    }
    return Product(
      id: f.id(),
      name: name,
      sku: f.optionalText('sku'),
      minStock: f.optionalInt('minStock', max: InputLimits.maxQuantity),
      isArchived: f.flag('isArchived', fallback: false),
      createdAt: f.instant('createdAt'),
    );
  });
  final productIds = _ids(products.map((p) => p.id), 'products');

  final purchases = tables.rows(
    'purchases',
    (f) => Purchase(
      id: f.id(),
      productId: f.link('productId', productIds),
      quantity: f.quantity('quantity'),
      unitPrice: f.money('unitPrice'),
      date: f.date('date'),
      note: f.optionalText('note'),
      supplier: f.optionalText('supplier'),
      isOpeningStock: f.flag('isOpeningStock', fallback: false),
      createdAt: f.instant('createdAt'),
      updatedAt: f.instant('updatedAt'),
    ),
  );
  _ids(purchases.map((r) => r.id), 'purchases');

  final sales = tables.rows('sales', (f) {
    final status = f.choice('paymentStatus', PaymentStatus.values);
    final due = f.optionalInt('dueDate');
    return Sale(
      id: f.id(),
      productId: f.link('productId', productIds),
      quantity: f.quantity('quantity'),
      unitPrice: f.money('unitPrice'),
      date: f.date('date'),
      paymentStatus: status,
      channel: f.optionalText('channel'),
      customerName: f.optionalText('customerName'),
      dueDate: due == null ? null : f.date('dueDate'),
      note: f.optionalText('note'),
      createdAt: f.instant('createdAt'),
      updatedAt: f.instant('updatedAt'),
    );
  });
  final saleIds = _ids(sales.map((r) => r.id), 'sales');

  final payments = tables.rows(
    'debtPayments',
    (f) => DebtPayment(
      id: f.id(),
      saleId: f.link('saleId', saleIds),
      amount: f.money('amount', positive: true),
      date: f.date('date'),
      createdAt: f.instant('createdAt'),
    ),
  );
  _ids(payments.map((r) => r.id), 'debtPayments');

  final returns = tables.rows(
    'saleReturns',
    (f) => SaleReturn(
      id: f.id(),
      saleId: f.link('saleId', saleIds),
      quantity: f.quantity('quantity'),
      date: f.date('date'),
      note: f.optionalText('note'),
      createdAt: f.instant('createdAt'),
    ),
  );
  _ids(returns.map((r) => r.id), 'saleReturns');

  final adjustments = tables.rows('stockAdjustments', (f) {
    final delta = f.integer(
      'quantityDelta',
      min: -InputLimits.maxQuantity,
      max: InputLimits.maxQuantity,
    );
    if (delta == 0) {
      throw BackupException(BackupProblem.damaged, '${f.where}: delta');
    }
    return StockAdjustment(
      id: f.id(),
      productId: f.link('productId', productIds),
      quantityDelta: delta,
      reason: f.choice('reason', AdjustmentReason.values),
      date: f.date('date'),
      note: f.optionalText('note'),
      createdAt: f.instant('createdAt'),
    );
  });
  _ids(adjustments.map((r) => r.id), 'stockAdjustments');

  final systemKeys = <ExpenseCategoryKey>{};
  final categories = tables.rows('expenseCategories', (f) {
    final keyName = f.optionalText('systemKey');
    final key = keyName == null
        ? null
        : f.choice('systemKey', ExpenseCategoryKey.values);
    final custom = f.optionalText('customName');
    if ((key == null && custom == null) ||
        (key != null && !systemKeys.add(key))) {
      throw BackupException(BackupProblem.damaged, '${f.where}: category');
    }
    return ExpenseCategory(
      id: f.id(),
      systemKey: key,
      customName: custom,
      isArchived: f.flag('isArchived', fallback: false),
    );
  });
  final categoryIds = _ids(categories.map((c) => c.id), 'expenseCategories');
  // Expenses always need a category to pick (spec §4.7.13).
  if (!categories.any((c) => !c.isArchived)) {
    throw const BackupException(BackupProblem.damaged, 'no active category');
  }

  final expenses = tables.rows(
    'expenses',
    (f) => Expense(
      id: f.id(),
      amount: f.money('amount', positive: true),
      categoryId: f.link('categoryId', categoryIds),
      date: f.date('date'),
      note: f.optionalText('note'),
      createdAt: f.instant('createdAt'),
      updatedAt: f.instant('updatedAt'),
    ),
  );
  _ids(expenses.map((r) => r.id), 'expenses');

  return Book(
    products: products,
    purchases: purchases,
    sales: sales,
    returns: returns,
    adjustments: adjustments,
    payments: payments,
    expenseCategories: categories,
    expenses: expenses,
  );
}

/// The ids of a table; a repeated id makes the file damaged.
Set<int> _ids(Iterable<int> ids, String table) {
  final seen = <int>{};
  for (final id in ids) {
    if (!seen.add(id)) {
      throw BackupException(BackupProblem.damaged, '$table: id $id twice');
    }
  }
  return seen;
}

/// Largest id accepted (JavaScript-safe integers).
const int _maxSafeInteger = 9007199254740991;

/// Latest instant a `DateTime` can hold (year 275760).
const int _maxMillis = 8640000000000000;

/// Typed access to one JSON object; anything missing or of the wrong type
/// makes the file damaged.
final class _Fields {
  _Fields(this._map, this.where);

  final Map<String, Object?> _map;

  /// "sales[12]" — for the log.
  final String where;

  Never _bad(String key) =>
      throw BackupException(BackupProblem.damaged, '$where.$key');

  _Fields object(String key) {
    final value = _map[key];
    if (value is! Map<String, Object?>) _bad(key);
    return _Fields(value, key);
  }

  List<T> rows<T>(String key, T Function(_Fields row) read) {
    final value = _map[key];
    if (value is! List<Object?>) _bad(key);
    return [
      for (final (i, row) in value.indexed)
        if (row is Map<String, Object?>)
          read(_Fields(row, '$key[$i]'))
        else
          _bad('$key[$i]'),
    ];
  }

  int integer(String key, {int min = 0, int max = _maxSafeInteger}) {
    final value = _map[key];
    if (value is! int || value < min || value > max) _bad(key);
    return value;
  }

  int? optionalInt(String key, {int min = 0, int max = _maxSafeInteger}) =>
      _map[key] == null ? null : integer(key, min: min, max: max);

  int id() => integer('id', min: 1);

  /// An id that must exist in [ids].
  int link(String key, Set<int> ids) {
    final value = integer(key, min: 1);
    if (!ids.contains(value)) _bad(key);
    return value;
  }

  int quantity(String key) =>
      integer(key, min: 1, max: InputLimits.maxQuantity);

  Money money(String key, {bool positive = false}) => Money(
    integer(key, min: positive ? 1 : 0, max: InputLimits.maxAmount.minorUnits),
  );

  String text(String key) {
    final value = _map[key];
    if (value is! String) _bad(key);
    return value;
  }

  /// Empty text counts as none (the app never stores empty text).
  String? optionalText(String key) {
    if (_map[key] == null) return null;
    final value = text(key);
    return value.isEmpty ? null : value;
  }

  bool flag(String key, {required bool fallback}) {
    final value = _map[key];
    if (value == null) return fallback;
    if (value is! bool) _bad(key);
    return value;
  }

  CalendarDate date(String key) {
    try {
      return CalendarDate.fromKey(integer(key, min: 10101, max: 99991231));
    } on ArgumentError {
      _bad(key);
    }
  }

  YearMonth month(String key) {
    try {
      return YearMonth.fromKey(integer(key, min: 101, max: 999912));
    } on ArgumentError {
      _bad(key);
    }
  }

  DateTime instant(String key) => DateTime.fromMillisecondsSinceEpoch(
    integer(key, max: _maxMillis),
    isUtc: true,
  );

  DateTime? optionalInstant(String key) =>
      _map[key] == null ? null : instant(key);

  T choice<T extends Enum>(String key, List<T> values) {
    final name = text(key);
    for (final value in values) {
      if (value.name == name) return value;
    }
    _bad(key);
  }
}
