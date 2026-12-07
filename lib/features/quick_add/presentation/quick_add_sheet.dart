import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/app_format.dart';
import 'package:sotuv_daftari/app/format/messages.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money_formatter.dart';
import 'package:sotuv_daftari/core/money/money_input.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/catalog/catalog_index.dart';
import 'package:sotuv_daftari/domain/entities/product.dart';
import 'package:sotuv_daftari/domain/repositories/product_repository.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';
import 'package:sotuv_daftari/domain/rules/month_lock.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';
import 'package:sotuv_daftari/features/quick_add/presentation/quick_add_cubit.dart';
import 'package:sotuv_daftari/features/quick_add/presentation/quick_add_state.dart';
import 'package:sotuv_daftari/features/records/presentation/record_actions.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Opens quick add over the current screen (spec §6.2). After Save the sheet
/// closes and a snackbar offers Undo.
Future<void> openQuickAdd(BuildContext context) async {
  final cubit = context.read<QuickAddCubit>();
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  cubit.open(decimalSeparator: _decimalSeparator(l10n));
  final saved = await showAppSheet<SavedEntry>(
    context,
    builder: (_) => const QuickAddSheet(),
  );
  if (saved == null) return;
  showUndoSnackBarOn(
    messenger,
    message: savedEntryMessage(l10n, saved),
    undoLabel: l10n.actionUndo,
    onUndo: () => undoSaved(messenger, l10n, cubit, saved),
  );
}

