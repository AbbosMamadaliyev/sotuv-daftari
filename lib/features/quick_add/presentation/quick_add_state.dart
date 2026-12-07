import 'package:equatable/equatable.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/domain/catalog/catalog_index.dart';
import 'package:sotuv_daftari/domain/entities/purchase.dart';
import 'package:sotuv_daftari/domain/entities/sale.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';

/// A form problem the user must fix before saving. Shown inline, in plain
/// words, after the first Save tap (spec §6.2).
enum QuickAddIssue {
  productMissing,
  priceMissing,
  priceInvalid,
  customerMissing,
  dueBeforeSale,
  paidNowInvalid,
  paidNowTooLarge;

  /// Issues of fields under "More" (the section opens to show them).
  bool get isInMore => switch (this) {
    customerMissing ||
    dueBeforeSale ||
    paidNowInvalid ||
    paidNowTooLarge => true,
    _ => false,
  };
}

/// A record the sheet just saved (for Undo and the "Saved" message).
sealed class SavedEntry extends Equatable {
  const SavedEntry({required this.productName});

  final String productName;
  int get quantity;
}

final class SavedSale extends SavedEntry {
  const SavedSale(this.sale, {required super.productName, this.previous});

  final Sale sale;

  /// The sale before an edit (Undo puts it back); `null` for a new sale.
  final Sale? previous;

  @override
  int get quantity => sale.quantity;

  @override
  List<Object?> get props => [sale, previous];
}

final class SavedPurchase extends SavedEntry {
  const SavedPurchase(
    this.purchase, {
    required super.productName,
    this.previous,
  });

  final Purchase purchase;

  /// The purchase before an edit; `null` for a new purchase.
  final Purchase? previous;

  @override
  int get quantity => purchase.quantity;

  @override
  List<Object?> get props => [purchase, previous];
}

/// How an Undo ended.
enum UndoResult {
  undone,

  /// The record's month closed in between: it stays as it is.
  monthClosed,

  /// The record changed or disappeared in between; nothing was written.
  failed,
}

/// The existing record an edit sheet changes (spec §6.3: tap a record → the
/// same sheet, prefilled).
sealed class EditTarget extends Equatable {
  const EditTarget();
}

final class EditSale extends EditTarget {
  const EditSale(this.sale);

  final Sale sale;

  @override
  List<Object?> get props => [sale];
}

final class EditPurchase extends EditTarget {
  const EditPurchase(this.purchase);

  final Purchase purchase;

  @override
  List<Object?> get props => [purchase];
}

/// The quick-add draft (spec §6.2). Text fields hold what was typed; they
/// are parsed on save. Lives in an app-scoped cubit, so dismissing the sheet
/// keeps it (PLAN.md §5: survives dismiss, not an app kill).
final class QuickAddState extends Equatable {
  const QuickAddState({
    this.kind = EntryKind.sold,
    this.productId,
    this.productName,
    this.quantity = 1,
    this.price = '',
    this.priceEdited = false,
    this.date,
    this.moreOpen = false,
    this.note = '',
    this.channel = '',
    this.owed = false,
    this.customer = '',
    this.dueDate,
    this.paidNow = '',
    this.supplier = '',
    this.openingStock = false,
    this.showErrors = false,
    this.saving = false,
    this.rejection,
    this.saveFailed = false,
    this.lastSaved,
    this.formRevision = 0,
    this.deleting = false,
  });

  final EntryKind kind;
  final int? productId;

  /// Name of [productId] when it was picked (a product created or restored
  /// in the sheet reaches the book a moment later).
  final String? productName;
  final int quantity;

  /// Price per piece as typed ("15 000").
  final String price;

  /// The user typed the price; a product change then keeps it instead of
  /// prefilling the last price.
  final bool priceEdited;

  /// `null` = today (so a draft never sticks to yesterday's "today").
  final CalendarDate? date;
  final bool moreOpen;
  final String note;

  // Sold only.
  final String channel;
  final bool owed;
  final String customer;
  final CalendarDate? dueDate;

  /// "Paid now" of an owed sale, as typed; empty = nothing paid yet.
  final String paidNow;

  // Bought only.
  final String supplier;
  final bool openingStock;

  /// Inline problems are shown after the first Save tap.
  final bool showErrors;
  final bool saving;

  /// Why the database refused the last save (closed month, archived
  /// product…).
  final WriteRejection? rejection;

  /// The last save failed for another reason (the database could not
  /// write); nothing was saved.
  final bool saveFailed;

  /// Shown in the sheet after "Add another" (with Undo).
  final SavedEntry? lastSaved;

  /// Bumped whenever the cubit (not the user) changes text fields — a
  /// prefilled price, a reset form — so the sheet refreshes its inputs.
  final int formRevision;

  /// An edit sheet is deleting its record.
  final bool deleting;

  bool get isSold => kind == EntryKind.sold;

  QuickAddState copyWith({
    EntryKind? kind,
    int? Function()? productId,
    String? Function()? productName,
    int? quantity,
    String? price,
    bool? priceEdited,
    CalendarDate? Function()? date,
    bool? moreOpen,
    String? note,
    String? channel,
    bool? owed,
    String? customer,
    CalendarDate? Function()? dueDate,
    String? paidNow,
    String? supplier,
    bool? openingStock,
    bool? showErrors,
    bool? saving,
    WriteRejection? Function()? rejection,
    bool? saveFailed,
    SavedEntry? Function()? lastSaved,
    int? formRevision,
    bool? deleting,
  }) => QuickAddState(
    kind: kind ?? this.kind,
    productId: productId == null ? this.productId : productId(),
    productName: productName == null ? this.productName : productName(),
    quantity: quantity ?? this.quantity,
    price: price ?? this.price,
    priceEdited: priceEdited ?? this.priceEdited,
    date: date == null ? this.date : date(),
    moreOpen: moreOpen ?? this.moreOpen,
    note: note ?? this.note,
    channel: channel ?? this.channel,
    owed: owed ?? this.owed,
    customer: customer ?? this.customer,
    dueDate: dueDate == null ? this.dueDate : dueDate(),
    paidNow: paidNow ?? this.paidNow,
    supplier: supplier ?? this.supplier,
    openingStock: openingStock ?? this.openingStock,
    showErrors: showErrors ?? this.showErrors,
    saving: saving ?? this.saving,
    rejection: rejection == null ? this.rejection : rejection(),
    saveFailed: saveFailed ?? this.saveFailed,
    lastSaved: lastSaved == null ? this.lastSaved : lastSaved(),
    formRevision: formRevision ?? this.formRevision,
    deleting: deleting ?? this.deleting,
  );

  @override
  List<Object?> get props => [
    kind,
    productId,
    productName,
    quantity,
    price,
    priceEdited,
    date,
    moreOpen,
    note,
    channel,
    owed,
    customer,
    dueDate,
    paidNow,
    supplier,
    openingStock,
    showErrors,
    saving,
    rejection,
    saveFailed,
    lastSaved,
    formRevision,
    deleting,
  ];
}
