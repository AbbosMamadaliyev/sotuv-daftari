// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Sotuv daftari';

  @override
  String get startupErrorTitle => 'Couldn\'t open your data';

  @override
  String get startupErrorTooNew =>
      'Your data was saved by a newer version of the app. Update the app — your data is safe and was not changed.';

  @override
  String get startupErrorGeneric =>
      'Something went wrong while opening your data. Nothing was changed. Restart the app; if this happens again, update it.';

  @override
  String get actionSave => 'Save';

  @override
  String get actionUndo => 'Undo';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionClose => 'Close';

  @override
  String get actionClear => 'Clear';

  @override
  String get actionAddRecord => 'Add a record';

  @override
  String get savedMessage => 'Saved';

  @override
  String get loadingLabel => 'Loading…';

  @override
  String get searchHint => 'Search';

  @override
  String get tabHome => 'Home';

  @override
  String get tabProducts => 'Products';

  @override
  String get tabArchive => 'Archive';

  @override
  String get tabMore => 'More';

  @override
  String get recordSold => 'Sold';

  @override
  String get recordBought => 'Bought';

  @override
  String get recordExpense => 'Expense';

  @override
  String get statProfit => 'Profit';

  @override
  String get statLoss => 'Loss';

  @override
  String get statSales => 'Sales';

  @override
  String get statBought => 'Bought';

  @override
  String get statExpenses => 'Expenses';

  @override
  String get statNetProfit => 'Net profit';

  @override
  String get statStockLeft => 'Stock left';

  @override
  String get statOwedToMe => 'Owed to me';

  @override
  String piecesCount(String count) {
    return '$count pcs';
  }

  @override
  String inStockCount(String count) {
    return 'In stock: $count';
  }

  @override
  String needsReviewBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sales need checking',
      one: '1 sale needs checking',
    );
    return '$_temp0';
  }

  @override
  String get needsReviewMark => 'Check this';

  @override
  String get lowStockMark => 'Running low';

  @override
  String get monthClosed => 'Month closed';

  @override
  String get monthPrevious => 'Previous month';

  @override
  String get monthNext => 'Next month';

  @override
  String get fieldProduct => 'Product';

  @override
  String get fieldQuantity => 'Quantity';

  @override
  String get fieldPrice => 'Price per piece';

  @override
  String get fieldDate => 'Date';

  @override
  String get fieldMore => 'More';

  @override
  String get fieldTotal => 'Total';

  @override
  String get dateToday => 'Today';

  @override
  String get quantityDecrease => 'Decrease';

  @override
  String get quantityIncrease => 'Increase';

  @override
  String get amountInvalid => 'Check the amount';

  @override
  String get pickerRecent => 'Recent';

  @override
  String pickerAddNew(String name) {
    return 'Add “$name” as a new product';
  }

  @override
  String pickerRestore(String name) {
    return 'Restore “$name” from the archive';
  }

  @override
  String get pickerNoResults => 'Nothing found';

  @override
  String get emptyProductsTitle => 'No products yet';

  @override
  String get emptyProductsBody =>
      'Add your first product, or just record a purchase — the product is added right there.';

  @override
  String get emptyProductsAction => 'Add product';

  @override
  String reopenMonthTitle(String month) {
    return 'Open $month for changes?';
  }

  @override
  String get reopenMonthBody => 'Numbers of the months after it may change.';

  @override
  String get reopenMonthConfirm => 'Open month';

  @override
  String get dateYesterday => 'Yesterday';

  @override
  String percentValue(String value) {
    return '$value%';
  }

  @override
  String savedSale(String name, String count) {
    return 'Sold: $name × $count';
  }

  @override
  String savedPurchase(String name, String count) {
    return 'Bought: $name × $count';
  }

  @override
  String get undoFailedMonthClosed =>
      'Couldn\'t undo: that month is closed now. The record stays.';

  @override
  String get datePickerHint => 'Closed months can\'t be picked';

  @override
  String get dueDatePickerHint => 'When will the customer pay?';

  @override
  String get actionAddAnother => 'Add another';

  @override
  String get actionEdit => 'Edit';

  @override
  String oversellWarning(String count) {
    return 'Only $count in stock. You can still save — the sale will be marked “Check this”.';
  }

  @override
  String get oversellNone =>
      'Not in stock. You can still save — the sale will be marked “Check this”.';

  @override
  String get fieldOwed => 'On credit';

  @override
  String get fieldOwedCaption => 'The customer pays later';

  @override
  String get fieldCustomer => 'Customer';

  @override
  String get fieldDueDate => 'Pay by';

  @override
  String get dueDateNone => 'Not set';

  @override
  String get dueDateRemove => 'Remove the date';

  @override
  String get fieldPaidNow => 'Paid now';

  @override
  String get fieldChannel => 'Where sold';

  @override
  String get fieldChannelHint => 'Instagram, Telegram, shop…';

  @override
  String get fieldNote => 'Note';

  @override
  String get fieldOpeningStock => 'Opening stock';

  @override
  String get fieldOpeningStockCaption =>
      'Goods you had before starting. Counted in stock, not in “Bought”.';

  @override
  String get fieldSupplier => 'Supplier';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldSku => 'Code (optional)';

  @override
  String get fieldMinStock => 'Warn when this many are left';

  @override
  String get fieldMinStockHint => 'e.g. 5';

  @override
  String get fieldMinStockHelp => 'Leave empty to never warn';

  @override
  String get pickerChange => 'Change product';

  @override
  String get errorPickProduct => 'Choose a product';

  @override
  String get errorPriceMissing => 'Enter the price';

  @override
  String get errorCustomerMissing => 'Enter the customer\'s name';

  @override
  String get errorDueBeforeSale => 'Can\'t be before the sale date';

  @override
  String get errorPaidNowTooLarge => 'More than the total';

  @override
  String get errorMonthClosed =>
      'This date is in a closed month. Choose another date.';

  @override
  String get errorFutureDate => 'The date can\'t be in the future.';

  @override
  String get errorProductArchived =>
      'This product is in the archive. Restore it first.';

  @override
  String get errorNotFound => 'This no longer exists.';

  @override
  String get errorNameTaken => 'A product with this name already exists.';

  @override
  String get errorNameArchived => 'A product in the archive has this name.';

  @override
  String get errorNameEmpty => 'Enter a name';

  @override
  String get errorWholeNumber => 'Enter a whole number';

  @override
  String get errorSaveGeneric =>
      'Couldn\'t save. Check the fields and try again.';

  @override
  String get errorSaveFailed => 'Storage error: nothing was saved. Try again.';

  @override
  String get productsSearchHint => 'Search products';

  @override
  String get filterActive => 'Active';

  @override
  String get filterArchived => 'Archived';

  @override
  String productCostShort(String amount) {
    return 'cost $amount';
  }

  @override
  String productPriceShort(String amount) {
    return 'sells $amount';
  }

  @override
  String productMarginShort(String percent) {
    return 'profit $percent';
  }

  @override
  String get productNewTitle => 'New product';

  @override
  String get productEditTitle => 'Edit product';

  @override
  String productSavedMessage(String name) {
    return 'Added: $name';
  }

  @override
  String get productArchive => 'Move to archive';

  @override
  String get productRestore => 'Restore';

  @override
  String get productDelete => 'Delete product';

  @override
  String get productArchivedBanner =>
      'This product is in the archive: it isn\'t offered when recording.';

  @override
  String productArchivedMessage(String name) {
    return 'Archived: $name';
  }

  @override
  String productRestoredMessage(String name) {
    return 'Restored: $name';
  }

  @override
  String productDeletedMessage(String name) {
    return 'Deleted: $name';
  }

  @override
  String get statInStock => 'In stock';

  @override
  String get statStockValue => 'Stock value';

  @override
  String get statAverageCost => 'Average cost';

  @override
  String get statLastSalePrice => 'Last selling price';

  @override
  String get statProfitPerPiece => 'Profit per piece';

  @override
  String lowStockAt(String count) {
    return 'Warn at $count';
  }

  @override
  String get sectionHistory => 'History';

  @override
  String get historyEmpty => 'No records yet';

  @override
  String get historyReturn => 'Return';

  @override
  String get historyAdjustment => 'Stock correction';

  @override
  String get reasonCountCorrection => 'recount';

  @override
  String get reasonDamaged => 'damaged';

  @override
  String get reasonLost => 'lost';

  @override
  String get reasonGift => 'gift';

  @override
  String get reasonOther => 'other';

  @override
  String get homeProfitCaption => 'Sales minus the cost of the goods sold';

  @override
  String homeProfitCaptionCorrections(String amount) {
    return 'Sales − cost of goods sold, with stock corrections: $amount';
  }

  @override
  String statSalesReturns(String amount) {
    return 'Returns: $amount';
  }

  @override
  String get sectionMonthRecords => 'Records of the month';

  @override
  String get actionSeeAll => 'See all';

  @override
  String get todayEmpty => 'Nothing recorded today yet';

  @override
  String get homeEmptyTitle => 'Your notebook is empty';

  @override
  String get homeEmptyBody =>
      'Record a purchase or a sale — profit, stock and debts are counted for you.';

  @override
  String get monthEmpty => 'No records in this month';

  @override
  String get historySearchHint => 'Product, customer or note';

  @override
  String get filterType => 'Type';

  @override
  String get filterMonth => 'Month';

  @override
  String get filterAllTypes => 'All types';

  @override
  String get filterAllProducts => 'All products';

  @override
  String get filterAllTime => 'All time';

  @override
  String get filterNeedsReview => 'Needs checking';

  @override
  String get recordPayment => 'Payment';

  @override
  String recordOwedBy(String name) {
    return 'On credit: $name';
  }

  @override
  String get editSaleTitle => 'Edit sale';

  @override
  String get editPurchaseTitle => 'Edit purchase';

  @override
  String get actionDelete => 'Delete';

  @override
  String get changesSaved => 'Changes saved';

  @override
  String get undoFailed => 'Couldn\'t undo: the record has changed since.';

  @override
  String get errorSaleBelowReturned =>
      'Some pieces were returned: the quantity can\'t be lower than that.';

  @override
  String get errorSaleAfterLinked =>
      'This sale has payments or returns: its date can\'t be later than theirs.';

  @override
  String get recordLocked =>
      'This month is closed: its records can\'t be changed.';

  @override
  String recordDeleted(String what) {
    return 'Deleted: $what';
  }

  @override
  String recordDeletedWithLinked(String what) {
    return 'Deleted: $what (with its payments and returns)';
  }

  @override
  String get errorDeleteClosed =>
      'Can\'t delete: the record or one linked to it is in a closed month.';

  @override
  String get errorDeleteFailed => 'Couldn\'t delete. Try again.';

  @override
  String get categoryDelivery => 'Delivery';

  @override
  String get categoryPackaging => 'Packaging';

  @override
  String get categoryAds => 'Ads';

  @override
  String get categoryMarketplaceFee => 'Marketplace fee';

  @override
  String get categoryRent => 'Rent';

  @override
  String get categoryOther => 'Other';

  @override
  String monthOpenUntil(String date) {
    return 'Open until $date';
  }

  @override
  String get monthReopenedStatus => 'Open for changes';

  @override
  String get monthReopenedBanner =>
      'You opened this month for changes. Close it when you\'re done.';

  @override
  String get closeMonthAction => 'Close month';

  @override
  String reopenMonthClosesOther(String month) {
    return '$month will be closed again.';
  }

  @override
  String get archiveEmptyTitle => 'No past months yet';

  @override
  String get archiveEmptyBody => 'When a month ends, its numbers stay here.';
}
