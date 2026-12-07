import 'dart:async';

import 'package:drift/drift.dart';
import 'package:sotuv_daftari/data/db/app_database.dart';
import 'package:sotuv_daftari/data/db/mappers.dart';
import 'package:sotuv_daftari/domain/entities/book.dart';
import 'package:sotuv_daftari/domain/repositories/book_repository.dart';

/// Reads the whole book and keeps one shared, live snapshot.
///
/// All listeners of [watchBook] share one reload pipeline (the database is
/// read once per change, however many screens listen); a new listener gets
/// the latest snapshot right away.
///
/// After a commit only the tables it touched are re-read; the other lists are
/// reused from the previous snapshot. A snapshot is published only when no
/// other commit was reported while it was being read, so a published book
/// never mixes tables from before and after one commit.
final class DriftBookRepository implements BookRepository {
  DriftBookRepository(this._db);

  final AppDatabase _db;

  late final StreamController<Book> _hub = StreamController.broadcast(
    onListen: _start,
    onCancel: _stop,
  );
  StreamSubscription<Set<TableUpdate>>? _updates;

  /// Bumped on every start/stop; a load from an older run is dropped.
  int _run = 0;
  bool _loading = false;
  bool _reloadAll = true;
  final Set<String> _changedTables = {};

  /// Last loaded state (possibly mid-change) and last published one.
  Book? _working;
  Book? _published;

  @override
  Future<Book> loadBook() => _load();

  /// Ends every live stream (app shutdown, tests).
  Future<void> dispose() async {
    _run++;
    await _updates?.cancel();
    _updates = null;
    await _hub.close();
  }

  @override
  Stream<Book> watchBook() {
    late final StreamController<Book> controller;
    StreamSubscription<Book>? subscription;
    controller = StreamController<Book>(
      onListen: () {
        final latest = _published;
        if (latest != null && _updates != null) controller.add(latest);
        subscription = _hub.stream.listen(
          controller.add,
          onError: controller.addError,
          onDone: controller.close,
        );
      },
      onCancel: () async {
        await subscription?.cancel();
        // Not awaited: a closing stream waits for this callback first.
        unawaited(controller.close());
      },
    );
    return controller.stream;
  }

  void _start() {
    _run++;
    _reloadAll = true;
    _changedTables.clear();
    _updates = _db
        .tableUpdates(TableUpdateQuery.onAllTables(_db.bookTables))
        .listen((updates) {
          final names = _db.bookTables.map((t) => t.actualTableName).toSet();
          _changedTables.addAll(
            updates.map((u) => u.table).where(names.contains),
          );
          unawaited(_pump());
        });
    unawaited(_pump());
  }

  Future<void> _stop() async {
    _run++;
    final updates = _updates;
    _updates = null;
    _working = null;
    _published = null;
    await updates?.cancel();
  }

  Future<void> _pump() async {
    if (_loading) return; // the running loop picks the new work up
    _loading = true;
    try {
      while (_updates != null && (_reloadAll || _changedTables.isNotEmpty)) {
        final run = _run;
        final only = _reloadAll ? null : {..._changedTables};
        _reloadAll = false;
        _changedTables.clear();
        final Book book;
        try {
          book = await _load(previous: _working, only: only);
        } on Object catch (error, stack) {
          if (run == _run) _hub.addError(error, stack);
          break; // the next commit retries
        }
        if (run != _run) continue; // restarted meanwhile: full reload
        _working = book;
        if (!_reloadAll && _changedTables.isEmpty) {
          _published = book;
          _hub.add(book);
        }
      }
    } finally {
      _loading = false;
    }
  }

  /// Reads the tables named in [only] (all when null or without [previous])
  /// inside one transaction; the rest are shared with [previous].
  Future<Book> _load({Book? previous, Set<String>? only}) =>
      _db.transaction(() async {
        final db = _db;
        final full = previous == null || only == null;
        Future<List<E>?> read<T extends Table, R, E>(
          TableInfo<T, R> table,
          Expression<int> id,
          E Function(R row) toEntity,
        ) async {
          if (!full && !only.contains(table.actualTableName)) return null;
          return [for (final row in await _all(table, id)) toEntity(row)];
        }

        final products = await read(
          db.products,
          db.products.id,
          (ProductRow r) => r.toEntity(),
        );
        final purchases = await read(
          db.purchases,
          db.purchases.id,
          (PurchaseRow r) => r.toEntity(),
        );
        final sales = await read(
          db.sales,
          db.sales.id,
          (SaleRow r) => r.toEntity(),
        );
        final returns = await read(
          db.saleReturns,
          db.saleReturns.id,
          (SaleReturnRow r) => r.toEntity(),
        );
        final adjustments = await read(
          db.stockAdjustments,
          db.stockAdjustments.id,
          (StockAdjustmentRow r) => r.toEntity(),
        );
        final payments = await read(
          db.debtPayments,
          db.debtPayments.id,
          (DebtPaymentRow r) => r.toEntity(),
        );
        final categories = await read(
          db.expenseCategories,
          db.expenseCategories.id,
          (ExpenseCategoryRow r) => r.toEntity(),
        );
        final expenses = await read(
          db.expenses,
          db.expenses.id,
          (ExpenseRow r) => r.toEntity(),
        );
        return (previous ?? Book.empty).copyWith(
          products: products,
          purchases: purchases,
          sales: sales,
          returns: returns,
          adjustments: adjustments,
          payments: payments,
          expenseCategories: categories,
          expenses: expenses,
        );
      });

  Future<List<R>> _all<T extends HasResultSet, R>(
    ResultSetImplementation<T, R> table,
    Expression<int> id,
  ) => (_db.select(table)..orderBy([(_) => OrderingTerm.asc(id)])).get();
}
