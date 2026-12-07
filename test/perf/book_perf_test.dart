@Tags(['perf'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/data/db/dev/synthetic_data.dart';
import 'package:sotuv_daftari/domain/ledger/ledger.dart';
import 'package:sotuv_daftari/domain/reports/month_summary.dart';

import '../data/db_test_utils.dart';

/// Host-side numbers for PLAN.md 3.5 (the simulator numbers come from
/// `--dart-define=SOTUV_BENCH=50000`). Prints timings; fails only on
/// order-of-magnitude regressions.
void main() {
  test('50k records: load + ledger + month summary', () async {
    final r = Repos.fresh();
    addTearDown(r.close);
    final today = d(2026, 12, 7);
    await seedSyntheticData(r.db, records: 50000, today: today);

    for (var run = 1; run <= 3; run++) {
      final watch = Stopwatch()..start();
      final book = await r.books.loadBook();
      final load = watch.elapsedMilliseconds;
      final ledger = Ledger.compute(
        purchases: book.purchases,
        sales: book.sales,
        returns: book.returns,
        adjustments: book.adjustments,
      );
      final compute = watch.elapsedMilliseconds - load;
      summarizeMonth(
        month: today.yearMonth,
        today: today,
        ledger: ledger,
        sales: book.sales,
        purchases: book.purchases,
        returns: book.returns,
        adjustments: book.adjustments,
        expenses: book.expenses,
      );
      final summary = watch.elapsedMilliseconds - load - compute;
      // ignore: avoid_print
      print(
        'run $run: ${book.recordCount} records · load ${load}ms · '
        'ledger ${compute}ms · month ${summary}ms',
      );
      expect(compute, lessThan(1000));
    }
  });
}
