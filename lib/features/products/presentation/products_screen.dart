import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/app_format.dart';
import 'package:sotuv_daftari/app/routes.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/catalog/catalog_index.dart';
import 'package:sotuv_daftari/domain/entities/product.dart';
import 'package:sotuv_daftari/features/products/presentation/product_form_sheet.dart';
import 'package:sotuv_daftari/features/products/presentation/products_cubit.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Products tab (spec §5.3): stock, average cost, selling price hint and
/// profit share per product; search; low-stock highlight; archived filter.
class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ProductsCubit(),
    child: const _ProductsView(),
  );
}

class _ProductsView extends StatefulWidget {
  const _ProductsView();

  @override
  State<_ProductsView> createState() => _ProductsViewState();
}

class _ProductsViewState extends State<_ProductsView> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final l10n = AppLocalizations.of(context);
    final product = await showProductForm(context);
    if (product == null || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(l10n.productSavedMessage(product.name))),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = context.watch<BookCubit>().state.data;
    final filter = context.watch<ProductsCubit>().state;
    final addButton = IconButton(
      tooltip: l10n.emptyProductsAction,
      onPressed: _add,
      icon: Icon(AppIcons.add, color: context.colors.accent),
    );
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: data == null
            ? const SizedBox.shrink()
            : _content(context, l10n, data, filter, addButton),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    AppLocalizations l10n,
    BookData data,
    ProductsState filter,
    Widget addButton,
  ) {
    final catalog = data.catalog;
    final header = ScreenHeader(l10n.tabProducts, actions: [addButton]);
    if (catalog.activeProducts.isEmpty && catalog.archivedProducts.isEmpty) {
      return ListView(
        children: [
          header,
          EmptyState(
            icon: AppIcons.products,
            title: l10n.emptyProductsTitle,
            message: l10n.emptyProductsBody,
            actionLabel: l10n.emptyProductsAction,
            onAction: _add,
          ),
        ],
      );
    }
    final showArchived = filter.archived && catalog.archivedProducts.isNotEmpty;
    final products = catalog.search(filter.query, archived: showArchived);
    final format = AppFormat.of(context, data);
    final cubit = context.read<ProductsCubit>();
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverToBoxAdapter(child: header),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
            child: AppSearchField(
              controller: _search,
              hint: l10n.productsSearchHint,
              onChanged: cubit.search,
            ),
          ),
        ),
        if (catalog.archivedProducts.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.s4,
                AppSpacing.gutter,
                0,
              ),
              child: Wrap(
                spacing: AppSpacing.s8,
                children: [
                  AppChip(
                    label: l10n.filterActive,
                    selected: !showArchived,
                    onTap: () => cubit.showArchived(archived: false),
                  ),
                  AppChip(
                    label: l10n.filterArchived,
                    icon: AppIcons.archive,
                    selected: showArchived,
                    onTap: () => cubit.showArchived(archived: true),
                  ),
                ],
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s8)),
        if (products.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              icon: AppIcons.search,
              title: l10n.pickerNoResults,
            ),
          )
        else
          SliverList.builder(
            itemCount: products.length,
            itemBuilder: (context, i) => _row(
              context,
              data,
              format,
              products[i],
              divider: i < products.length - 1,
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s24)),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    BookData data,
    AppFormat format,
    Product product, {
    required bool divider,
  }) {
    final l10n = format.l10n;
    final stock = data.ledger.stockOf(product.id);
    final cost = stock.averageCost;
    final price = data.catalog.lastSalePrice(product.id);
    final margin = marginPercent(price: price, cost: cost);
    final detail = [
      if (cost != null) l10n.productCostShort(format.moneyNumber(cost)),
      if (price != null) l10n.productPriceShort(format.moneyNumber(price)),
      if (margin != null) l10n.productMarginShort(format.percent(margin)),
    ];
    return ProductRow(
      name: product.name,
      stock: format.pieces(stock.quantity),
      detail: detail.isEmpty ? null : detail.join(' · '),
      low: !product.isArchived && isLowStock(product, stock.quantity),
      negativeStock: stock.quantity < 0,
      divider: divider,
      onTap: () => context.go(AppRoutes.product(product.id)),
    );
  }
}
