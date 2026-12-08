import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/core/money/money_formatter.dart';
import 'package:sotuv_daftari/core/money/money_input.dart';
import 'package:sotuv_daftari/domain/catalog/catalog_index.dart';
import 'package:sotuv_daftari/domain/entities/currency.dart';
import 'package:sotuv_daftari/domain/entities/drafts.dart';
import 'package:sotuv_daftari/domain/entities/product.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/repositories/product_repository.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';
import 'package:sotuv_daftari/domain/rules/month_lock.dart';
import 'package:sotuv_daftari/domain/rules/sale_rules.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';
import 'package:sotuv_daftari/features/quick_add/presentation/quick_add_state.dart';
import 'package:sotuv_daftari/features/records/presentation/record_actions.dart';

/// Quick add (spec §6.2): one form for Sold / Bought. App-scoped, so the
/// draft survives dismissing the sheet. Reads prices and products from the
/// live [BookCubit]; writes through the repositories, which re-check every
/// rule.
///
/// With [editing] the same form edits an existing sale or purchase (spec
/// §6.3): it starts with the record's values, Save updates it, Undo puts the
/// old values back, and the record can be deleted. Such a cubit lives as
/// long as its sheet.
class QuickAddCubit extends Cubit<QuickAddState> {
  QuickAddCubit({
    required this._book,
    required this._products,
    required this._sales,
    required this._purchases,
    required this._clock,
    this.editing,
    this._decimalSeparator = ',',
  }) : super(const QuickAddState()) {
    final target = editing;
    if (target != null) emit(_editState(target));
  }

  final BookCubit _book;
  final ProductRepository _products;
  final SaleRepository _sales;
  final PurchaseRepository _purchases;
  final Clock _clock;

  /// The record this form edits; `null` in quick add.
  final EditTarget? editing;

  /// Decimal mark of the app language, for prefilled prices ("12,50").
  String _decimalSeparator;

  BookData? get _data => _book.state.data;

  AppCurrency get _currency => _data?.currency ?? AppCurrency.fallback;

  bool get isEditing => editing != null;

  CalendarDate get today => CalendarDate.fromDateTime(_clock.now());

  /// The record date: the picked one, or today.
  CalendarDate get date => state.date ?? today;

  /// Whether typed amounts may have decimals: the currency's rule, or an
  /// edited record whose price already has a fraction (left from a
  /// symbol-only currency change) — editing it must not lose the fraction.
  bool get allowsDecimals {
    if (_currency.allowsDecimals) return true;
    final price = switch (editing) {
      EditSale(:final sale) => sale.unitPrice,
      EditPurchase(:final purchase) => purchase.unitPrice,
      null => null,
    };
    return price != null && price.minorUnits % Money.minorPerMajor != 0;
  }

  /// The smallest quantity: an edited sale can't go below its returned
  /// pieces (spec §4.7.5).
  int get minQuantity => switch (editing) {
    EditSale(:final sale) => minimumSaleQuantity(
      sale.id,
      _data?.book.returns ?? const [],
    ),
    _ => 1,
  };

  /// The latest date the record may have: today, and for an edited sale the
  /// date of its earliest return or payment (spec §4.7.12–13).
  CalendarDate get latestDate {
    var latest = today;
    final book = _data?.book;
    if (editing case EditSale(:final sale) when book != null) {
      for (final r in book.returns) {
        if (r.saleId == sale.id && r.date.isBefore(latest)) latest = r.date;
      }
      for (final p in book.payments) {
        if (p.saleId == sale.id && p.date.isBefore(latest)) latest = p.date;
      }
    }
    return latest;
  }

  /// Whether [day] can be the record date (not future, not a closed month,
  /// not after [latestDate]).
  bool isSelectableDate(CalendarDate day) =>
      !day.isAfter(latestDate) &&
      isSelectableRecordDate(
        day,
        today,
        reopenedMonth: _data?.settings.reopenedMonth,
      );

  /// Pieces of [productId] in stock on [date] for this record (the
  /// oversell warning, spec §4.7.14). An edited sale's own pieces count as
  /// available.
  int stockFor(int productId, CalendarDate date) {
    final data = _data;
    if (data == null) return 0;
    var left = data.ledger.stockOf(productId, asOf: date).quantity;
    if (editing case EditSale(
      :final sale,
    ) when sale.productId == productId && !sale.date.isAfter(date)) {
      left += sale.quantity;
    }
    return left;
  }

