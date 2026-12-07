import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/format/month_title.dart';
import 'package:sotuv_daftari/core/text/name_key.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/product.dart';
import 'package:sotuv_daftari/domain/records/record_feed.dart';
import 'package:sotuv_daftari/features/records/presentation/history_cubit.dart';
import 'package:sotuv_daftari/features/records/presentation/record_list.dart';
import 'package:sotuv_daftari/features/records/presentation/record_text.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// History (spec §5.4): every record, newest first, grouped by date; search;
/// filters by type, product and month, and "needs checking"; tap to edit,
/// swipe to delete with Undo. Filtering runs over the in-memory snapshot and
/// rows are built lazily, so even 50 000 records stay quick.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({this.initialFilter = const RecordFilter(), super.key});

  final RecordFilter initialFilter;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => HistoryCubit(initialFilter),
    child: const _HistoryView(),
  );
}

class _HistoryView extends StatefulWidget {
  const _HistoryView();

  @override
  State<_HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<_HistoryView> {
  late final TextEditingController _search;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(
      text: context.read<HistoryCubit>().state.query,
    );
  }

  // The last filtered list: rebuilt only when the book, the filter or the
  // language change.
  RecordFeed? _feed;
  RecordFilter? _filter;
  String? _locale;
  List<RecordEntry> _results = const [];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<RecordEntry> _filtered(
    BookData data,
    RecordFilter filter,
    AppLocalizations l10n,
  ) {
    final feed = data.records;
    if (!identical(feed, _feed) ||
        filter != _filter ||
        l10n.localeName != _locale) {
      _feed = feed;
      _filter = filter;
      _locale = l10n.localeName;
      _results = filterRecords(
        feed.entries,
        filter,
        products: data.book.products,
        categories: data.book.expenseCategories,
        categoryName: (c) => expenseCategoryName(l10n, c),
      );
    }
    return _results;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = context.watch<BookCubit>().state.data;
    final filter = context.watch<HistoryCubit>().state;
    return Scaffold(
      appBar: AppBar(),
      body: data == null
          ? const SizedBox.shrink()
          : CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverToBoxAdapter(child: ScreenHeader(l10n.sectionHistory)),
                ..._content(context, l10n, data, filter),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppSpacing.s32),
                ),
              ],
            ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    AppLocalizations l10n,
    BookData data,
    RecordFilter filter,
  ) {
    if (data.records.entries.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: EmptyState(icon: AppIcons.history, title: l10n.historyEmpty),
        ),
      ];
    }
    final cubit = context.read<HistoryCubit>();
    final results = _filtered(data, filter, l10n);
    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
        sliver: SliverToBoxAdapter(
          child: AppSearchField(
            controller: _search,
            hint: l10n.historySearchHint,
            onChanged: cubit.search,
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: _FilterBar(data: data, filter: filter),
      ),
      if (results.isEmpty)
        SliverToBoxAdapter(
          child: EmptyState(icon: AppIcons.search, title: l10n.pickerNoResults),
        )
      else
        RecordSliverList(entries: results, data: data, dateHeaders: true),
    ];
  }
}