/// Opens the quick-add form on an existing sale or purchase (spec §6.3: tap
/// a record → the same sheet, prefilled → Save). Save and Delete both end
/// with a snackbar that offers Undo. [summary] names the record in "Deleted:
/// …" (taken before the sheet opens: the row may be gone afterwards).
Future<void> openEditSheet(
  BuildContext context,
  EditTarget target, {
  required String summary,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final actions = context.read<RecordActions>();
  final cubit = QuickAddCubit(
    book: context.read<BookCubit>(),
    products: context.read<ProductRepository>(),
    sales: context.read<SaleRepository>(),
    purchases: context.read<PurchaseRepository>(),
    clock: context.read<Clock>(),
    editing: target,
    decimalSeparator: _decimalSeparator(l10n),
  );
  final Object? result;
  try {
    result = await showAppSheet<Object>(
      context,
      builder: (_) =>
          BlocProvider.value(value: cubit, child: const QuickAddSheet()),
    );
  } finally {
    // Undo below only uses the repositories; it works on a closed cubit.
    await cubit.close();
  }
  switch (result) {
    case final SavedEntry saved:
      showUndoSnackBarOn(
        messenger,
        message: l10n.changesSaved,
        undoLabel: l10n.actionUndo,
        onUndo: () => undoSaved(messenger, l10n, cubit, saved),
      );
    case final DeletedRecord deleted:
      showDeletedSnackBar(messenger, l10n, actions, deleted, summary);
  }
}

String _decimalSeparator(AppLocalizations l10n) =>
    NumberFormat.decimalPattern(l10n.localeName).symbols.DECIMAL_SEP;

/// Undoes a save (a new record is deleted again, an edit is put back); says
/// so when the database refused — the record then stays as it is.
Future<void> undoSaved(
  ScaffoldMessengerState messenger,
  AppLocalizations l10n,
  QuickAddCubit cubit,
  SavedEntry entry,
) async {
  final message = switch (await cubit.undo(entry)) {
    UndoResult.undone => null,
    UndoResult.monthClosed => l10n.undoFailedMonthClosed,
    UndoResult.failed => l10n.undoFailed,
  };
  if (message != null) showMessageSnackBarOn(messenger, message);
}

/// "Sold: Cup × 2".
String savedEntryMessage(AppLocalizations l10n, SavedEntry entry) {
  // uz and ru group digits with a no-break space.
  final count = groupDigits('${entry.quantity}', '\u00A0');
  return switch (entry) {
    SavedSale() => l10n.savedSale(entry.productName, count),
    SavedPurchase() => l10n.savedPurchase(entry.productName, count),
  };
}

/// The quick-add form: Sold | Bought, product, quantity + price, date,
/// "More", Save. One screen, everything visible, one Save (spec §6.1).
class QuickAddSheet extends StatefulWidget {
  const QuickAddSheet({super.key});

  @override
  State<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends State<QuickAddSheet> {
  late final QuickAddCubit _cubit = context.read<QuickAddCubit>();
  final TextEditingController _search = TextEditingController();
  late final TextEditingController _price;
  late final TextEditingController _note;
  late final TextEditingController _channel;
  late final TextEditingController _customer;
  late final TextEditingController _paidNow;
  late final TextEditingController _supplier;
  final FocusNode _priceFocus = FocusNode();
  final FocusNode _searchFocus = FocusNode();
  String _query = '';

  @override
  void initState() {
    super.initState();
    final s = _cubit.state;
    _price = TextEditingController(text: s.price);
    _note = TextEditingController(text: s.note);
    _channel = TextEditingController(text: s.channel);
    _customer = TextEditingController(text: s.customer);
    _paidNow = TextEditingController(text: s.paidNow);
    _supplier = TextEditingController(text: s.supplier);
  }

  @override
  void dispose() {
    for (final c in [
      _search,
      _price,
      _note,
      _channel,
      _customer,
      _paidNow,
      _supplier,
    ]) {
      c.dispose();
    }
    _priceFocus.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  /// The cubit changed text fields itself (prefilled price, reset form).
  void _syncFields(QuickAddState s) {
    void set(TextEditingController c, String text) {
      if (c.text == text) return;
      c.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }

    set(_price, s.price);
    set(_note, s.note);
    set(_channel, s.channel);
    set(_customer, s.customer);
    set(_paidNow, s.paidNow);
    set(_supplier, s.supplier);
  }

  /// After a product is chosen: type the price if there is none to prefill,
  /// otherwise put the keyboard away so Save and the fields are in view.
  void _afterPick() {
    _search.clear();
    setState(() => _query = '');
    if (_cubit.state.price.isEmpty) {
      _priceFocus.requestFocus();
    } else {
      FocusScope.of(context).unfocus();
    }
  }

  void _pick(Product product) {
    _cubit.pickProduct(product);
    _afterPick();
  }

  Future<void> _create(String name) async {
    await _cubit.createProduct(name);
    if (mounted && _cubit.state.productId != null) _afterPick();
  }

  Future<void> _restore(Product product) async {
    await _cubit.restoreProduct(product);
    if (mounted && _cubit.state.productId != null) _afterPick();
  }

  Future<void> _save() async {
    final entry = await _cubit.save();
    if (entry == null || !mounted) return;
    unawaited(AppHaptics.success());
    if (mounted) Navigator.of(context).pop(entry);
  }

  /// Edit sheets only: deletes the record and closes (Undo follows).
  Future<void> _delete() async {
    final deleted = await _cubit.delete();
    if (deleted == null || !mounted) return;
    unawaited(AppHaptics.success());
    if (mounted) Navigator.of(context).pop(deleted);
  }

  /// Saves and starts the next entry: the search gets the keyboard (the
  /// picker comes back after this frame).
  Future<void> _saveAndAddAnother() async {
    final entry = await _cubit.save(addAnother: true);
    if (entry == null || !mounted) return;
    unawaited(AppHaptics.success());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocus.requestFocus();
    });
  }

  Future<void> _pickDate(AppLocalizations l10n, BookData data) async {
    final today = _cubit.today;
    final reopened = data.settings.reopenedMonth;
    var first = today.yearMonth.firstDay;
    final previous = today.yearMonth.previous;
    if (!isMonthLocked(previous, today, reopenedMonth: reopened)) {
      first = previous.firstDay;
    }
    if (reopened != null && reopened.firstDay.isBefore(first)) {
      first = reopened.firstDay;
    }
    final last = _cubit.latestDate;
    final picked = await showAppDatePicker(
      context,
      initial: CalendarDate.min(_cubit.date, last).toLocalDateTime(),
      first: first.toLocalDateTime(),
      last: last.toLocalDateTime(),
      selectable: (day) =>
          _cubit.isSelectableDate(CalendarDate.fromDateTime(day)),
      hint: l10n.datePickerHint,
    );
    if (picked != null) _cubit.setDate(CalendarDate.fromDateTime(picked));
  }

  Future<void> _pickDueDate(AppLocalizations l10n) async {
    final saleDate = _cubit.date;
    final current = _cubit.state.dueDate;
    final initial = current != null && !current.isBefore(saleDate)
        ? current
        : _cubit.today.isBefore(saleDate)
        ? saleDate
        : _cubit.today;
    final picked = await showAppDatePicker(
      context,
      initial: initial.toLocalDateTime(),
      first: saleDate.toLocalDateTime(),
      last: saleDate.addDays(365 * 5).toLocalDateTime(),
      hint: l10n.dueDatePickerHint,
    );
    if (picked != null) _cubit.setDueDate(CalendarDate.fromDateTime(picked));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocListener<QuickAddCubit, QuickAddState>(
      listenWhen: (a, b) => a.formRevision != b.formRevision,
      listener: (context, s) => _syncFields(s),
      child: BlocBuilder<BookCubit, BookState>(
        builder: (context, bookState) {
          final data = bookState.data;
          if (data == null) return const SizedBox.shrink();
          return BlocBuilder<QuickAddCubit, QuickAddState>(
            builder: (context, s) => _buildSheet(context, l10n, data, s),
          );
        },
      ),
    );
  }

  Widget _buildSheet(
    BuildContext context,
    AppLocalizations l10n,
    BookData data,
    QuickAddState s,
  ) {
    final format = AppFormat.of(context, data);
    final issues = s.showErrors ? _cubit.issues() : const <QuickAddIssue>[];
    String? issueText(List<QuickAddIssue> which) {
      for (final issue in which) {
        if (issues.contains(issue)) return quickAddIssueMessage(l10n, issue);
      }
      return null;
    }

    final problem = s.saveFailed
        ? l10n.errorSaveFailed
        : s.rejection == null
        ? null
        : writeRejectionMessage(l10n, s.rejection!);
    final lastSaved = s.lastSaved;
    final today = _cubit.today;
    final date = _cubit.date;
    final productId = s.productId;
    final stockNow = productId == null
        ? null
        : data.ledger.stockOf(productId).quantity;
    final price = parseMoneyInput(
      s.price,
      allowDecimals: _cubit.allowsDecimals,
    );
    final editing = _cubit.isEditing;

    return AppSheet(
      header: editing
          ? Semantics(
              header: true,
              child: Text(
                s.isSold ? l10n.editSaleTitle : l10n.editPurchaseTitle,
                style: context.type.title2,
              ),
            )
          : AppSegmentedControl<EntryKind>(
              segments: [
                AppSegment(
                  value: EntryKind.sold,
                  label: l10n.recordSold,
                  icon: AppIcons.sold,
                ),
                AppSegment(
                  value: EntryKind.bought,
                  label: l10n.recordBought,
                  icon: AppIcons.bought,
                ),
              ],
              selected: s.kind,
              onChanged: _cubit.setKind,
            ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (lastSaved != null) ...[
            AppBanner(
              message: savedEntryMessage(l10n, lastSaved),
              icon: AppIcons.check,
              actionLabel: l10n.actionUndo,
              onTap: () => undoSaved(
                ScaffoldMessenger.of(context),
                l10n,
                _cubit,
                lastSaved,
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
          ],
          if (problem != null) ...[
            AppBanner(message: problem, tone: BannerTone.negative),
            const SizedBox(height: AppSpacing.s16),
          ],
          FieldLabel(l10n.fieldProduct),
          if (productId == null) ...[
            _picker(data, s, format),
            if (issueText(const [QuickAddIssue.productMissing]) case final t?)
              _ErrorLine(t),
          ] else
            PickedProductField(
              name: s.productName ?? '',
              detail: l10n.inStockCount(format.pieces(stockNow ?? 0)),
              onClear: _cubit.clearProduct,
            ),
          const SizedBox(height: AppSpacing.s16),
          FieldPair(
            leading: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FieldLabel(l10n.fieldQuantity),
                QuantityStepper(
                  value: s.quantity,
                  min: _cubit.minQuantity,
                  onChanged: _cubit.setQuantity,
                ),
              ],
            ),
            trailing: MoneyField(
              controller: _price,
              focusNode: _priceFocus,
              symbol: format.currencySymbol,
              allowDecimals: _cubit.allowsDecimals,
              label: l10n.fieldPrice,
              hint: '0',
              errorText: issueText(const [
                QuickAddIssue.priceMissing,
                QuickAddIssue.priceInvalid,
              ]),
              textInputAction: TextInputAction.done,
              onChanged: _cubit.typePrice,
            ),
          ),
          if (price != null) _TotalLine(format.money(price * s.quantity)),
          if (s.isSold && productId != null) ...[
            if (_oversell(productId, date, s.quantity) case final left?)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s12),
                child: AppBanner(
                  tone: BannerTone.warning,
                  message: left > 0
                      ? l10n.oversellWarning(format.pieces(left))
                      : l10n.oversellNone,
                ),
              ),
          ],
          const SizedBox(height: AppSpacing.s12),
          AppListRow(
            icon: AppIcons.date,
            label: l10n.fieldDate,
            value: format.date(date, today),
            padded: false,
            onTap: () => _pickDate(l10n, data),
          ),
          AppListRow(
            icon: AppIcons.note,
            label: l10n.fieldMore,
            trailingIcon: s.moreOpen ? AppIcons.collapse : AppIcons.expand,
            padded: false,
            divider: s.moreOpen,
            onTap: _cubit.toggleMore,
          ),
          if (s.moreOpen)
            s.isSold
                ? _soldMore(l10n, data, s, format, issueText)
                : _boughtMore(l10n, data, s),
          const SizedBox(height: AppSpacing.s16),
        ],
      ),
      footer: AppButtonBar(
        primary: AppButton(
          label: l10n.actionSave,
          loading: s.saving,
          onPressed: s.deleting ? null : _save,
        ),
        secondary: editing
            ? AppButton.destructive(
                label: l10n.actionDelete,
                icon: AppIcons.delete,
                loading: s.deleting,
                onPressed: s.saving ? null : _delete,
              )
            : AppButton.secondary(
                label: l10n.actionAddAnother,
                onPressed: s.saving ? null : _saveAndAddAnother,
              ),
      ),
    );
  }

  /// Pieces left at [date] when the sale takes more than that (spec §4.5:
  /// warn, never block); `null` when there is enough stock.
  int? _oversell(int productId, CalendarDate date, int qty) {
    final left = _cubit.stockFor(productId, date);
    return qty > left ? (left > 0 ? left : 0) : null;
  }

  Widget _picker(BookData data, QuickAddState s, AppFormat format) {
    final catalog = data.catalog;
    final l10n = format.l10n;
    PickerItem item(Product p) => PickerItem(
      title: p.name,
      subtitle: l10n.inStockCount(
        format.pieces(data.ledger.stockOf(p.id).quantity),
      ),
      onTap: () => _pick(p),
    );
    final typed = cleanLine(_query);
    PickerCreateOption? create;
    if (typed != null) {
      final match = catalog.exactMatch(typed);
      if (match == null) {
        create = PickerCreateOption(
          kind: PickerCreateKind.add,
          name: typed,
          onTap: () => _create(typed),
        );
      } else if (match.isArchived) {
        create = PickerCreateOption(
          kind: PickerCreateKind.restore,
          name: match.name,
          onTap: () => _restore(match),
        );
      }
    }
    return ProductPicker(
      controller: _search,
      focusNode: _searchFocus,
      recent: [
        for (final p in catalog.recentProducts(s.kind))
          PickerItem(title: p.name, onTap: () => _pick(p)),
      ],
      results: typed == null
          ? const []
          : catalog.search(typed).take(30).map(item).toList(),
      createOption: create,
      onQueryChanged: (text) => setState(() => _query = text),
    );
  }

  Widget _soldMore(
    AppLocalizations l10n,
    BookData data,
    QuickAddState s,
    AppFormat format,
    String? Function(List<QuickAddIssue>) issueText,
  ) {
    final due = s.dueDate;
    final dueError = issueText(const [QuickAddIssue.dueBeforeSale]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSwitchRow(
          icon: AppIcons.customer,
          label: l10n.fieldOwed,
          caption: l10n.fieldOwedCaption,
          value: s.owed,
          onChanged: (owed) => _cubit.setOwed(owed: owed),
          divider: !s.owed,
        ),
        if (s.owed) ...[
          const SizedBox(height: AppSpacing.s8),
          AppTextField(
            controller: _customer,
            label: l10n.fieldCustomer,
            maxLength: TextLimits.line,
            textCapitalization: TextCapitalization.words,
            errorText: issueText(const [QuickAddIssue.customerMissing]),
            onChanged: _cubit.typeCustomer,
          ),
          _Suggestions(
            values: suggest(data.catalog.customers, s.customer),
            onPick: (value) => _setText(_customer, value, _cubit.typeCustomer),
          ),
          const SizedBox(height: AppSpacing.s4),
          AppListRow(
            icon: AppIcons.reminders,
            label: l10n.fieldDueDate,
            value: due == null
                ? l10n.dueDateNone
                : format.date(due, _cubit.today),
            padded: false,
            divider: due == null && dueError == null,
            onTap: () => _pickDueDate(l10n),
          ),
          if (dueError != null) _ErrorLine(dueError),
          if (due != null)
            Align(
              alignment: Alignment.centerLeft,
              child: AppButton.text(
                label: l10n.dueDateRemove,
                onPressed: () => _cubit.setDueDate(null),
              ),
            ),
          // Payments of an existing sale are managed under Owed (Phase 8);
          // "Paid now" is for new sales only.
          if (!_cubit.isEditing) ...[
            const SizedBox(height: AppSpacing.s12),
            MoneyField(
              controller: _paidNow,
              symbol: format.currencySymbol,
              allowDecimals: data.currency.allowsDecimals,
              label: l10n.fieldPaidNow,
              hint: '0',
              errorText: issueText(const [
                QuickAddIssue.paidNowInvalid,
                QuickAddIssue.paidNowTooLarge,
              ]),
              onChanged: _cubit.typePaidNow,
            ),
          ],
          const SizedBox(height: AppSpacing.s16),
        ],
        AppTextField(
          controller: _channel,
          label: l10n.fieldChannel,
          hint: l10n.fieldChannelHint,
          maxLength: TextLimits.line,
          onChanged: _cubit.typeChannel,
        ),
        _Suggestions(
          values: suggest(data.catalog.channels, s.channel),
          onPick: (value) => _setText(_channel, value, _cubit.typeChannel),
        ),
        const SizedBox(height: AppSpacing.s12),
        _noteField(l10n),
      ],
    );
  }

  Widget _boughtMore(AppLocalizations l10n, BookData data, QuickAddState s) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSwitchRow(
            icon: AppIcons.products,
            label: l10n.fieldOpeningStock,
            caption: l10n.fieldOpeningStockCaption,
            value: s.openingStock,
            onChanged: (opening) => _cubit.setOpeningStock(opening: opening),
          ),
          const SizedBox(height: AppSpacing.s12),
          AppTextField(
            controller: _supplier,
            label: l10n.fieldSupplier,
            maxLength: TextLimits.line,
            onChanged: _cubit.typeSupplier,
          ),
          _Suggestions(
            values: suggest(data.catalog.suppliers, s.supplier),
            onPick: (value) => _setText(_supplier, value, _cubit.typeSupplier),
          ),
          const SizedBox(height: AppSpacing.s12),
          _noteField(l10n),
        ],
      );

  Widget _noteField(AppLocalizations l10n) => AppTextField(
    controller: _note,
    label: l10n.fieldNote,
    multiline: true,
    maxLength: TextLimits.note,
    onChanged: _cubit.typeNote,
  );

  void _setText(
    TextEditingController controller,
    String value,
    ValueChanged<String> onChanged,
  ) {
    controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    onChanged(value);
  }
}

