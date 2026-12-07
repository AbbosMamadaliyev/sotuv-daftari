import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/core/money/money_input.dart';
import 'package:sotuv_daftari/domain/catalog/catalog_index.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/product.dart';
import 'package:sotuv_daftari/domain/repositories/product_repository.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';

enum ProductFormIssue {
  nameEmpty,

  /// Another active product has this name.
  nameTaken,

  /// An archived product has this name: offer "Restore" instead.
  nameArchived,
  minStockInvalid,
}

final class ProductFormState extends Equatable {
  const ProductFormState({
    this.name = '',
    this.sku = '',
    this.minStock = '',
    this.showErrors = false,
    this.saving = false,
    this.rejection,
    this.saveFailed = false,
  });

  final String name;
  final String sku;

  /// Low-stock threshold as typed; empty = no alert.
  final String minStock;
  final bool showErrors;
  final bool saving;
  final WriteRejection? rejection;
  final bool saveFailed;

  ProductFormState copyWith({
    String? name,
    String? sku,
    String? minStock,
    bool? showErrors,
    bool? saving,
    WriteRejection? Function()? rejection,
    bool? saveFailed,
  }) => ProductFormState(
    name: name ?? this.name,
    sku: sku ?? this.sku,
    minStock: minStock ?? this.minStock,
    showErrors: showErrors ?? this.showErrors,
    saving: saving ?? this.saving,
    rejection: rejection == null ? this.rejection : rejection(),
    saveFailed: saveFailed ?? this.saveFailed,
  );

  @override
  List<Object?> get props => [
    name,
    sku,
    minStock,
    showErrors,
    saving,
    rejection,
    saveFailed,
  ];
}

/// Add or edit a product (name, SKU, low-stock alert). Names are unique
/// across active and archived products (spec §4.7.13); typing an archived
/// name offers to restore that product instead.
class ProductFormCubit extends Cubit<ProductFormState> {
  ProductFormCubit({
    required this._products,
    required this._catalog,
    this.editing,
  }) : super(
         editing == null
             ? const ProductFormState()
             : ProductFormState(
                 name: editing.name,
                 sku: editing.sku ?? '',
                 minStock: editing.minStock?.toString() ?? '',
               ),
       );

  final ProductRepository _products;
  final CatalogIndex Function() _catalog;

  /// The product being edited; `null` when adding.
  final Product? editing;

  void typeName(String text) => emit(_edited(state.copyWith(name: text)));

  void typeSku(String text) => emit(_edited(state.copyWith(sku: text)));

  void typeMinStock(String text) =>
      emit(_edited(state.copyWith(minStock: text)));

  /// The archived product whose name is typed, if any.
  Product? get archivedMatch {
    final match = _catalog().exactMatch(state.name);
    return match != null && match.isArchived && match.id != editing?.id
        ? match
        : null;
  }

  List<ProductFormIssue> issues() {
    final result = <ProductFormIssue>[];
    if (cleanLine(state.name) == null) {
      result.add(ProductFormIssue.nameEmpty);
    } else {
      final match = _catalog().exactMatch(state.name);
      if (match != null && match.id != editing?.id) {
        result.add(
          match.isArchived
              ? ProductFormIssue.nameArchived
              : ProductFormIssue.nameTaken,
        );
      }
    }
    if (state.minStock.trim().isNotEmpty && _minStock() == null) {
      result.add(ProductFormIssue.minStockInvalid);
    }
    return result;
  }

  /// Saves; returns the product, or `null` when something must be fixed.
  Future<Product?> save() async {
    if (state.saving) return null;
    if (issues().isNotEmpty) {
      emit(state.copyWith(showErrors: true));
      return null;
    }
    final draft = ProductDraft(
      name: state.name,
      sku: state.sku,
      minStock: _minStock(),
    );
    return _write(() {
      final current = editing;
      return current == null
          ? _products.create(draft)
          : _products.update(current.id, draft);
    });
  }

  /// Restores the archived product that has the typed name.
  Future<Product?> restoreArchivedMatch() async {
    final match = archivedMatch;
    if (match == null) return null;
    return _write(() async {
      await _products.setArchived(match.id, archived: false);
      return match;
    });
  }

  Future<Product?> _write(Future<Product> Function() write) async {
    emit(
      state.copyWith(saving: true, rejection: () => null, saveFailed: false),
    );
    try {
      final product = await write();
      emit(state.copyWith(saving: false));
      return product;
    } on WriteRejected catch (e) {
      emit(
        state.copyWith(
          saving: false,
          showErrors: true,
          rejection: () => e.reason,
        ),
      );
    } on Object catch (error, stack) {
      debugPrint('[product form] save failed: $error\n$stack');
      emit(state.copyWith(saving: false, saveFailed: true));
    }
    return null;
  }

  /// Empty → none; otherwise whole pieces 0…max.
  int? _minStock() {
    final text = state.minStock.trim();
    if (text.isEmpty) return null;
    if (text == '0') return 0;
    return parseQuantityInput(text);
  }

  ProductFormState _edited(ProductFormState s) =>
      s.copyWith(rejection: () => null, saveFailed: false);
}
