import 'package:drift/drift.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/core/text/name_key.dart';
import 'package:sotuv_daftari/data/db/app_database.dart';
import 'package:sotuv_daftari/data/db/mappers.dart';
import 'package:sotuv_daftari/data/repositories/write_support.dart';
import 'package:sotuv_daftari/domain/entities/debt_payment.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/purchase.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/entities/sale_return.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';
import 'package:sotuv_daftari/domain/reports/debts.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';
import 'package:sotuv_daftari/domain/rules/sale_rules.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';

// Drift implementations of the dated-record repositories. Every method runs
// in one transaction: rules are checked against the data as it is inside
// that transaction, then written. See `record_repositories.dart` for the
// shared rules (month lock, undo).

final class DriftPurchaseRepository implements PurchaseRepository {
  DriftPurchaseRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  @override
  Future<Purchase> add(PurchaseDraft draft) => _db.transaction(() async {
    final context = await _db.loadWriteContext(_clock);
    throwIfRejected(validatePurchaseDraft(draft, context));
    await _db.requireProduct(draft.productId, active: true);
    final now = nowUtc(_clock);
    final row = await _db
        .into(_db.purchases)
        .insertReturning(
          PurchasesCompanion.insert(
            productId: draft.productId,
            quantity: draft.quantity,
            unitPrice: draft.unitPrice,
            date: draft.date,
            note: Value(cleanNote(draft.note)),
            supplier: Value(cleanLine(draft.supplier)),
            isOpeningStock: Value(draft.isOpeningStock),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return row.toEntity();
  });

  @override
  Future<Purchase> update(int id, PurchaseDraft draft) =>
      _db.transaction(() async {
        final context = await _db.loadWriteContext(_clock);
        final old = await _require(id);
        throwIfRejected(context.checkExistingDate(old.date));
        throwIfRejected(validatePurchaseDraft(draft, context));
        await _db.requireProduct(
          draft.productId,
          active: draft.productId != old.productId,
        );
        final rows =
            await (_db.update(
              _db.purchases,
            )..where((p) => p.id.equals(id))).writeReturning(
              PurchasesCompanion(
                productId: Value(draft.productId),
                quantity: Value(draft.quantity),
                unitPrice: Value(draft.unitPrice),
                date: Value(draft.date),
                note: Value(cleanNote(draft.note)),
                supplier: Value(cleanLine(draft.supplier)),
                isOpeningStock: Value(draft.isOpeningStock),
                updatedAt: Value(nowUtc(_clock)),
              ),
            );
        return rows.single.toEntity();
      });

  @override
  Future<Purchase> delete(int id) => _db.transaction(() async {
    final context = await _db.loadWriteContext(_clock);
    final old = await _require(id);
    throwIfRejected(context.checkExistingDate(old.date));
    await (_db.delete(_db.purchases)..where((p) => p.id.equals(id))).go();
    return old.toEntity();
  });

  @override
  Future<void> undoDelete(Purchase purchase) => _db.transaction(() async {
    if (await _find(purchase.id) != null) return;
    await _db.requireProduct(purchase.productId);
    await _db
        .into(_db.purchases)
        .insert(
          PurchasesCompanion.insert(
            id: Value(purchase.id),
            productId: purchase.productId,
            quantity: purchase.quantity,
            unitPrice: purchase.unitPrice,
            date: purchase.date,
            note: Value(purchase.note),
            supplier: Value(purchase.supplier),
            isOpeningStock: Value(purchase.isOpeningStock),
            createdAt: purchase.createdAt,
            updatedAt: purchase.updatedAt,
          ),
        );
  });

  Future<PurchaseRow?> _find(int id) => (_db.select(
    _db.purchases,
  )..where((p) => p.id.equals(id))).getSingleOrNull();

  Future<PurchaseRow> _require(int id) async =>
      await _find(id) ?? (throw const WriteRejected(WriteRejection.notFound));
}

final class DriftSaleRepository implements SaleRepository {
  DriftSaleRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  @override
  Future<Sale> add(SaleDraft draft, {Money? paidNow}) =>
      _db.transaction(() async {
        final context = await _db.loadWriteContext(_clock);
        throwIfRejected(validateSaleDraft(draft, context));
        throwIfRejected(validatePaidNow(draft, paidNow));
        await _db.requireProduct(draft.productId, active: true);
        final now = nowUtc(_clock);
        final row = await _db
            .into(_db.sales)
            .insertReturning(_companion(draft, createdAt: now, updatedAt: now));
        if (paidNow != null) {
          await _db
              .into(_db.debtPayments)
              .insert(
                DebtPaymentsCompanion.insert(
                  saleId: row.id,
                  amount: paidNow,
                  date: draft.date,
                  createdAt: now,
                ),
              );
        }
        return row.toEntity();
      });

  @override
  Future<Sale> update(int id, SaleDraft draft) => _db.transaction(() async {
    final context = await _db.loadWriteContext(_clock);
    final old = await _db.requireSale(id);
    throwIfRejected(context.checkExistingDate(old.date));
    final returns = await _db.returnsOfSales([id]);
    final payments = await _db.paymentsOfSales([id]);
    throwIfRejected(
      validateSaleDraft(
        draft,
        context,
        returns: returns.map((r) => r.toEntity()),
        payments: payments.map((p) => p.toEntity()),
      ),
    );
    await _db.requireProduct(
      draft.productId,
      active: draft.productId != old.productId,
    );
    final rows = await (_db.update(_db.sales)..where((s) => s.id.equals(id)))
        .writeReturning(
          _companion(
            draft,
            createdAt: old.createdAt,
            updatedAt: nowUtc(_clock),
          ),
        );
    return rows.single.toEntity();
  });

  @override
  Future<DeletedSale> delete(int id) => _db.transaction(() async {
    final context = await _db.loadWriteContext(_clock);
    final sale = await _db.requireSale(id);
    final returns = await _db.returnsOfSales([id]);
    final payments = await _db.paymentsOfSales([id]);
    for (final date in [
      sale.date,
      ...returns.map((r) => r.date),
      ...payments.map((p) => p.date),
    ]) {
      throwIfRejected(context.checkExistingDate(date));
    }
    await (_db.delete(
      _db.debtPayments,
    )..where((p) => p.saleId.equals(id))).go();
    await (_db.delete(_db.saleReturns)..where((r) => r.saleId.equals(id))).go();
    await (_db.delete(_db.sales)..where((s) => s.id.equals(id))).go();
    return DeletedSale(
      sale: sale.toEntity(),
      returns: [for (final r in returns) r.toEntity()],
      payments: [for (final p in payments) p.toEntity()],
    );
  });

  @override
  Future<void> undoDelete(DeletedSale deleted) => _db.transaction(() async {
    final sale = deleted.sale;
    final existing = await (_db.select(
      _db.sales,
    )..where((s) => s.id.equals(sale.id))).getSingleOrNull();
    if (existing != null) return;
    await _db.requireProduct(sale.productId);
    // Only what `delete` produced: rows of this sale, consistent quantities.
    var returned = 0;
    for (final r in deleted.returns) {
      returned += r.quantity;
    }
    if (deleted.returns.any((r) => r.saleId != sale.id) ||
        deleted.payments.any((p) => p.saleId != sale.id)) {
      throw const WriteRejected(WriteRejection.notFound);
    }
    if (returned > sale.quantity) {
      throw const WriteRejected(WriteRejection.returnTooMany);
    }
    await _db
        .into(_db.sales)
        .insert(
          _companion(
            SaleDraft(
              productId: sale.productId,
              quantity: sale.quantity,
              unitPrice: sale.unitPrice,
              date: sale.date,
              paymentStatus: sale.paymentStatus,
              channel: sale.channel,
              customerName: sale.customerName,
              dueDate: sale.dueDate,
              note: sale.note,
            ),
            id: sale.id,
            createdAt: sale.createdAt,
            updatedAt: sale.updatedAt,
          ),
        );
    await _db.batch((b) {
      b
        ..insertAll(_db.saleReturns, [
          for (final r in deleted.returns) _returnCompanion(r),
        ])
        ..insertAll(_db.debtPayments, [
          for (final p in deleted.payments) _paymentCompanion(p),
        ]);
    });
  });

  SalesCompanion _companion(
    SaleDraft draft, {
    required DateTime createdAt,
    required DateTime updatedAt,
    int? id,
  }) => SalesCompanion.insert(
    id: id == null ? const Value.absent() : Value(id),
    productId: draft.productId,
    quantity: draft.quantity,
    unitPrice: draft.unitPrice,
    date: draft.date,
    paymentStatus: draft.paymentStatus,
    channel: Value(cleanLine(draft.channel)),
    customerName: Value(cleanLine(draft.customerName)),
    dueDate: Value(draft.isOwed ? draft.dueDate : null),
    note: Value(cleanNote(draft.note)),
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

final class DriftSaleReturnRepository implements SaleReturnRepository {
  DriftSaleReturnRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  @override
  Future<SaleReturn> add(SaleReturnDraft draft) => _db.transaction(() async {
    final context = await _db.loadWriteContext(_clock);
    final sale = (await _db.requireSale(draft.saleId)).toEntity();
    final returns = await _db.returnsOfSales([sale.id]);
    throwIfRejected(
      validateReturnDraft(
        draft,
        sale,
        returns.map((r) => r.toEntity()),
        context,
      ),
    );
    final row = await _db
        .into(_db.saleReturns)
        .insertReturning(
          SaleReturnsCompanion.insert(
            saleId: draft.saleId,
            quantity: draft.quantity,
            date: draft.date,
            note: Value(cleanNote(draft.note)),
            createdAt: nowUtc(_clock),
          ),
        );
    return row.toEntity();
  });

  @override
  Future<SaleReturn> update(int id, SaleReturnDraft draft) =>
      _db.transaction(() async {
        final context = await _db.loadWriteContext(_clock);
        final old = await _require(id);
        throwIfRejected(context.checkExistingDate(old.date));
        if (draft.saleId != old.saleId) {
          throw const WriteRejected(WriteRejection.returnSaleChanged);
        }
        final sale = (await _db.requireSale(old.saleId)).toEntity();
        final returns = await _db.returnsOfSales([sale.id]);
        throwIfRejected(
          validateReturnDraft(
            draft,
            sale,
            returns.map((r) => r.toEntity()),
            context,
            editingReturnId: id,
          ),
        );
        final rows =
            await (_db.update(
              _db.saleReturns,
            )..where((r) => r.id.equals(id))).writeReturning(
              SaleReturnsCompanion(
                quantity: Value(draft.quantity),
                date: Value(draft.date),
                note: Value(cleanNote(draft.note)),
              ),
            );
        return rows.single.toEntity();
      });

  @override
  Future<SaleReturn> delete(int id) => _db.transaction(() async {
    final context = await _db.loadWriteContext(_clock);
    final old = await _require(id);
    throwIfRejected(context.checkExistingDate(old.date));
    await (_db.delete(_db.saleReturns)..where((r) => r.id.equals(id))).go();
    return old.toEntity();
  });

  @override
  Future<void> undoDelete(SaleReturn saleReturn) => _db.transaction(() async {
    if (await _find(saleReturn.id) != null) return;
    final sale = (await _db.requireSale(saleReturn.saleId)).toEntity();
    final returns = await _db.returnsOfSales([sale.id]);
    if (saleReturn.quantity >
        returnableQuantity(sale, returns.map((r) => r.toEntity()))) {
      throw const WriteRejected(WriteRejection.returnTooMany);
    }
    await _db.into(_db.saleReturns).insert(_returnCompanion(saleReturn));
  });

  Future<SaleReturnRow?> _find(int id) => (_db.select(
    _db.saleReturns,
  )..where((r) => r.id.equals(id))).getSingleOrNull();

  Future<SaleReturnRow> _require(int id) async =>
      await _find(id) ?? (throw const WriteRejected(WriteRejection.notFound));
}

final class DriftStockAdjustmentRepository
    implements StockAdjustmentRepository {
  DriftStockAdjustmentRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  @override
  Future<StockAdjustment> add(StockAdjustmentDraft draft) =>
      _db.transaction(() async {
        final context = await _db.loadWriteContext(_clock);
        throwIfRejected(validateAdjustmentDraft(draft, context));
        await _db.requireProduct(draft.productId, active: true);
        final row = await _db
            .into(_db.stockAdjustments)
            .insertReturning(
              StockAdjustmentsCompanion.insert(
                productId: draft.productId,
                quantityDelta: draft.quantityDelta,
                reason: draft.reason,
                date: draft.date,
                note: Value(cleanNote(draft.note)),
                createdAt: nowUtc(_clock),
              ),
            );
        return row.toEntity();
      });

  @override
  Future<StockAdjustment> update(int id, StockAdjustmentDraft draft) =>
      _db.transaction(() async {
        final context = await _db.loadWriteContext(_clock);
        final old = await _require(id);
        throwIfRejected(context.checkExistingDate(old.date));
        throwIfRejected(validateAdjustmentDraft(draft, context));
        await _db.requireProduct(
          draft.productId,
          active: draft.productId != old.productId,
        );
        final rows =
            await (_db.update(
              _db.stockAdjustments,
            )..where((a) => a.id.equals(id))).writeReturning(
              StockAdjustmentsCompanion(
                productId: Value(draft.productId),
                quantityDelta: Value(draft.quantityDelta),
                reason: Value(draft.reason),
                date: Value(draft.date),
                note: Value(cleanNote(draft.note)),
              ),
            );
        return rows.single.toEntity();
      });

  @override
  Future<StockAdjustment> delete(int id) => _db.transaction(() async {
    final context = await _db.loadWriteContext(_clock);
    final old = await _require(id);
    throwIfRejected(context.checkExistingDate(old.date));
    await (_db.delete(
      _db.stockAdjustments,
    )..where((a) => a.id.equals(id))).go();
    return old.toEntity();
  });

  @override
  Future<void> undoDelete(StockAdjustment adjustment) =>
      _db.transaction(() async {
        if (await _find(adjustment.id) != null) return;
        await _db.requireProduct(adjustment.productId);
        await _db
            .into(_db.stockAdjustments)
            .insert(
              StockAdjustmentsCompanion.insert(
                id: Value(adjustment.id),
                productId: adjustment.productId,
                quantityDelta: adjustment.quantityDelta,
                reason: adjustment.reason,
                date: adjustment.date,
                note: Value(adjustment.note),
                createdAt: adjustment.createdAt,
              ),
            );
      });

  Future<StockAdjustmentRow?> _find(int id) => (_db.select(
    _db.stockAdjustments,
  )..where((a) => a.id.equals(id))).getSingleOrNull();

  Future<StockAdjustmentRow> _require(int id) async =>
      await _find(id) ?? (throw const WriteRejected(WriteRejection.notFound));
}

final class DriftDebtPaymentRepository implements DebtPaymentRepository {
  DriftDebtPaymentRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  @override
  Future<DebtPayment> add({
    required int saleId,
    required Money amount,
    required CalendarDate date,
  }) => _db.transaction(() async {
    final context = await _db.loadWriteContext(_clock);
    final sale = await _db.requireSale(saleId);
    if (sale.paymentStatus != PaymentStatus.owed) {
      throw const WriteRejected(WriteRejection.saleNotOwed);
    }
    final debt = (await _debts([sale], context.today)).single;
    throwIfRejected(validateDebtPayment(debt, amount, date, context));
    final row = await _db
        .into(_db.debtPayments)
        .insertReturning(
          DebtPaymentsCompanion.insert(
            saleId: saleId,
            amount: amount,
            date: date,
            createdAt: nowUtc(_clock),
          ),
        );
    return row.toEntity();
  });

  @override
  Future<LumpSumResult> addLumpSum({
    required String customerKey,
    required Money amount,
    required CalendarDate date,
  }) => _db.transaction(() async {
    final context = await _db.loadWriteContext(_clock);
    throwIfRejected(validateLumpSum(amount, date, context));
    final owed =
        await (_db.select(_db.sales)..where(
              (s) =>
                  s.paymentStatus.equalsValue(PaymentStatus.owed) &
                  s.date.isSmallerOrEqualValue(date.key),
            ))
            .get();
    final ofCustomer = [
      for (final s in owed)
        if (nameKey(s.customerName ?? '') == customerKey) s,
    ];
    final allocation = allocateLumpSum(
      amount,
      await _debts(ofCustomer, context.today),
    );
    final now = nowUtc(_clock);
    final payments = <DebtPayment>[];
    for (final part in allocation.allocations) {
      final row = await _db
          .into(_db.debtPayments)
          .insertReturning(
            DebtPaymentsCompanion.insert(
              saleId: part.saleId,
              amount: part.amount,
              date: date,
              createdAt: now,
            ),
          );
      payments.add(row.toEntity());
    }
    return LumpSumResult(payments: payments, unapplied: allocation.unapplied);
  });

  @override
  Future<DebtPayment> update(
    int id, {
    required Money amount,
    required CalendarDate date,
  }) => _db.transaction(() async {
    final context = await _db.loadWriteContext(_clock);
    final old = await (_db.select(
      _db.debtPayments,
    )..where((p) => p.id.equals(id))).getSingleOrNull();
    if (old == null) throw const WriteRejected(WriteRejection.notFound);
    throwIfRejected(context.checkExistingDate(old.date));
    final sale = await _db.requireSale(old.saleId);
    if (sale.paymentStatus != PaymentStatus.owed) {
      throw const WriteRejected(WriteRejection.saleNotOwed);
    }
    // What the sale owes without this payment.
    final debt = (await _debts(
      [sale],
      context.today,
      exceptPaymentId: id,
    )).single;
    throwIfRejected(validateDebtPayment(debt, amount, date, context));
    await (_db.update(_db.debtPayments)..where((p) => p.id.equals(id))).write(
      DebtPaymentsCompanion(amount: Value(amount), date: Value(date)),
    );
    return old.toEntity().copyWith(amount: amount, date: date);
  });

  @override
  Future<List<DebtPayment>> delete(List<int> ids) => _db.transaction(() async {
    final context = await _db.loadWriteContext(_clock);
    final rows =
        await (_db.select(_db.debtPayments)
              ..where((p) => p.id.isIn(ids))
              ..orderBy([(p) => OrderingTerm.asc(p.id)]))
            .get();
    if (rows.length != ids.toSet().length) {
      throw const WriteRejected(WriteRejection.notFound);
    }
    for (final row in rows) {
      throwIfRejected(context.checkExistingDate(row.date));
    }
    await (_db.delete(_db.debtPayments)..where((p) => p.id.isIn(ids))).go();
    return [for (final row in rows) row.toEntity()];
  });

  @override
  Future<void> undoDelete(List<DebtPayment> payments) =>
      _db.transaction(() async {
        for (final payment in payments) {
          final existing = await (_db.select(
            _db.debtPayments,
          )..where((p) => p.id.equals(payment.id))).getSingleOrNull();
          if (existing != null) continue;
          await _db.requireSale(payment.saleId);
          await _db.into(_db.debtPayments).insert(_paymentCompanion(payment));
        }
      });

  Future<List<DebtStatus>> _debts(
    List<SaleRow> sales,
    CalendarDate today, {
    int? exceptPaymentId,
  }) async {
    final ids = [for (final s in sales) s.id];
    return computeDebts(
      sales: [for (final s in sales) s.toEntity()],
      returns: [for (final r in await _db.returnsOfSales(ids)) r.toEntity()],
      payments: [
        for (final p in await _db.paymentsOfSales(ids))
          if (p.id != exceptPaymentId) p.toEntity(),
      ],
      today: today,
    );
  }
}

SaleReturnsCompanion _returnCompanion(SaleReturn r) =>
    SaleReturnsCompanion.insert(
      id: Value(r.id),
      saleId: r.saleId,
      quantity: r.quantity,
      date: r.date,
      note: Value(r.note),
      createdAt: r.createdAt,
    );

DebtPaymentsCompanion _paymentCompanion(DebtPayment p) =>
    DebtPaymentsCompanion.insert(
      id: Value(p.id),
      saleId: p.saleId,
      amount: p.amount,
      date: p.date,
      createdAt: p.createdAt,
    );