  /// Called when the sheet opens: drops what no longer applies — a date in
  /// a month that closed meanwhile, a product archived or deleted
  /// meanwhile — and clears messages of the last visit.
  void open({required String decimalSeparator}) {
    _decimalSeparator = decimalSeparator;
    var next = state.copyWith(
      showErrors: false,
      rejection: () => null,
      saveFailed: false,
      lastSaved: () => null,
    );
    final picked = state.date;
    if (picked != null && !isSelectableDate(picked)) {
      next = next.copyWith(date: () => null);
    }
    final id = state.productId;
    final catalog = _data?.catalog;
    if (id != null && catalog != null) {
      final product = catalog.product(id);
      if (product == null || product.isArchived) {
        next = _withoutProduct(next);
      } else if (product.name != state.productName) {
        next = next.copyWith(productName: () => product.name);
      }
    }
    emit(next);
  }

  /// Starts over with an empty form (after a restore the draft's product id
  /// would point at another product).
  void discardDraft() {
    if (!isEditing) emit(const QuickAddState());
  }

  void setKind(EntryKind kind) {
    // An edit keeps its type: a sale stays a sale.
    if (kind == state.kind || isEditing) return;
    var next = _edited(state.copyWith(kind: kind, showErrors: false));
    if (!state.priceEdited && state.productId != null) {
      next = _withPrefilledPrice(next);
    }
    emit(next);
  }

  void pickProduct(Product product) {
    var next = _edited(
      state.copyWith(
        productId: () => product.id,
        productName: () => product.name,
      ),
    );
    if (!state.priceEdited) next = _withPrefilledPrice(next);
    emit(next);
  }

  void clearProduct() => emit(_withoutProduct(_edited(state)));

  /// "Add 'xyz' as a new product" inside the form (spec §6.2). If the name
  /// belongs to a product already, that one is picked (and restored when
  /// archived) instead of creating a duplicate.
  Future<void> createProduct(String name) async {
    final existing = _data?.catalog.exactMatch(name);
    if (existing != null) {
      if (existing.isArchived) return restoreProduct(existing);
      return pickProduct(existing);
    }
    try {
      final product = await _products.create(ProductDraft(name: name));
      pickProduct(product);
    } on WriteRejected catch (e) {
      emit(state.copyWith(rejection: () => e.reason));
    }
  }

  /// "Restore 'xyz' from the archive" inside the form.
  Future<void> restoreProduct(Product product) async {
    try {
      await _products.setArchived(product.id, archived: false);
      pickProduct(product);
    } on WriteRejected catch (e) {
      emit(state.copyWith(rejection: () => e.reason));
    }
  }

  void setQuantity(int quantity) =>
      emit(_edited(state.copyWith(quantity: quantity)));

  void typePrice(String text) => emit(
    _edited(state.copyWith(price: text, priceEdited: text.trim().isNotEmpty)),
  );

  /// A new record keeps "today" unstored (a draft never sticks to
  /// yesterday); an edited record keeps the date it was given.
  void setDate(CalendarDate day) => emit(
    _edited(
      state.copyWith(date: () => day == today && !isEditing ? null : day),
    ),
  );

  void toggleMore() => emit(state.copyWith(moreOpen: !state.moreOpen));

  void typeNote(String text) => emit(_edited(state.copyWith(note: text)));

  void typeChannel(String text) => emit(_edited(state.copyWith(channel: text)));

  void setOwed({required bool owed}) =>
      emit(_edited(state.copyWith(owed: owed)));

  void typeCustomer(String text) =>
      emit(_edited(state.copyWith(customer: text)));

  void setDueDate(CalendarDate? day) =>
      emit(_edited(state.copyWith(dueDate: () => day)));

  void typePaidNow(String text) => emit(_edited(state.copyWith(paidNow: text)));

  void typeSupplier(String text) =>
      emit(_edited(state.copyWith(supplier: text)));

  void setOpeningStock({required bool opening}) =>
      emit(_edited(state.copyWith(openingStock: opening)));

  void dismissLastSaved() => emit(state.copyWith(lastSaved: () => null));

  /// What must be fixed before saving (empty = ready).
  List<QuickAddIssue> issues() {
    final s = state;
    final result = <QuickAddIssue>[];
    if (s.productId == null) result.add(QuickAddIssue.productMissing);
    final price = _parse(s.price);
    if (s.price.trim().isEmpty) {
      result.add(QuickAddIssue.priceMissing);
    } else if (price == null) {
      result.add(QuickAddIssue.priceInvalid);
    }
    if (s.isSold && s.owed) {
      if (cleanLine(s.customer) == null) {
        result.add(QuickAddIssue.customerMissing);
      }
      final due = s.dueDate;
      if (due != null && due.isBefore(date)) {
        result.add(QuickAddIssue.dueBeforeSale);
      }
      if (s.paidNow.trim().isNotEmpty) {
        final paid = _parse(s.paidNow);
        if (paid == null || !paid.isPositive) {
          result.add(QuickAddIssue.paidNowInvalid);
        } else if (price != null && paid > price * s.quantity) {
          result.add(QuickAddIssue.paidNowTooLarge);
        }
      }
    }
    return result;
  }

