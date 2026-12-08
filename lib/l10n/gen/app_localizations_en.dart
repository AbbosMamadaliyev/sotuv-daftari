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

  @override
  String get sectionExpenses => 'Expenses';

  @override
  String get sectionOwed => 'Owed to me';

  @override
  String get sectionSettings => 'Settings';

  @override
  String get settingsReminders => 'Debt reminders';

  @override
  String get settingsRemindersCaption =>
      'The day before a due date and on the day, around 9:00';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get remindersBlocked =>
      'Notifications for this app are off in the phone settings, so reminders won’t show.';

  @override
  String get remindersOpenPhoneSettings => 'Open settings';

  @override
  String get reminderChannelName => 'Debt reminders';

  @override
  String get reminderChannelDescription =>
      'Reminders about customers’ due dates';

  @override
  String reminderTitleTomorrow(String name) {
    return '$name: payment due tomorrow';
  }

  @override
  String reminderTitleToday(String name) {
    return '$name: payment due today';
  }

  @override
  String reminderBody(String amount) {
    return 'Owes $amount. Tap to see the debt.';
  }

  @override
  String get dueDateReminderCaption =>
      'Reminder the day before and on the day, around 9:00';

  @override
  String get dueDateRemindersOff => 'Reminders are off in Settings';

  @override
  String get dueDateRemindersBlocked =>
      'Notifications are off in the phone settings';

  @override
  String recordSaved(String what) {
    return 'Saved: $what';
  }

  @override
  String get fieldAmount => 'Amount';

  @override
  String get fieldAmountPaid => 'Amount paid';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldReason => 'Reason';

  @override
  String get errorAmountMissing => 'Enter the amount';

  @override
  String get quickAddAlso => 'Also record';

  @override
  String get otherExpense => 'Expense';

  @override
  String get otherPayment => 'Debt payment';

  @override
  String get otherReturn => 'Return';

  @override
  String get saleAlso => 'For this sale';

  @override
  String get saleReturnGoods => 'Return goods';

  @override
  String get saleRecordPayment => 'Record payment';

  @override
  String saleReturnedCount(String count) {
    return '$count returned';
  }

  @override
  String get expenseNewTitle => 'New expense';

  @override
  String get expenseEditTitle => 'Edit expense';

  @override
  String get expenseAddAction => 'Add expense';

  @override
  String get expenseCategoriesAction => 'Categories';

  @override
  String get expenseCategoriesTitle => 'Expense categories';

  @override
  String get expensesMonthTotal => 'Month total';

  @override
  String get expensesEmptyTitle => 'No expenses this month';

  @override
  String get expensesEmptyBody =>
      'Delivery, packaging, ads, rent — they lower the month’s net profit.';

  @override
  String get errorCategoryMissing => 'Choose a category';

  @override
  String get errorCategoryArchived =>
      'This category is in the archive. Choose another one.';

  @override
  String get errorLastActiveCategory =>
      'At least one category must stay active';

  @override
  String get categoryNewTitle => 'New category';

  @override
  String get categoryEditTitle => 'Edit category';

  @override
  String get categoryAddAction => 'Add category';

  @override
  String get owedEmptyTitle => 'Nobody owes you';

  @override
  String get owedEmptyBody =>
      'Sales on credit and their payments show up here.';

  @override
  String get owedCustomersHeader => 'Customers';

  @override
  String get statOverdue => 'Overdue';

  @override
  String get statOverpaid => 'Overpaid';

  @override
  String owedSince(String date) {
    return 'Owed since $date';
  }

  @override
  String get owedSinceToday => 'Owed since today';

  @override
  String owedPayBy(String date) {
    return 'Pay by: $date';
  }

  @override
  String owedOverdueSince(String date) {
    return 'Was due: $date';
  }

  @override
  String owedOverpaid(String amount) {
    return 'Overpaid $amount';
  }

  @override
  String owedOfTotal(String amount) {
    return 'of $amount';
  }

  @override
  String get overpaidHint => 'Paid more than the goods cost after a return';

  @override
  String get customerOwes => 'Owes';

  @override
  String get customerSalesHeader => 'Sales on credit';

  @override
  String get customerPaymentsHeader => 'Payments';

  @override
  String get customerPaidUpTitle => 'All paid';

  @override
  String get customerPaidUpBody =>
      'Nothing is owed now. Sales and payments stay in History.';

  @override
  String get recordPaymentAction => 'Record payment';

  @override
  String get customerPickerTitle => 'Who is paying?';

  @override
  String get customerSearchHint => 'Customer name';

  @override
  String paymentFromTitle(String name) {
    return 'Payment: $name';
  }

  @override
  String get paymentEditTitle => 'Edit payment';

  @override
  String get paymentStillOwed => 'Still owed';

  @override
  String get paymentOwedWithout => 'Owed without this payment';

  @override
  String get paymentDatePickerHint =>
      'Not before the sale; closed months can’t be picked';

  @override
  String errorPaymentTooLarge(String amount) {
    return 'More than is owed ($amount)';
  }

  @override
  String get errorPaymentTooLargeNow => 'The payment is more than is owed now';

  @override
  String get errorPaymentBeforeSale =>
      'A payment can’t be before the sale date';

  @override
  String get errorSaleNotOwed => 'This sale isn’t on credit';

  @override
  String get errorNothingOwedOnDate => 'Nothing was owed on this date';

  @override
  String get lumpSumHint => 'Goes to the oldest debts first';

  @override
  String lumpSumCapped(String amount) {
    return 'That’s more than is owed. $amount will be recorded.';
  }

  @override
  String get returnNewTitle => 'Return goods';

  @override
  String get returnEditTitle => 'Edit return';

  @override
  String returnQuantityLabel(String count) {
    return 'Pieces back (up to $count)';
  }

  @override
  String get returnValueLabel => 'Sold for';

  @override
  String returnReducesDebt(String name) {
    return 'Lowers the debt: $name';
  }

  @override
  String get returnDatePickerHint =>
      'Not before the sale; closed months can’t be picked';

  @override
  String get salePickerTitle => 'Which sale?';

  @override
  String get salePickerMore => 'Older sales: search by product or customer';

  @override
  String get errorNothingToReturn =>
      'All pieces of this sale are already returned';

  @override
  String errorReturnTooMany(String count) {
    return 'At most $count can come back';
  }

  @override
  String get errorReturnTooManyNow => 'More pieces than are left to return';

  @override
  String get errorReturnBeforeSale => 'A return can’t be before the sale date';

  @override
  String get errorReturnSaleChanged => 'A return can’t move to another sale';

  @override
  String get productCorrectStock => 'Correct stock';

  @override
  String get adjustmentNewTitle => 'Correct stock';

  @override
  String get adjustmentEditTitle => 'Edit stock correction';

  @override
  String inStockOn(String date, String count) {
    return 'In stock ($date): $count';
  }

  @override
  String get adjustmentCountedLabel => 'Pieces counted';

  @override
  String get adjustmentRemovedLabel => 'Pieces gone';

  @override
  String get adjustmentChangeLabel => 'Change';

  @override
  String get adjustmentNoChange => 'No change';

  @override
  String adjustmentLossValue(String amount) {
    return 'Loss of $amount at cost';
  }

  @override
  String adjustmentGainValue(String amount) {
    return 'Adds $amount at cost';
  }

  @override
  String adjustmentMoreThanStock(String count) {
    return 'Only $count in stock on this date. You can still save.';
  }

  @override
  String get adjustmentNoStock =>
      'Nothing in stock on this date. You can still save — the stock will go below zero.';

  @override
  String get adjustmentOpeningHint =>
      'This product was never bought, so it has no cost. For goods you already had, use Bought → Opening stock.';

  @override
  String get errorAdjustmentNoChange =>
      'That matches the stock — nothing to correct';

  @override
  String get sectionBackup => 'Backup';

  @override
  String get backupIntro =>
      'Your records are kept only on this phone. Save a backup file to Telegram, Google Drive or email: with it you can move to a new phone or bring everything back.';

  @override
  String get backupLastLabel => 'Last backup';

  @override
  String get backupNever => 'Never';

  @override
  String get backupSave => 'Save a backup';

  @override
  String get backupRestore => 'Restore from a file';

  @override
  String get backupShareTitle => 'Sotuv daftari backup';

  @override
  String get backupSaved => 'Backup saved';

  @override
  String get backupSaveFailed => 'Couldn\'t make the backup. Try again.';

  @override
  String get backupNotBackup =>
      'This file isn\'t a Sotuv daftari backup. Pick a file named “sotuv-daftari-backup-…”. Nothing was changed.';

  @override
  String get backupTooNew =>
      'This backup was made by a newer version of the app. Update the app and try again. Nothing was changed.';

  @override
  String get backupDamaged =>
      'This backup file is damaged and can\'t be restored. Nothing was changed.';

  @override
  String get backupRestoreFailed =>
      'Couldn\'t restore. Your data wasn\'t changed.';

  @override
  String get backupSafetyCopyFailed =>
      'Couldn\'t keep a copy of the current data, so nothing was restored. Free up some space on the phone and try again.';

  @override
  String get backupSafetyCopyRow => 'Data from before the last restore';

  @override
  String get backupSafetyCopyUnreadable => 'That copy can\'t be read.';

  @override
  String get restoreTitle => 'Restore this backup?';

  @override
  String get restorePutBackTitle => 'Put back the earlier data?';

  @override
  String get restoreSavedAt => 'Saved';

  @override
  String get restoreRecords => 'Records';

  @override
  String get restoreDates => 'Dates';

  @override
  String restoreDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get restoreCurrency => 'Currency';

  @override
  String get restoreReplaceWarning =>
      'The products and records on this phone will be replaced by this backup. A copy of them stays on the phone, so they can be put back.';

  @override
  String get restoreAction => 'Restore';

  @override
  String get restoredMessage => 'Backup restored';

  @override
  String get restoredPutBackMessage => 'Earlier data put back';

  @override
  String get backupNudgeNever =>
      'No backup yet: your records are only on this phone';

  @override
  String backupNudgeDays(int days) {
    return 'Last backup: $days days ago';
  }

  @override
  String get sectionExport => 'Export to Excel';

  @override
  String get exportIntro =>
      'A month\'s records as a table (CSV) for Excel or Google Sheets.';

  @override
  String exportRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return '$_temp0';
  }

  @override
  String get exportEmptyTitle => 'Nothing to export yet';

  @override
  String get exportEmptyBody => 'Months with records show up here.';

  @override
  String get exportFailed => 'Couldn\'t make the file. Try again.';

  @override
  String exportShareTitle(String month) {
    return 'Sotuv daftari — $month';
  }

  @override
  String csvTitle(String month, String currency) {
    return 'Sotuv daftari — $month ($currency)';
  }

  @override
  String get csvCostOfSold => 'Cost of goods sold';

  @override
  String get csvStockCorrections => 'Stock corrections';

  @override
  String get csvType => 'Type';

  @override
  String get csvCode => 'Code';

  @override
  String get csvPrice => 'Price';

  @override
  String get csvCost => 'Cost';

  @override
  String get csvCustomerOrSupplier => 'Customer / supplier';

  @override
  String get csvPayment => 'Payment';

  @override
  String get csvPaid => 'Paid';

  @override
  String get actionContinue => 'Continue';

  @override
  String get onboardingTagline =>
      'Write down what you buy and sell — profit, stock and debts are counted for you.';

  @override
  String get onboardingLanguageTitle => 'Choose a language';

  @override
  String get onboardingRestoreCaption => 'Moving from another phone?';

  @override
  String get onboardingRestore => 'Restore from a backup';

  @override
  String get onboardingCurrencyTitle => 'Which currency do you trade in?';

  @override
  String get onboardingCurrencyBody =>
      'Amounts are shown with its sign. You can change it later in Settings.';

  @override
  String get onboardingProductTitle => 'Add your first product';

  @override
  String get onboardingProductBody =>
      'You can skip this: a product can also be added right while recording a purchase or a sale.';

  @override
  String get onboardingProductName => 'Product name';

  @override
  String get onboardingOpeningHint =>
      'Already have goods on the shelf? Record them with + → Bought → More → “Opening stock”: they count in stock, not in the month’s “Bought”.';

  @override
  String get onboardingStart => 'Start';

  @override
  String get currencyUzs => 'Uzbek som';

  @override
  String get currencyUsd => 'US dollar';

  @override
  String get currencyEur => 'Euro';

  @override
  String get currencyRub => 'Russian ruble';

  @override
  String get currencyKzt => 'Kazakh tenge';

  @override
  String get currencyKgs => 'Kyrgyz som';

  @override
  String get currencyTjs => 'Tajik somoni';

  @override
  String get currencyTry => 'Turkish lira';

  @override
  String get settingsCurrency => 'Currency';

  @override
  String get settingsCurrencyWarning =>
      'Only the sign next to amounts changes. Amounts you already entered stay as they are — nothing is converted.';

  @override
  String get settingsAbout => 'About the app';

  @override
  String get settingsPrivacy => 'Privacy policy';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutOffline =>
      'Your records stay on this phone. No account, no internet, no ads.';

  @override
  String get aboutLicenses => 'Licenses';

  @override
  String get privacyIntro =>
      'Sotuv daftari works without an account and without the internet. This page explains what happens to your data.';

  @override
  String get privacyDataTitle => 'What the app keeps';

  @override
  String get privacyDataBody =>
      'The products, purchases, sales (with the customer names you type), expenses, debts and settings you enter. They are kept only on this phone, in the app’s own storage.';

  @override
  String get privacyNoCollectTitle => 'What the app doesn’t do';

  @override
  String get privacyNoCollectBody =>
      'It doesn’t send your data anywhere. It has no servers, ads, analytics or tracking, and it never asks for your name, phone number or location.';

  @override
  String get privacyBackupTitle => 'Backups';

  @override
  String get privacyBackupBody =>
      'A backup file is made only when you tap “Save a backup”, and it goes only where you send it (Telegram, Google Drive, email…). The phone’s own backup (iCloud or Google) may also include the app’s data, in your Apple or Google account.';

  @override
  String get privacyRemindersTitle => 'Reminders';

  @override
  String get privacyRemindersBody =>
      'Debt reminders are planned on this phone itself. Nothing leaves it.';

  @override
  String get privacyDeleteTitle => 'Deleting your data';

  @override
  String get privacyDeleteBody =>
      'Removing the app deletes its data from this phone. Backup files you saved stay where you put them — delete them there.';

  @override
  String get historyEmptyBody =>
      'Every purchase, sale, expense and payment shows up here, newest first.';
}
