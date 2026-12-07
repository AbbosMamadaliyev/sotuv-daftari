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
import 'package:sotuv_daftari/domain/rules/write_rules.dart';
import 'package:sotuv_daftari/features/quick_add/presentation/quick_add_state.dart';

/// Quick add (spec §6.2): one form for Sold / Bought. App-scoped, so the
/// draft survives dismissing the sheet. Reads prices and products from the
/// live [BookCubit]; writes through the repositories, which re-check every
/// rule.
class QuickAddCubit extends Cubit<QuickAddState> {
  QuickAddCubit({
    required this._book,
    required this._products,
    required this._sales,
    required this._purchases,
    required this._clock,
  }) : super(const QuickAddState());

  final BookCubit _book;
  final ProductRepository _products;
  final SaleRepository _sales;
  final PurchaseRepository _purchases;
  final Clock _clock;

  /// Decimal mark of the app language, for prefilled prices ("12,50").
  String _decimalSeparator = ',';

  BookData? get _data => _book.state.data;

  AppCurrency get _currency => _data?.currency ?? AppCurrency.fallback;

  CalendarDate get today => CalendarDate.fromDateTime(_clock.now());

  /// The record date: the picked one, or today.
  CalendarDate get date => state.date ?? today;

  /// Whether [day] can be a record date (not future, not a closed month).
  bool isSelectableDate(CalendarDate day) => isSelectableRecordDate(
    day,
    today,
    reopenedMonth: _data?.settings.reopenedMonth,
  );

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

  void setKind(EntryKind kind) {
    if (kind == state.kind) return;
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

  void setDate(CalendarDate day) =>
      emit(_edited(state.copyWith(date: () => day == today ? null : day)));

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
      if (s.isSold) {
        final owed = s.owed;
        final sale = await _sales.add(
          SaleDraft(
            productId: s.productId!,
            quantity: s.quantity,
            unitPrice: price,
            date: date,
            paymentStatus: owed ? PaymentStatus.owed : PaymentStatus.paid,
            channel: s.channel,
            customerName: owed ? s.customer : null,
            dueDate: owed ? s.dueDate : null,
            note: s.note,
          ),
          paidNow: owed && s.paidNow.trim().isNotEmpty
              ? _parse(s.paidNow)
              : null,
        );
        entry = SavedSale(sale, productName: name);
      } else {
        final purchase = await _purchases.add(
          PurchaseDraft(
            productId: s.productId!,
            quantity: s.quantity,
            unitPrice: price,
            date: date,
            supplier: s.supplier,
            isOpeningStock: s.openingStock,
            note: s.note,
          ),
        );
        entry = SavedPurchase(purchase, productName: name);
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

  /// Undo of a save: deletes the record again (a sale with its "paid now"
  /// payment). Returns false when the database refused — e.g. its month
  /// closed in between; the record then stays and nothing is lost.
  Future<bool> undo(SavedEntry entry) async {
    try {
      switch (entry) {
        case SavedSale(:final sale):
          await _sales.delete(sale.id);
        case SavedPurchase(:final purchase):
          await _purchases.delete(purchase.id);
      }
    } on WriteRejected catch (e) {
      if (e.reason != WriteRejection.notFound) return false;
    }
    if (state.lastSaved == entry) {
      emit(state.copyWith(lastSaved: () => null));
    }
    return true;
  }

  Money? _parse(String text) =>
      parseMoneyInput(text, allowDecimals: _currency.allowsDecimals);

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
    if (fraction != 0 && !_currency.allowsDecimals) return '';
    // Same grouping as the money field types (no-break space).
    final whole = groupDigits('${minor ~/ Money.minorPerMajor}', '\u00A0');
    if (fraction == 0) return whole;
    return '$whole$_decimalSeparator${fraction.toString().padLeft(2, '0')}';
  }
}