  /// Saves the record. Returns it (for Undo), or `null` when something must
  /// be fixed first — then the problems are shown inline. With
  /// [addAnother] the sheet stays open: product, quantity, price and the
  /// per-sale fields are cleared; type, date, channel, supplier and
  /// "Opening stock" stay for the next entry.
  Future<SavedEntry?> save({bool addAnother = false}) async {
    if (state.saving) return null;
    final problems = issues();
    if (problems.isNotEmpty) {
      emit(
        state.copyWith(
          showErrors: true,
          rejection: () => null,
          saveFailed: false,
          moreOpen: state.moreOpen || problems.any((i) => i.isInMore),
        ),
      );
      return null;
    }
    final s = state;
    final price = _parse(s.price)!;
    emit(s.copyWith(saving: true, rejection: () => null, saveFailed: false));
    try {
      final SavedEntry entry;
      final name = s.productName ?? '';
      final target = editing;
      if (s.isSold) {
        final owed = s.owed;
        final draft = SaleDraft(
          productId: s.productId!,
          quantity: s.quantity,
          unitPrice: price,
          date: date,
          paymentStatus: owed ? PaymentStatus.owed : PaymentStatus.paid,
          channel: s.channel,
          customerName: owed ? s.customer : null,
          dueDate: owed ? s.dueDate : null,
          note: s.note,
        );
        if (target is EditSale) {
          final sale = await _sales.update(target.sale.id, draft);
          entry = SavedSale(sale, productName: name, previous: target.sale);
        } else {
          final sale = await _sales.add(
            draft,
            paidNow: owed && s.paidNow.trim().isNotEmpty
                ? _parse(s.paidNow)
                : null,
          );
          entry = SavedSale(sale, productName: name);
        }
      } else {
        final draft = PurchaseDraft(
          productId: s.productId!,
          quantity: s.quantity,
          unitPrice: price,
          date: date,
          supplier: s.supplier,
          isOpeningStock: s.openingStock,
          note: s.note,
        );
        if (target is EditPurchase) {
          final purchase = await _purchases.update(target.purchase.id, draft);
          entry = SavedPurchase(
            purchase,
            productName: name,
            previous: target.purchase,
          );
        } else {
          final purchase = await _purchases.add(draft);
          entry = SavedPurchase(purchase, productName: name);
        }
      }
      if (target != null) {
        // The edit sheet closes now.
        emit(state.copyWith(saving: false));
        return entry;
      }
      emit(
        addAnother
            ? QuickAddState(
                kind: s.kind,
                date: s.date,
                moreOpen: s.moreOpen,
                channel: s.channel,
                supplier: s.supplier,
                openingStock: s.openingStock,
                lastSaved: entry,
                formRevision: s.formRevision + 1,
              )
            : QuickAddState(kind: s.kind, formRevision: s.formRevision + 1),
      );
      return entry;
    } on WriteRejected catch (e) {
      emit(
        state.copyWith(
          saving: false,
          showErrors: true,
          rejection: () => e.reason,
        ),
      );
      return null;
    } on Object catch (error, stack) {
      debugPrint('[quick add] save failed: $error\n$stack');
      emit(state.copyWith(saving: false, saveFailed: true));
      return null;
    }
  }

  /// Undo of a save: deletes a new record again (a sale with its "paid
  /// now" payment), or puts an edited record's old values back. When the
  /// database refuses — e.g. the month closed in between — the record stays
  /// as it is and nothing is lost. Safe to call after the sheet (and an edit
  /// cubit) is gone.
  Future<UndoResult> undo(SavedEntry entry) async {
    final isEdit = switch (entry) {
      SavedSale(:final previous) => previous != null,
      SavedPurchase(:final previous) => previous != null,
    };
    try {
      switch (entry) {
        case SavedSale(:final sale, :final previous):
          if (previous != null) {
            await _sales.update(previous.id, SaleDraft.of(previous));
          } else {
            await _sales.delete(sale.id);
          }
        case SavedPurchase(:final purchase, :final previous):
          if (previous != null) {
            await _purchases.update(previous.id, PurchaseDraft.of(previous));
          } else {
            await _purchases.delete(purchase.id);
          }
      }
    } on WriteRejected catch (e) {
      if (e.reason == WriteRejection.monthLocked) return UndoResult.monthClosed;
      // Deleting a new record that is already gone is a done undo.
      if (isEdit || e.reason != WriteRejection.notFound) {
        return UndoResult.failed;
      }
    } on Object catch (error, stack) {
      debugPrint('[quick add] undo failed: $error\n$stack');
      return UndoResult.failed;
    }
    if (!isClosed && state.lastSaved == entry) {
      emit(state.copyWith(lastSaved: () => null));
    }
    return UndoResult.undone;
  }

