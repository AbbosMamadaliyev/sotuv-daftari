import 'package:drift/drift.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/text/name_key.dart';
import 'package:sotuv_daftari/data/db/app_database.dart';
import 'package:sotuv_daftari/data/db/mappers.dart';
import 'package:sotuv_daftari/data/repositories/write_support.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/product.dart';
import 'package:sotuv_daftari/domain/repositories/product_repository.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';

final class DriftProductRepository implements ProductRepository {
  DriftProductRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  @override
  Future<Product> create(ProductDraft draft) => _db.transaction(() async {
    throwIfRejected(validateProductDraft(draft));
    final name = cleanLine(draft.name)!;
    final key = nameKey(name);
    await _ensureNameFree(key);
    final row = await _db
        .into(_db.products)
        .insertReturning(
          ProductsCompanion.insert(
            name: name,
            nameKey: key,
            sku: Value(cleanLine(draft.sku)),
            minStock: Value(draft.minStock),
            createdAt: nowUtc(_clock),
          ),
        );
    return row.toEntity();
  });

  @override
  Future<Product> update(int id, ProductDraft draft) =>
      _db.transaction(() async {
        throwIfRejected(validateProductDraft(draft));
        await _db.requireProduct(id);
        final name = cleanLine(draft.name)!;
        final key = nameKey(name);
        await _ensureNameFree(key, exceptId: id);
        final rows =
            await (_db.update(
              _db.products,
            )..where((p) => p.id.equals(id))).writeReturning(
              ProductsCompanion(
                name: Value(name),
                nameKey: Value(key),
                sku: Value(cleanLine(draft.sku)),
                minStock: Value(draft.minStock),
              ),
            );
        return rows.single.toEntity();
      });

  @override
  Future<void> setArchived(int id, {required bool archived}) =>
      _db.transaction(() async {
        await _db.requireProduct(id);
        await (_db.update(_db.products)..where((p) => p.id.equals(id))).write(
          ProductsCompanion(isArchived: Value(archived)),
        );
      });

  @override
  Future<Product> delete(int id) => _db.transaction(() async {
    final row = await _db.requireProduct(id);
    if (await _hasHistory(id)) {
      throw const WriteRejected(WriteRejection.productHasHistory);
    }
    await (_db.delete(_db.products)..where((p) => p.id.equals(id))).go();
    return row.toEntity();
  });

  @override
  Future<void> undoDelete(Product product) => _db.transaction(() async {
    final existing = await (_db.select(
      _db.products,
    )..where((p) => p.id.equals(product.id))).getSingleOrNull();
    if (existing != null) return;
    final key = nameKey(product.name);
    await _ensureNameFree(key);
    await _db
        .into(_db.products)
        .insert(
          ProductsCompanion.insert(
            id: Value(product.id),
            name: product.name,
            nameKey: key,
            sku: Value(product.sku),
            minStock: Value(product.minStock),
            isArchived: Value(product.isArchived),
            createdAt: product.createdAt,
          ),
        );
  });

  Future<void> _ensureNameFree(String key, {int? exceptId}) async {
    final query = _db.select(_db.products)..where((p) => p.nameKey.equals(key));
    if (exceptId != null) query.where((p) => p.id.equals(exceptId).not());
    if (await query.getSingleOrNull() != null) {
      throw const WriteRejected(WriteRejection.nameTaken);
    }
  }

  Future<bool> _hasHistory(int productId) async {
    final row = await _db
        .customSelect(
          'SELECT EXISTS (SELECT 1 FROM purchases WHERE product_id = ?1) '
          'OR EXISTS (SELECT 1 FROM sales WHERE product_id = ?1) '
          'OR EXISTS (SELECT 1 FROM stock_adjustments WHERE product_id = ?1) '
          'AS used',
          variables: [Variable.withInt(productId)],
          readsFrom: {_db.purchases, _db.sales, _db.stockAdjustments},
        )
        .getSingle();
    return row.read<bool>('used');
  }
}
