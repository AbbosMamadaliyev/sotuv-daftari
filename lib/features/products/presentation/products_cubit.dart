import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/domain/entities/product.dart';
import 'package:sotuv_daftari/domain/repositories/product_repository.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';

/// Products list filter: search text and active / archived.
final class ProductsState extends Equatable {
  const ProductsState({this.query = '', this.archived = false});

  final String query;
  final bool archived;

  @override
  List<Object?> get props => [query, archived];
}

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit() : super(const ProductsState());

  void search(String query) =>
      emit(ProductsState(query: query, archived: state.archived));

  void showArchived({required bool archived}) =>
      emit(ProductsState(query: state.query, archived: archived));
}

/// Product detail actions. `rejection` explains a refused write inline.
final class ProductDetailState extends Equatable {
  const ProductDetailState({
    this.busy = false,
    this.rejection,
    this.failed = false,
  });

  final bool busy;
  final WriteRejection? rejection;

  /// The database could not write (not a rule); nothing changed.
  final bool failed;

  @override
  List<Object?> get props => [busy, rejection, failed];
}

class ProductDetailCubit extends Cubit<ProductDetailState> {
  ProductDetailCubit({required this._products})
    : super(const ProductDetailState());

  final ProductRepository _products;

  /// Archives (or restores) the product. Returns whether it was written.
  Future<bool> setArchived(Product product, {required bool archived}) =>
      _run(() => _products.setArchived(product.id, archived: archived));

  /// Deletes a product without history (spec §4.5). Returns the deleted
  /// product for Undo, or `null` when refused.
  Future<Product?> delete(Product product) async {
    Product? deleted;
    final ok = await _run(
      () async => deleted = await _products.delete(product.id),
    );
    return ok ? deleted : null;
  }

  Future<bool> _run(Future<void> Function() write) async {
    if (state.busy) return false;
    emit(const ProductDetailState(busy: true));
    try {
      await write();
      emit(const ProductDetailState());
      return true;
    } on WriteRejected catch (e) {
      emit(ProductDetailState(rejection: e.reason));
    } on Object catch (error, stack) {
      debugPrint('[product] write failed: $error\n$stack');
      emit(const ProductDetailState(failed: true));
    }
    return false;
  }
}