  /// Deletes the edited record (a sale with its returns and payments, spec
  /// §4.7.8). Returns what was removed, for Undo; `null` when refused — the
  /// reason is shown in the sheet.
  Future<DeletedRecord?> delete() async {
    final target = editing;
    if (target == null || state.deleting || state.saving) return null;
    emit(
      state.copyWith(deleting: true, rejection: () => null, saveFailed: false),
    );
    try {
      final DeletedRecord deleted = switch (target) {
        EditSale(:final sale) => DeletedSaleRecord(
          await _sales.delete(sale.id),
        ),
        EditPurchase(:final purchase) => DeletedPurchaseRecord(
          await _purchases.delete(purchase.id),
        ),
      };
      emit(state.copyWith(deleting: false));
      return deleted;
    } on WriteRejected catch (e) {
      emit(state.copyWith(deleting: false, rejection: () => e.reason));
    } on Object catch (error, stack) {
      debugPrint('[quick add] delete failed: $error\n$stack');
      emit(state.copyWith(deleting: false, saveFailed: true));
    }
    return null;
  }

  Money? _parse(String text) =>
      parseMoneyInput(text, allowDecimals: allowsDecimals);

  /// The form as an edit starts: the record's values; its price counts as
  /// typed (never replaced by a prefill); "More" is open when it has
  /// anything in it.
  QuickAddState _editState(EditTarget target) => switch (target) {
    EditSale(:final sale) => QuickAddState(
      productId: sale.productId,
      productName: _data?.catalog.product(sale.productId)?.name,
      quantity: sale.quantity,
      price: _inputText(sale.unitPrice),
      priceEdited: true,
      date: sale.date,
      moreOpen: sale.isOwed || sale.channel != null || sale.note != null,
      note: sale.note ?? '',
      channel: sale.channel ?? '',
      owed: sale.isOwed,
      customer: sale.customerName ?? '',
      dueDate: sale.dueDate,
    ),
    EditPurchase(:final purchase) => QuickAddState(
      kind: EntryKind.bought,
      productId: purchase.productId,
      productName: _data?.catalog.product(purchase.productId)?.name,
      quantity: purchase.quantity,
      price: _inputText(purchase.unitPrice),
      priceEdited: true,
      date: purchase.date,
      moreOpen:
          purchase.isOpeningStock ||
          purchase.supplier != null ||
          purchase.note != null,
      note: purchase.note ?? '',
      supplier: purchase.supplier ?? '',
      openingStock: purchase.isOpeningStock,
    ),
  };

  /// Any edit clears the database's last refusal (it may no longer apply).
  QuickAddState _edited(QuickAddState s) =>
      s.copyWith(rejection: () => null, saveFailed: false);

  QuickAddState _withoutProduct(QuickAddState s) {
    var next = s.copyWith(productId: () => null, productName: () => null);
    if (!s.priceEdited && s.price.isNotEmpty) {
      next = next.copyWith(price: '', formRevision: s.formRevision + 1);
    }
    return next;
  }

  QuickAddState _withPrefilledPrice(QuickAddState s) {
    final id = s.productId;
    final last = id == null ? null : _data?.catalog.lastPrice(id, s.kind);
    return s.copyWith(
      price: last == null ? '' : _inputText(last),
      priceEdited: false,
      formRevision: s.formRevision + 1,
    );
  }

  /// [amount] as the money field shows it while typing ("15 000", "12,50").
  /// A fraction in a whole-number currency (left from a symbol-only currency
  /// change) is not prefilled: the user types the price.
  String _inputText(Money amount) {
    final minor = amount.minorUnits.abs();
    final fraction = minor % Money.minorPerMajor;
    if (fraction != 0 && !allowsDecimals) return '';
    // Same grouping as the money field types (no-break space).
    final whole = groupDigits('${minor ~/ Money.minorPerMajor}', '\u00A0');
    if (fraction == 0) return whole;
    return '$whole$_decimalSeparator${fraction.toString().padLeft(2, '0')}';
  }
}
