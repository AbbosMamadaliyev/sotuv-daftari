import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/messages.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/catalog/catalog_index.dart';
import 'package:sotuv_daftari/domain/entities/book.dart';
import 'package:sotuv_daftari/domain/entities/product.dart';
import 'package:sotuv_daftari/domain/repositories/product_repository.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';
import 'package:sotuv_daftari/features/products/presentation/product_form_cubit.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Opens the product form (add when [editing] is null). Returns the saved
/// or restored product.
Future<Product?> showProductForm(BuildContext context, {Product? editing}) {
  final products = context.read<ProductRepository>();
  final book = context.read<BookCubit>();
  return showAppSheet<Product>(
    context,
    builder: (_) => BlocProvider(
      create: (_) => ProductFormCubit(
        products: products,
        catalog: () =>
            book.state.data?.catalog ?? CatalogIndex.build(Book.empty),
        editing: editing,
      ),
      child: const ProductFormSheet(),
    ),
  );
}

class ProductFormSheet extends StatefulWidget {
  const ProductFormSheet({super.key});

  @override
  State<ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<ProductFormSheet> {
  late final ProductFormCubit _cubit = context.read<ProductFormCubit>();
  late final TextEditingController _name = TextEditingController(
    text: _cubit.state.name,
  );
  late final TextEditingController _sku = TextEditingController(
    text: _cubit.state.sku,
  );
  late final TextEditingController _minStock = TextEditingController(
    text: _cubit.state.minStock,
  );

  @override
  void dispose() {
    _name.dispose();
    _sku.dispose();
    _minStock.dispose();
    super.dispose();
  }

  Future<void> _finish(Future<Product?> Function() action) async {
    final product = await action();
    if (product == null || !mounted) return;
    unawaited(AppHaptics.success());
    if (mounted) Navigator.of(context).pop(product);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<ProductFormCubit, ProductFormState>(
      builder: (context, s) {
        final issues = _cubit.issues();
        // Duplicates are explained while typing; an empty name only after
        // a Save tap.
        String? nameError;
        if (issues.contains(ProductFormIssue.nameTaken)) {
          nameError = l10n.errorNameTaken;
        } else if (issues.contains(ProductFormIssue.nameArchived)) {
          nameError = l10n.errorNameArchived;
        } else if (s.showErrors &&
            issues.contains(ProductFormIssue.nameEmpty)) {
          nameError = l10n.errorNameEmpty;
        }
        final problem = s.saveFailed
            ? l10n.errorSaveFailed
            : s.rejection == null
            ? null
            : writeRejectionMessage(l10n, s.rejection!);
        return AppSheet(
          header: Text(
            _cubit.editing == null
                ? l10n.productNewTitle
                : l10n.productEditTitle,
            style: context.type.title2,
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (problem != null) ...[
                AppBanner(message: problem, tone: BannerTone.negative),
                const SizedBox(height: AppSpacing.s16),
              ],
              AppTextField(
                controller: _name,
                label: l10n.fieldName,
                autofocus: _cubit.editing == null,
                maxLength: TextLimits.line,
                textInputAction: TextInputAction.next,
                errorText: nameError,
                onChanged: _cubit.typeName,
              ),
              if (issues.contains(ProductFormIssue.nameArchived))
                Align(
                  alignment: Alignment.centerLeft,
                  child: AppButton.text(
                    label: l10n.productRestore,
                    icon: AppIcons.undo,
                    onPressed: () => _finish(_cubit.restoreArchivedMatch),
                  ),
                ),
              const SizedBox(height: AppSpacing.s16),
              AppTextField(
                controller: _sku,
                label: l10n.fieldSku,
                maxLength: TextLimits.line,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.characters,
                onChanged: _cubit.typeSku,
              ),
              const SizedBox(height: AppSpacing.s16),
              AppTextField(
                controller: _minStock,
                label: l10n.fieldMinStock,
                hint: l10n.fieldMinStockHint,
                helperText: l10n.fieldMinStockHelp,
                keyboardType: TextInputType.number,
                maxLength: 7,
                errorText:
                    s.showErrors &&
                        issues.contains(ProductFormIssue.minStockInvalid)
                    ? l10n.errorWholeNumber
                    : null,
                onChanged: _cubit.typeMinStock,
              ),
              const SizedBox(height: AppSpacing.s16),
            ],
          ),
          footer: AppButton(
            label: l10n.actionSave,
            loading: s.saving,
            onPressed: () => _finish(_cubit.save),
          ),
        );
      },
    );
  }
}
