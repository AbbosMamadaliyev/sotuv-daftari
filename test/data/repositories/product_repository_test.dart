import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';

import '../db_test_utils.dart';

void main() {
  late Repos r;

  setUp(() => r = Repos.fresh());
  tearDown(() => r.close());

  test(
    'creates a product with normalized text and a millisecond stamp',
    () async {
      final product = await r.products.create(
        const ProductDraft(name: '  Qizil   koʻylak ', sku: '  ', minStock: 3),
      );
      expect(product.name, 'Qizil koʻylak');
      expect(product.sku, isNull);
      expect(product.minStock, 3);
      expect(product.isArchived, isFalse);
      expect(product.createdAt.isUtc, isTrue);
      expect(product.createdAt.microsecond, 0);
      final book = await r.books.loadBook();
      expect(book.products.single, product);
    },
  );

  test('names are unique ignoring case, apostrophes, spaces and ё', () async {
    await r.products.create(const ProductDraft(name: "Qizil ko'ylak"));
    for (final name in ['qizil koʻylak', 'QIZIL  KOʼYLAK', 'qizil ko`ylak']) {
      await expectLater(
        r.products.create(ProductDraft(name: name)),
        rejects(WriteRejection.nameTaken),
      );
    }
    await r.products.create(const ProductDraft(name: 'Ёлка'));
    await expectLater(
      r.products.create(const ProductDraft(name: 'елка')),
      rejects(WriteRejection.nameTaken),
    );
  });

  test('an archived product still owns its name', () async {
    final id = await r.product('Soap');
    await r.products.setArchived(id, archived: true);
    await expectLater(
      r.products.create(const ProductDraft(name: 'soap')),
      rejects(WriteRejection.nameTaken),
    );
    await r.products.setArchived(id, archived: false);
    expect((await r.books.loadBook()).products.single.isArchived, isFalse);
  });

  test(
    'rename: own name in another case is fine, another name is not',
    () async {
      final a = await r.product('Pen');
      await r.product('Pencil');
      final renamed = await r.products.update(
        a,
        const ProductDraft(name: 'PEN'),
      );
      expect(renamed.name, 'PEN');
      await expectLater(
        r.products.update(a, const ProductDraft(name: 'pencil')),
        rejects(WriteRejection.nameTaken),
      );
    },
  );

  test('validates the draft', () async {
    await expectLater(
      r.products.create(const ProductDraft(name: '   ')),
      rejects(WriteRejection.nameEmpty),
    );
    await expectLater(
      r.products.create(ProductDraft(name: 'x' * (TextLimits.line + 1))),
      rejects(WriteRejection.textTooLong),
    );
    await expectLater(
      r.products.create(const ProductDraft(name: 'A', minStock: -1)),
      rejects(WriteRejection.invalidQuantity),
    );
    await expectLater(
      r.products.update(999, const ProductDraft(name: 'A')),
      rejects(WriteRejection.notFound),
    );
  });

  test('delete only without history; undo restores the same id', () async {
    final id = await r.product('Cup');
    final deleted = await r.products.delete(id);
    expect((await r.books.loadBook()).products, isEmpty);
    await r.products.undoDelete(deleted);
    await r.products.undoDelete(deleted); // idempotent
    expect((await r.books.loadBook()).products.single, deleted);

    await r.purchases.add(
      PurchaseDraft(
        productId: id,
        quantity: 1,
        unitPrice: m(10),
        date: d(2026, 12, 7),
      ),
    );
    await expectLater(
      r.products.delete(id),
      rejects(WriteRejection.productHasHistory),
    );
  });

  test('undo of a delete fails if the name was taken meanwhile', () async {
    final deleted = await r.products.delete(await r.product('Cup'));
    await r.product('CUP');
    await expectLater(
      r.products.undoDelete(deleted),
      rejects(WriteRejection.nameTaken),
    );
  });

  test(
    'archived products take no new records; old ones stay editable',
    () async {
      final id = await r.product('Lamp');
      final purchase = await r.purchases.add(
        PurchaseDraft(
          productId: id,
          quantity: 2,
          unitPrice: m(50),
          date: d(2026, 12, 7),
        ),
      );
      await r.products.setArchived(id, archived: true);
      await expectLater(
        r.purchases.add(
          PurchaseDraft(
            productId: id,
            quantity: 1,
            unitPrice: m(50),
            date: d(2026, 12, 7),
          ),
        ),
        rejects(WriteRejection.productArchived),
      );
      await expectLater(
        r.sell(id, 1, m(80), d(2026, 12, 7)),
        rejects(WriteRejection.productArchived),
      );
      final edited = await r.purchases.update(
        purchase.id,
        PurchaseDraft(
          productId: id,
          quantity: 3,
          unitPrice: m(50),
          date: d(2026, 12, 7),
        ),
      );
      expect(edited.quantity, 3);
    },
  );
}
