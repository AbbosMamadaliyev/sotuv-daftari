import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/app_format.dart';
import 'package:sotuv_daftari/app/format/messages.dart';
import 'package:sotuv_daftari/app/routes.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/catalog/catalog_index.dart';
import 'package:sotuv_daftari/domain/catalog/product_history.dart';
import 'package:sotuv_daftari/domain/entities/product.dart';
import 'package:sotuv_daftari/domain/entities/stock_adjustment.dart';
import 'package:sotuv_daftari/domain/repositories/product_repository.dart';
import 'package:sotuv_daftari/features/products/presentation/product_form_sheet.dart';
import 'package:sotuv_daftari/features/products/presentation/products_cubit.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// One product: stock and prices, its history (purchases, sales, returns,
/// adjustments), edit, archive / restore, and delete while it has no
/// history (spec §4.5, §5.3).
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({required this.productId, super.key});

  final int productId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        ProductDetailCubit(products: context.read<ProductRepository>()),
    child: _ProductDetailView(productId: productId),
  );
}

class _ProductDetailView extends StatelessWidget {
  const _ProductDetailView({required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = context.watch<BookCubit>().state.data;
    final product = data?.catalog.product(productId);
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (product != null)
            IconButton(
              tooltip: l10n.actionEdit,
              onPressed: () => showProductForm(context, editing: product),
              icon: const Icon(AppIcons.edit),
            ),
        ],
      ),
      body: data == null
          ? const SizedBox.shrink()
          : product == null
          ? EmptyState(icon: AppIcons.products, title: l10n.errorNotFound)
          : _Body(data: data, product: product),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.data, required this.product});

  final BookData data;
  final Product product;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = AppFormat.of(context, data);
    final today = CalendarDate.fromDateTime(context.read<Clock>().now());
    final c = context.colors;
    final stock = data.ledger.stockOf(product.id);
    final cost = stock.averageCost;
    final price = data.catalog.lastSalePrice(product.id);
    final margin = marginPercent(price: price, cost: cost);
    final history = productHistory(data.book, data.ledger, product.id);
    final hasHistory = data.catalog.hasHistory(product.id);
    final actions = context.watch<ProductDetailCubit>().state;
    final problem = actions.failed
        ? l10n.errorSaveFailed
        : actions.rejection == null
        ? null
        : writeRejectionMessage(l10n, actions.rejection!);
    const dash = '—';

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          sliver: SliverList.list(
            children: [
              Semantics(
                header: true,
                child: Text(product.name, style: context.type.title1),
              ),
              if (product.sku != null)
                Text(
                  product.sku!,
                  style: context.type.callout.copyWith(color: c.textSecondary),
                ),
              if (!product.isArchived && isLowStock(product, stock.quantity))
                const Padding(
                  padding: EdgeInsets.only(top: AppSpacing.s4),
                  child: LowStockMark(),
                ),
              if (product.isArchived) ...[
                const SizedBox(height: AppSpacing.s12),
                AppBanner(
                  icon: AppIcons.archive,
                  message: l10n.productArchivedBanner,
                  actionLabel: l10n.productRestore,
                  onTap: () => _restore(context),
                ),
              ],
              if (problem != null) ...[
                const SizedBox(height: AppSpacing.s12),
                AppBanner(message: problem, tone: BannerTone.negative),
              ],
              const SizedBox(height: AppSpacing.s16),
              StatPanel(
                rows: [
                  [
                    StatTile(
                      label: l10n.statInStock,
                      value: format.pieces(stock.quantity),
                      tone: stock.quantity < 0
                          ? AmountTone.warning
                          : AmountTone.neutral,
                      detail: product.minStock == null
                          ? null
                          : l10n.lowStockAt(format.pieces(product.minStock!)),
                    ),
                    StatTile(
                      label: l10n.statStockValue,
                      value: format.money(
                        stock.quantity > 0 ? stock.value : Money.zero,
                      ),
                    ),
                  ],
                  [
                    StatTile(
                      label: l10n.statAverageCost,
                      value: cost == null ? dash : format.money(cost),
                    ),
                    StatTile(
                      label: l10n.statLastSalePrice,
                      value: price == null ? dash : format.money(price),
                    ),
                  ],
                  if (price != null && cost != null)
                    [
                      StatTile(
                        label: l10n.statProfitPerPiece,
                        value: format.money(price - cost),
                        detail: margin == null ? null : format.percent(margin),
                        tone: (price - cost).isNegative
                            ? AmountTone.negative
                            : AmountTone.neutral,
                      ),
                    ],
                ],
              ),
            ],
          ),
        ),
        SliverToBoxAdapter(child: ListHeader(l10n.sectionHistory)),
        if (history.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutter,
                vertical: AppSpacing.s12,
              ),
              child: Text(
                l10n.historyEmpty,
                style: context.type.callout.copyWith(color: c.textSecondary),
              ),
            ),
          )
        else
          SliverList.builder(
            itemCount: history.length,
            itemBuilder: (context, i) => _HistoryRow(
              entry: history[i],
              format: format,
              today: today,
              divider: i < history.length - 1,
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.s24,
            AppSpacing.gutter,
            AppSpacing.s32,
          ),
          sliver: SliverToBoxAdapter(
            child: product.isArchived
                ? AppButton.secondary(
                    label: l10n.productRestore,
                    icon: AppIcons.undo,
                    loading: actions.busy,
                    onPressed: () => _restore(context),
                  )
                : hasHistory
                ? AppButton.secondary(
                    label: l10n.productArchive,
                    icon: AppIcons.archive,
                    loading: actions.busy,
                    onPressed: () => _archive(context),
                  )
                : AppButton.destructive(
                    label: l10n.productDelete,
                    icon: AppIcons.delete,
                    loading: actions.busy,
                    onPressed: () => _delete(context),
                  ),
          ),
        ),
      ],
    );
  }

  Future<void> _archive(BuildContext context) async {
    final cubit = context.read<ProductDetailCubit>();
    final l10n = AppLocalizations.of(context);
    if (!await cubit.setArchived(product, archived: true) || !context.mounted) {
      return;
    }
    unawaited(AppHaptics.success());
    if (!context.mounted) return;
    final products = context.read<ProductRepository>();
    final messenger = ScaffoldMessenger.of(context);
    // Undo goes straight to the repository: the snackbar can outlive this
    // screen (and its cubit).
    showUndoSnackBar(
      context,
      message: l10n.productArchivedMessage(product.name),
      onUndo: () => _undo(
        messenger,
        l10n,
        () => products.setArchived(product.id, archived: false),
      ),
    );
  }

  static Future<void> _undo(
    ScaffoldMessengerState messenger,
    AppLocalizations l10n,
    Future<void> Function() write,
  ) async {
    try {
      await write();
    } on Object catch (error) {
      debugPrint('[product] undo failed: $error');
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.errorSaveGeneric)));
    }
  }

  Future<void> _restore(BuildContext context) async {
    final cubit = context.read<ProductDetailCubit>();
    final l10n = AppLocalizations.of(context);
    if (!await cubit.setArchived(product, archived: false) ||
        !context.mounted) {
      return;
    }
    unawaited(AppHaptics.success());
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(l10n.productRestoredMessage(product.name))),
      );
  }

  Future<void> _delete(BuildContext context) async {
    final cubit = context.read<ProductDetailCubit>();
    final products = context.read<ProductRepository>();
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final deleted = await cubit.delete(product);
    if (deleted == null) return;
    unawaited(AppHaptics.success());
    router.go(AppRoutes.products);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.productDeletedMessage(deleted.name)),
          persist: false,
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: l10n.actionUndo,
            onPressed: () {
              unawaited(AppHaptics.success());
              unawaited(
                _undo(messenger, l10n, () => products.undoDelete(deleted)),
              );
            },
          ),
        ),
      );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.entry,
    required this.format,
    required this.today,
    required this.divider,
  });

  final HistoryEntry entry;
  final AppFormat format;
  final CalendarDate today;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final l10n = format.l10n;
    final (icon, title) = switch (entry.kind) {
      HistoryKind.purchase => (
        AppIcons.bought,
        entry.isOpeningStock ? l10n.fieldOpeningStock : l10n.recordBought,
      ),
      HistoryKind.sale => (AppIcons.sold, l10n.recordSold),
      HistoryKind.saleReturn => (AppIcons.saleReturn, l10n.historyReturn),
      HistoryKind.adjustment => (
        AppIcons.adjustment,
        '${l10n.historyAdjustment}: ${adjustmentReasonLabel(l10n, entry.reason!)}',
      ),
    };
    final quantity = entry.kind == HistoryKind.adjustment
        ? format.piecesDelta(entry.quantity)
        : format.pieces(entry.quantity.abs());
    final unit = entry.unitPrice;
    final details = [
      format.date(entry.date, today),
      if (unit != null) '$quantity × ${format.moneyNumber(unit)}' else quantity,
      if (entry.isOwed) l10n.fieldOwed,
    ];
    return RecordRow(
      icon: icon,
      title: title,
      subtitle: details.join(' · '),
      amount: format.money(entry.amount),
      amountTone:
          entry.kind == HistoryKind.adjustment && entry.amount.isNegative
          ? AmountTone.negative
          : AmountTone.neutral,
      needsReview: entry.needsReview,
      divider: divider,
    );
  }
}

/// Plain words for an adjustment reason.
String adjustmentReasonLabel(AppLocalizations l10n, AdjustmentReason reason) =>
    switch (reason) {
      AdjustmentReason.countCorrection => l10n.reasonCountCorrection,
      AdjustmentReason.damaged => l10n.reasonDamaged,
      AdjustmentReason.lost => l10n.reasonLost,
      AdjustmentReason.gift => l10n.reasonGift,
      AdjustmentReason.other => l10n.reasonOther,
    };
