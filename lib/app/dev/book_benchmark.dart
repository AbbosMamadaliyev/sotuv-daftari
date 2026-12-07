import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/data/db/app_database.dart';
import 'package:sotuv_daftari/data/db/dev/synthetic_data.dart';
import 'package:sotuv_daftari/data/repositories/drift_book_repository.dart';
import 'package:sotuv_daftari/data/repositories/drift_record_repositories.dart';
import 'package:sotuv_daftari/domain/entities/book.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/ledger/ledger.dart';
import 'package:sotuv_daftari/domain/reports/debts.dart';
import 'package:sotuv_daftari/domain/reports/month_summary.dart';

/// Records for the startup benchmark: `--dart-define=SOTUV_BENCH=50000`
/// (debug builds only; 0 = off, tree-shaken from release builds).
const int benchmarkRecords = int.fromEnvironment('SOTUV_BENCH');

/// DEV TOOL (PLAN.md 3.5): measures the full read → ledger → dashboard path
/// on [records] synthetic records in a throw-away database file (the user's
/// database is never touched). Logs `[bench]` lines.
Future<void> runBookBenchmark({required int records}) async {
  final dir = await getTemporaryDirectory();
  final file = File(p.join(dir.path, 'sotuv_daftari_bench.sqlite'));
  if (file.existsSync()) file.deleteSync();
  final db = AppDatabase(NativeDatabase.createInBackground(file));
  const clock = SystemClock();
  final today = CalendarDate.fromDateTime(clock.now());
  try {
    final seedTime = await _time(
      () => seedSyntheticData(db, records: records, today: today),
    );
    final books = DriftBookRepository(db);
    late Book book;
    late Ledger ledger;
    for (var run = 1; run <= 3; run++) {
      final load = await _time(() async => book = await books.loadBook());
      final compute = await _time(
        () async => ledger = Ledger.compute(
          purchases: book.purchases,
          sales: book.sales,
          returns: book.returns,
          adjustments: book.adjustments,
        ),
      );
      final summary = await _time(
        () async => summarizeMonth(
          month: today.yearMonth,
          today: today,
          ledger: ledger,
          sales: book.sales,
          purchases: book.purchases,
          returns: book.returns,
          adjustments: book.adjustments,
          expenses: book.expenses,
        ),
      );
      final debts = await _time(
        () async => totalOutstanding(
          computeDebts(
            sales: book.sales,
            today: today,
            returns: book.returns,
            payments: book.payments,
          ),
        ),
      );
      debugPrint(
        '[bench] run $run: ${book.recordCount} records · load ${load}ms · '
        'ledger ${compute}ms · month ${summary}ms · debts ${debts}ms',
      );
    }

    // Save → fresh book on the stream (what a screen waits for).
    final stream = books.watchBook();
    final emissions = StreamIterator(stream);
    await emissions.moveNext();
    final latency = await _time(() async {
      await DriftSaleRepository(db, clock).add(
        SaleDraft(
          productId: 1,
          quantity: 1,
          unitPrice: const Money.major(1000),
          date: today,
        ),
      );
      await emissions.moveNext();
    });
    await emissions.cancel();
    debugPrint(
      '[bench] seed ${seedTime}ms · save → new book ${latency}ms '
      '(sqlite file ${(file.lengthSync() / 1024 / 1024).toStringAsFixed(1)} MB)',
    );
  } on Object catch (error, stack) {
    debugPrint('[bench] FAILED $error\n$stack');
  } finally {
    await db.close();
    if (file.existsSync()) file.deleteSync();
  }
}

Future<int> _time(Future<void> Function() body) async {
  final watch = Stopwatch()..start();
  await body();
  return watch.elapsedMilliseconds;
}