class _TotalLine extends StatelessWidget {
  const _TotalLine(this.total);

  final String total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            l10n.fieldTotal,
            style: context.type.callout.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Text(
              total,
              textAlign: TextAlign.end,
              style: context.type.headline.tabular,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorLine extends StatelessWidget {
  const _ErrorLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.s4),
    child: Text(
      text,
      style: context.type.callout.copyWith(color: context.colors.negative),
    ),
  );
}

class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.values, required this.onPick});

  final List<String> values;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: AppSpacing.s8,
      children: [
        for (final value in values)
          AppChip(label: value, onTap: () => onPick(value)),
      ],
    );
  }
}

/// Plain words for a form problem.
String quickAddIssueMessage(AppLocalizations l10n, QuickAddIssue issue) =>
    switch (issue) {
      QuickAddIssue.productMissing => l10n.errorPickProduct,
      QuickAddIssue.priceMissing => l10n.errorPriceMissing,
      QuickAddIssue.priceInvalid => l10n.amountInvalid,
      QuickAddIssue.customerMissing => l10n.errorCustomerMissing,
      QuickAddIssue.dueBeforeSale => l10n.errorDueBeforeSale,
      QuickAddIssue.paidNowInvalid => l10n.amountInvalid,
      QuickAddIssue.paidNowTooLarge => l10n.errorPaidNowTooLarge,
    };