/// Filter chips: type, product, month, "needs checking", clear.
class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.data, required this.filter});

  final BookData data;
  final RecordFilter filter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<HistoryCubit>();
    final kind = filter.kind;
    final productId = filter.productId;
    final month = filter.month;
    final hasReview =
        filter.needsReviewOnly || data.ledger.needsReviewSaleIds.isNotEmpty;
    // Wrapped, not scrolled sideways: every active filter — and Clear —
    // stays in sight, also when History opens already filtered.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
      child: Wrap(
        spacing: AppSpacing.s8,
        children: [
          AppChip(
            icon: kind == null ? AppIcons.filter : recordKindIcon(kind),
            label: kind == null
                ? l10n.filterAllTypes
                : recordKindLabel(l10n, kind),
            selected: kind != null,
            onTap: () => _pickKind(context),
          ),
          AppChip(
            icon: AppIcons.products,
            label: productId == null
                ? l10n.filterAllProducts
                : data.catalog.product(productId)?.name ?? '—',
            selected: productId != null,
            onTap: () => _pickProduct(context),
          ),
          AppChip(
            icon: AppIcons.date,
            label: month == null
                ? l10n.filterAllTime
                : formatMonthTitle(month, l10n.localeName),
            selected: month != null,
            onTap: () => _pickMonth(context),
          ),
          if (hasReview)
            AppChip(
              icon: AppIcons.warning,
              label: l10n.filterNeedsReview,
              selected: filter.needsReviewOnly,
              onTap: cubit.toggleNeedsReview,
            ),
          if (filter.hasFilters)
            AppChip(
              icon: AppIcons.close,
              label: l10n.actionClear,
              onTap: cubit.clearFilters,
            ),
        ],
      ),
    );
  }

  Future<void> _pickKind(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<HistoryCubit>();
    final present = {for (final e in data.records.entries) e.kind};
    final choice = await _showChoices<RecordKind>(
      context,
      title: l10n.filterType,
      selected: filter.kind,
      options: [
        _Option(null, l10n.filterAllTypes, AppIcons.filter),
        for (final kind in RecordKind.values)
          if (present.contains(kind) || kind == filter.kind)
            _Option(kind, recordKindLabel(l10n, kind), recordKindIcon(kind)),
      ],
    );
    if (choice != null) cubit.setKind(choice.value);
  }

  Future<void> _pickMonth(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<HistoryCubit>();
    final months = data.records.months;
    final selected = filter.month;
    final choice = await _showChoices<YearMonth>(
      context,
      title: l10n.filterMonth,
      selected: selected,
      options: [
        _Option(null, l10n.filterAllTime, AppIcons.date),
        for (final m in [
          if (selected != null && !months.contains(selected)) selected,
          ...months,
        ])
          _Option(m, formatMonthTitle(m, l10n.localeName), null),
      ],
    );
    if (choice != null) cubit.setMonth(choice.value);
  }

  Future<void> _pickProduct(BuildContext context) async {
    final cubit = context.read<HistoryCubit>();
    final choice = await showAppSheet<_Choice<int>>(
      context,
      builder: (_) => _ProductChoiceSheet(
        products: [
          ...data.catalog.activeProducts,
          ...data.catalog.archivedProducts,
        ],
        selected: filter.productId,
      ),
    );
    if (choice != null) cubit.setProduct(choice.value);
  }
}

/// A picked option; `value == null` is "all".
final class _Choice<T> {
  const _Choice(this.value);

  final T? value;
}

final class _Option<T> {
  const _Option(this.value, this.label, this.icon);

  final T? value;
  final String label;
  final IconData? icon;
}

Future<_Choice<T>?> _showChoices<T>(
  BuildContext context, {
  required String title,
  required T? selected,
  required List<_Option<T>> options,
}) => showAppSheet<_Choice<T>>(
  context,
  builder: (context) => AppSheet(
    header: _SheetTitle(title),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final option in options)
          _ChoiceRow(
            label: option.label,
            icon: option.icon,
            selected: option.value == selected,
            onTap: () => Navigator.of(context).pop(_Choice(option.value)),
          ),
        const SizedBox(height: AppSpacing.s16),
      ],
    ),
  ),
);

/// Product filter: search + the products (active first, then archived).
class _ProductChoiceSheet extends StatefulWidget {
  const _ProductChoiceSheet({required this.products, required this.selected});

  final List<Product> products;
  final int? selected;

  @override
  State<_ProductChoiceSheet> createState() => _ProductChoiceSheetState();
}

class _ProductChoiceSheetState extends State<_ProductChoiceSheet> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final key = nameKey(_query);
    final shown = key.isEmpty
        ? widget.products
        : [
            for (final p in widget.products)
              if (nameKey(p.name).contains(key) ||
                  (p.sku != null && nameKey(p.sku!).contains(key)))
                p,
          ];
    void pick(int? id) => Navigator.of(context).pop(_Choice(id));
    return AppSheet(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SheetTitle(l10n.fieldProduct),
          const SizedBox(height: AppSpacing.s12),
          AppSearchField(
            controller: _search,
            hint: l10n.productsSearchHint,
            onChanged: (text) => setState(() => _query = text),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (key.isEmpty)
            _ChoiceRow(
              label: l10n.filterAllProducts,
              icon: AppIcons.products,
              selected: widget.selected == null,
              onTap: () => pick(null),
            ),
          for (final p in shown)
            _ChoiceRow(
              label: p.name,
              icon: p.isArchived ? AppIcons.archive : null,
              selected: p.id == widget.selected,
              onTap: () => pick(p.id),
            ),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s16),
              child: Text(
                l10n.pickerNoResults,
                style: context.type.callout.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.s16),
        ],
      ),
    );
  }
}

class _SheetTitle extends StatelessWidget {
  const _SheetTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) =>
      Semantics(header: true, child: Text(title, style: context.type.title2));
}

/// One option of a filter sheet; the selected one carries a check mark
/// (and is announced as selected).
class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.control),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
              child: Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: AppSizes.icon, color: c.textSecondary),
                    const SizedBox(width: AppSpacing.s12),
                  ],
                  Expanded(
                    child: Text(
                      label,
                      style: selected
                          ? context.type.bodyMedium.copyWith(color: c.accent)
                          : context.type.body,
                    ),
                  ),
                  if (selected)
                    Icon(AppIcons.check, size: AppSizes.icon, color: c.accent),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
