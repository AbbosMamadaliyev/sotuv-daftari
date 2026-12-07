import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/product.dart';

/// Products (spec §3). Every method throws `WriteRejected` when a rule is
/// broken; nothing is written then.
abstract interface class ProductRepository {
  /// Rejects a name that another product — active or archived — already has
  /// (`nameTaken`); the UI offers "Restore" for an archived match.
  Future<Product> create(ProductDraft draft);

  Future<Product> update(int id, ProductDraft draft);

  /// Archived products disappear from pickers and lists; their history and
  /// stock stay.
  Future<void> setArchived(int id, {required bool archived});

  /// Only for a product without history (`productHasHistory` otherwise —
  /// archive it instead). Returns the deleted product for [undoDelete].
  Future<Product> delete(int id);

  /// Re-inserts a deleted product with its original id.
  Future<void> undoDelete(Product product);
}
