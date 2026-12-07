import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
    Locale('uz'),
  ];

  /// App display name. Same in every language for now (spec §13 open #2).
  ///
  /// In en, this message translates to:
  /// **'Sotuv daftari'**
  String get appTitle;

  /// Shown instead of the app when the database can't be opened. The data file is never changed in this case.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open your data'**
  String get startupErrorTitle;

  /// The database file comes from a newer app version (e.g. a phone backup restored onto an older install).
  ///
  /// In en, this message translates to:
  /// **'Your data was saved by a newer version of the app. Update the app — your data is safe and was not changed.'**
  String get startupErrorTooNew;

  /// No description provided for @startupErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while opening your data. Nothing was changed. Restart the app; if this happens again, update it.'**
  String get startupErrorGeneric;

  /// Primary button of every entry sheet.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// Snackbar action that reverts the last save or delete. Not 'Qaytarish' — that word means a sale return (glossary).
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// Dismisses a dialog without doing anything.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// Screen-reader label of close buttons.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// Screen-reader label: clears a field or the picked product.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get actionClear;

  /// Screen-reader label of the centre + button in the bottom bar (opens quick add).
  ///
  /// In en, this message translates to:
  /// **'Add a record'**
  String get actionAddRecord;

  /// Snackbar after a record is saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedMessage;

  /// Screen-reader label of a loading indicator.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loadingLabel;

  /// Placeholder of search fields.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchHint;

  /// Bottom bar item.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// Bottom bar item.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get tabProducts;

  /// Bottom bar item: past months.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get tabArchive;

  /// Bottom bar item: History, Expenses, Owed, Export, Settings.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get tabMore;

  /// Record type / quick-add toggle: goods going out.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get recordSold;

  /// Record type / quick-add toggle: goods coming in.
  ///
  /// In en, this message translates to:
  /// **'Bought'**
  String get recordBought;

  /// Record type.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get recordExpense;

  /// Sales minus cost of sold items (minus losses). Hero number on Home.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get statProfit;

  /// Screen-reader word for a negative profit (shown with a down icon).
  ///
  /// In en, this message translates to:
  /// **'Loss'**
  String get statLoss;

  /// Month revenue.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get statSales;

  /// Month purchases (excluding opening stock).
  ///
  /// In en, this message translates to:
  /// **'Bought'**
  String get statBought;

  /// Month expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get statExpenses;

  /// Profit minus expenses.
  ///
  /// In en, this message translates to:
  /// **'Net profit'**
  String get statNetProfit;

  /// Quantity and value of goods in stock.
  ///
  /// In en, this message translates to:
  /// **'Stock left'**
  String get statStockLeft;

  /// Unpaid parts of owed sales (all time).
  ///
  /// In en, this message translates to:
  /// **'Owed to me'**
  String get statOwedToMe;

  /// A quantity of pieces; count is already formatted with grouping.
  ///
  /// In en, this message translates to:
  /// **'{count} pcs'**
  String piecesCount(String count);

  /// Shown under the picked product; count already includes the unit.
  ///
  /// In en, this message translates to:
  /// **'In stock: {count}'**
  String inStockCount(String count);

  /// Home banner: sales recorded while stock was too low.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 sale needs checking} other{{count} sales need checking}}'**
  String needsReviewBanner(int count);

  /// Small mark on a record or product that needs review.
  ///
  /// In en, this message translates to:
  /// **'Check this'**
  String get needsReviewMark;

  /// Badge on products at or below their low-stock level.
  ///
  /// In en, this message translates to:
  /// **'Running low'**
  String get lowStockMark;

  /// Shown on a locked past month (read-only).
  ///
  /// In en, this message translates to:
  /// **'Month closed'**
  String get monthClosed;

  /// Screen-reader label of the month switcher arrow.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get monthPrevious;

  /// Screen-reader label of the month switcher arrow.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get monthNext;

  /// Entry form field label.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get fieldProduct;

  /// Entry form field label.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get fieldQuantity;

  /// Entry form field label.
  ///
  /// In en, this message translates to:
  /// **'Price per piece'**
  String get fieldPrice;

  /// Entry form row label.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get fieldDate;

  /// Collapsed row with the optional fields of an entry form (different from the bottom bar 'More').
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get fieldMore;

  /// Quantity × price under the price field.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get fieldTotal;

  /// Date value when the date is today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dateToday;

  /// Screen-reader label of the quantity − button.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get quantityDecrease;

  /// Screen-reader label of the quantity + button.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get quantityIncrease;

  /// Inline error under a money field the app can't read.
  ///
  /// In en, this message translates to:
  /// **'Check the amount'**
  String get amountInvalid;

  /// Header of the recently used products chips.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get pickerRecent;

  /// Inline option in the product picker when the typed name doesn't exist.
  ///
  /// In en, this message translates to:
  /// **'Add “{name}” as a new product'**
  String pickerAddNew(String name);

  /// Inline option when the typed name belongs to an archived product.
  ///
  /// In en, this message translates to:
  /// **'Restore “{name}” from the archive'**
  String pickerRestore(String name);

  /// Product picker: no product matches the search.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get pickerNoResults;

  /// Empty state of the products list.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get emptyProductsTitle;

  /// Empty state body; the quick-add sheet can create a product inline.
  ///
  /// In en, this message translates to:
  /// **'Add your first product, or just record a purchase — the product is added right there.'**
  String get emptyProductsBody;

  /// Empty state button.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get emptyProductsAction;

  /// Confirmation before reopening a closed month; month is the capitalized month title ("Noyabr 2026"), so put it where a capital letter reads naturally.
  ///
  /// In en, this message translates to:
  /// **'Open {month} for changes?'**
  String reopenMonthTitle(String month);

  /// Body of the reopen-month confirmation.
  ///
  /// In en, this message translates to:
  /// **'Numbers of the months after it may change.'**
  String get reopenMonthBody;

  /// Confirm button of the reopen-month dialog.
  ///
  /// In en, this message translates to:
  /// **'Open month'**
  String get reopenMonthConfirm;

  /// Record date label for yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dateYesterday;

  /// A percent; value is already formatted ("33", "−5"). Russian puts a no-break space before %.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String percentValue(String value);

  /// Snackbar after saving a sale; count is the formatted quantity.
  ///
  /// In en, this message translates to:
  /// **'Sold: {name} × {count}'**
  String savedSale(String name, String count);

  /// Snackbar after saving a purchase; count is the formatted quantity.
  ///
  /// In en, this message translates to:
  /// **'Bought: {name} × {count}'**
  String savedPurchase(String name, String count);

  /// Undo of a save refused because the month locked in between.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t undo: that month is closed now. The record stays.'**
  String get undoFailedMonthClosed;

  /// Header hint of the record date picker.
  ///
  /// In en, this message translates to:
  /// **'Closed months can\'t be picked'**
  String get datePickerHint;

  /// Header hint of the due date picker.
  ///
  /// In en, this message translates to:
  /// **'When will the customer pay?'**
  String get dueDatePickerHint;

  /// Quick-add footer: saves and keeps the sheet open for the next record.
  ///
  /// In en, this message translates to:
  /// **'Add another'**
  String get actionAddAnother;

  /// Edit button tooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// Non-blocking warning when selling more than the stock; count is formatted pieces ("3 pcs").
  ///
  /// In en, this message translates to:
  /// **'Only {count} in stock. You can still save — the sale will be marked “Check this”.'**
  String oversellWarning(String count);

  /// Non-blocking warning when selling a product with no stock.
  ///
  /// In en, this message translates to:
  /// **'Not in stock. You can still save — the sale will be marked “Check this”.'**
  String get oversellNone;

  /// Switch: the customer pays later ("nasiya").
  ///
  /// In en, this message translates to:
  /// **'On credit'**
  String get fieldOwed;

  /// Caption under the on-credit switch.
  ///
  /// In en, this message translates to:
  /// **'The customer pays later'**
  String get fieldOwedCaption;

  /// Customer name field of an owed sale.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get fieldCustomer;

  /// Due date row of an owed sale.
  ///
  /// In en, this message translates to:
  /// **'Pay by'**
  String get fieldDueDate;

  /// Due date row value when none is set.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get dueDateNone;

  /// Removes the due date.
  ///
  /// In en, this message translates to:
  /// **'Remove the date'**
  String get dueDateRemove;

  /// Part of an owed sale paid right away.
  ///
  /// In en, this message translates to:
  /// **'Paid now'**
  String get fieldPaidNow;

  /// Sale channel field.
  ///
  /// In en, this message translates to:
  /// **'Where sold'**
  String get fieldChannel;

  /// Example values of the sale channel field.
  ///
  /// In en, this message translates to:
  /// **'Instagram, Telegram, shop…'**
  String get fieldChannelHint;

  /// Free-text note field.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get fieldNote;

  /// Switch on Bought: goods the user already had before starting.
  ///
  /// In en, this message translates to:
  /// **'Opening stock'**
  String get fieldOpeningStock;

  /// Caption under the opening-stock switch.
  ///
  /// In en, this message translates to:
  /// **'Goods you had before starting. Counted in stock, not in “Bought”.'**
  String get fieldOpeningStockCaption;

  /// Supplier field of a purchase.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get fieldSupplier;

  /// Product name field.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// Optional product code / SKU field.
  ///
  /// In en, this message translates to:
  /// **'Code (optional)'**
  String get fieldSku;

  /// Optional low-stock threshold field.
  ///
  /// In en, this message translates to:
  /// **'Warn when this many are left'**
  String get fieldMinStock;

  /// Hint of the low-stock threshold field.
  ///
  /// In en, this message translates to:
  /// **'e.g. 5'**
  String get fieldMinStockHint;

  /// Helper under the low-stock threshold field.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to never warn'**
  String get fieldMinStockHelp;

  /// Tooltip of the clear button on the picked product.
  ///
  /// In en, this message translates to:
  /// **'Change product'**
  String get pickerChange;

  /// Inline error: no product picked.
  ///
  /// In en, this message translates to:
  /// **'Choose a product'**
  String get errorPickProduct;

  /// Inline error: price empty.
  ///
  /// In en, this message translates to:
  /// **'Enter the price'**
  String get errorPriceMissing;

  /// Inline error: owed sale without a customer.
  ///
  /// In en, this message translates to:
  /// **'Enter the customer\'s name'**
  String get errorCustomerMissing;

  /// Inline error: due date before the sale date.
  ///
  /// In en, this message translates to:
  /// **'Can\'t be before the sale date'**
  String get errorDueBeforeSale;

  /// Inline error: paid now exceeds the sale total.
  ///
  /// In en, this message translates to:
  /// **'More than the total'**
  String get errorPaidNowTooLarge;

  /// A write refused because of the month lock.
  ///
  /// In en, this message translates to:
  /// **'This date is in a closed month. Choose another date.'**
  String get errorMonthClosed;

  /// A write refused because the date is in the future.
  ///
  /// In en, this message translates to:
  /// **'The date can\'t be in the future.'**
  String get errorFutureDate;

  /// A write refused because the product is archived.
  ///
  /// In en, this message translates to:
  /// **'This product is in the archive. Restore it first.'**
  String get errorProductArchived;

  /// A record or product was deleted meanwhile.
  ///
  /// In en, this message translates to:
  /// **'This no longer exists.'**
  String get errorNotFound;

  /// Product name is taken by an active product.
  ///
  /// In en, this message translates to:
  /// **'A product with this name already exists.'**
  String get errorNameTaken;

  /// Product name belongs to an archived product; a Restore button follows.
  ///
  /// In en, this message translates to:
  /// **'A product in the archive has this name.'**
  String get errorNameArchived;

  /// Inline error: empty name.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get errorNameEmpty;

  /// Inline error: not a whole number.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number'**
  String get errorWholeNumber;

  /// A write refused for another rule.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Check the fields and try again.'**
  String get errorSaveGeneric;

  /// The database could not write.
  ///
  /// In en, this message translates to:
  /// **'Storage error: nothing was saved. Try again.'**
  String get errorSaveFailed;

  /// Search hint on the products list.
  ///
  /// In en, this message translates to:
  /// **'Search products'**
  String get productsSearchHint;

  /// Products filter: not archived.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get filterActive;

  /// Products filter: archived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get filterArchived;

  /// Product row: average cost per piece (number only).
  ///
  /// In en, this message translates to:
  /// **'cost {amount}'**
  String productCostShort(String amount);

  /// Product row: last selling price (number only).
  ///
  /// In en, this message translates to:
  /// **'sells {amount}'**
  String productPriceShort(String amount);

  /// Product row: profit share of the selling price.
  ///
  /// In en, this message translates to:
  /// **'profit {percent}'**
  String productMarginShort(String percent);

  /// Title of the add-product sheet.
  ///
  /// In en, this message translates to:
  /// **'New product'**
  String get productNewTitle;

  /// Title of the edit-product sheet.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get productEditTitle;

  /// Snackbar after adding a product.
  ///
  /// In en, this message translates to:
  /// **'Added: {name}'**
  String productSavedMessage(String name);

  /// Button: archive a product with history.
  ///
  /// In en, this message translates to:
  /// **'Move to archive'**
  String get productArchive;

  /// Button: bring a product back from the archive.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get productRestore;

  /// Button: delete a product without history.
  ///
  /// In en, this message translates to:
  /// **'Delete product'**
  String get productDelete;

  /// Banner on an archived product.
  ///
  /// In en, this message translates to:
  /// **'This product is in the archive: it isn\'t offered when recording.'**
  String get productArchivedBanner;

  /// Snackbar after archiving.
  ///
  /// In en, this message translates to:
  /// **'Archived: {name}'**
  String productArchivedMessage(String name);

  /// Snackbar after restoring.
  ///
  /// In en, this message translates to:
  /// **'Restored: {name}'**
  String productRestoredMessage(String name);

  /// Snackbar after deleting.
  ///
  /// In en, this message translates to:
  /// **'Deleted: {name}'**
  String productDeletedMessage(String name);

  /// Product detail: pieces in stock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get statInStock;

  /// Product detail: value of the stock at cost.
  ///
  /// In en, this message translates to:
  /// **'Stock value'**
  String get statStockValue;

  /// Product detail: moving average cost per piece.
  ///
  /// In en, this message translates to:
  /// **'Average cost'**
  String get statAverageCost;

  /// Product detail: price of the last sale.
  ///
  /// In en, this message translates to:
  /// **'Last selling price'**
  String get statLastSalePrice;

  /// Product detail: last selling price minus average cost.
  ///
  /// In en, this message translates to:
  /// **'Profit per piece'**
  String get statProfitPerPiece;

  /// Product detail: the low-stock threshold; count is formatted pieces.
  ///
  /// In en, this message translates to:
  /// **'Warn at {count}'**
  String lowStockAt(String count);

  /// Product detail: list of its records.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get sectionHistory;

  /// Product detail: empty history.
  ///
  /// In en, this message translates to:
  /// **'No records yet'**
  String get historyEmpty;

  /// History row: a return.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get historyReturn;

  /// History row: a stock adjustment.
  ///
  /// In en, this message translates to:
  /// **'Stock correction'**
  String get historyAdjustment;

  /// Adjustment reason.
  ///
  /// In en, this message translates to:
  /// **'recount'**
  String get reasonCountCorrection;

  /// Adjustment reason.
  ///
  /// In en, this message translates to:
  /// **'damaged'**
  String get reasonDamaged;

  /// Adjustment reason.
  ///
  /// In en, this message translates to:
  /// **'lost'**
  String get reasonLost;

  /// Adjustment reason.
  ///
  /// In en, this message translates to:
  /// **'gift'**
  String get reasonGift;

  /// Adjustment reason.
  ///
  /// In en, this message translates to:
  /// **'other'**
  String get reasonOther;

  /// Under the hero Profit on Home: why profit is not sales − purchases (spec §4.3).
  ///
  /// In en, this message translates to:
  /// **'Sales minus the cost of the goods sold'**
  String get homeProfitCaption;

  /// Under the hero Profit when the month has stock corrections; amount is signed (losses negative).
  ///
  /// In en, this message translates to:
  /// **'Sales − cost of goods sold, with stock corrections: {amount}'**
  String homeProfitCaptionCorrections(String amount);

  /// Detail under Sales: revenue given back by returns this month (already subtracted).
  ///
  /// In en, this message translates to:
  /// **'Returns: {amount}'**
  String statSalesReturns(String amount);

  /// List header on the dashboard of a past month.
  ///
  /// In en, this message translates to:
  /// **'Records of the month'**
  String get sectionMonthRecords;

  /// Link from the dashboard list to History.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get actionSeeAll;

  /// Home, under 'Today', when today has no records.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded today yet'**
  String get todayEmpty;

  /// Home when there are no records at all.
  ///
  /// In en, this message translates to:
  /// **'Your notebook is empty'**
  String get homeEmptyTitle;

  /// Home empty state body.
  ///
  /// In en, this message translates to:
  /// **'Record a purchase or a sale — profit, stock and debts are counted for you.'**
  String get homeEmptyBody;

  /// Dashboard of a past month without records.
  ///
  /// In en, this message translates to:
  /// **'No records in this month'**
  String get monthEmpty;

  /// Search field hint in History.
  ///
  /// In en, this message translates to:
  /// **'Product, customer or note'**
  String get historySearchHint;

  /// History filter: record type (sheet title).
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get filterType;

  /// History filter: month (sheet title).
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get filterMonth;

  /// History filter chip / option: no type filter.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get filterAllTypes;

  /// History filter chip / option: no product filter.
  ///
  /// In en, this message translates to:
  /// **'All products'**
  String get filterAllProducts;

  /// History filter chip / option: no month filter.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get filterAllTime;

  /// History filter: only sales marked 'Check this'.
  ///
  /// In en, this message translates to:
  /// **'Needs checking'**
  String get filterNeedsReview;

  /// Record type: a payment towards an owed sale.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get recordPayment;

  /// Detail of an owed sale in lists; name is the customer.
  ///
  /// In en, this message translates to:
  /// **'On credit: {name}'**
  String recordOwedBy(String name);

  /// Title of the sheet that edits a sale.
  ///
  /// In en, this message translates to:
  /// **'Edit sale'**
  String get editSaleTitle;

  /// Title of the sheet that edits a purchase.
  ///
  /// In en, this message translates to:
  /// **'Edit purchase'**
  String get editPurchaseTitle;

  /// Deletes a record (Undo follows).
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// Snackbar after editing a record (with Undo).
  ///
  /// In en, this message translates to:
  /// **'Changes saved'**
  String get changesSaved;

  /// Undo of an edit was refused; nothing was written.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t undo: the record has changed since.'**
  String get undoFailed;

  /// Editing a sale below its returned quantity.
  ///
  /// In en, this message translates to:
  /// **'Some pieces were returned: the quantity can\'t be lower than that.'**
  String get errorSaleBelowReturned;

  /// Moving a sale's date after its returns or payments.
  ///
  /// In en, this message translates to:
  /// **'This sale has payments or returns: its date can\'t be later than theirs.'**
  String get errorSaleAfterLinked;

  /// Tapping a record of a closed month.
  ///
  /// In en, this message translates to:
  /// **'This month is closed: its records can\'t be changed.'**
  String get recordLocked;

  /// Snackbar after deleting a record (with Undo); what is e.g. 'Cup × 2'.
  ///
  /// In en, this message translates to:
  /// **'Deleted: {what}'**
  String recordDeleted(String what);

  /// Snackbar after deleting a sale that had payments or returns.
  ///
  /// In en, this message translates to:
  /// **'Deleted: {what} (with its payments and returns)'**
  String recordDeletedWithLinked(String what);

  /// A delete was refused by the month lock.
  ///
  /// In en, this message translates to:
  /// **'Can\'t delete: the record or one linked to it is in a closed month.'**
  String get errorDeleteClosed;

  /// A delete failed for a reason other than a rule; nothing changed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete. Try again.'**
  String get errorDeleteFailed;

  /// Default expense category.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get categoryDelivery;

  /// Default expense category.
  ///
  /// In en, this message translates to:
  /// **'Packaging'**
  String get categoryPackaging;

  /// Default expense category.
  ///
  /// In en, this message translates to:
  /// **'Ads'**
  String get categoryAds;

  /// Default expense category.
  ///
  /// In en, this message translates to:
  /// **'Marketplace fee'**
  String get categoryMarketplaceFee;

  /// Default expense category.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get categoryRent;

  /// Default expense category.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// Status of a past month still in its grace days (late entries allowed); date is a day like "5 dekabr" (uz) / "5 декабря" (ru).
  ///
  /// In en, this message translates to:
  /// **'Open until {date}'**
  String monthOpenUntil(String date);

  /// Status of a past month the user reopened.
  ///
  /// In en, this message translates to:
  /// **'Open for changes'**
  String get monthReopenedStatus;

  /// Banner on the dashboard of a reopened month.
  ///
  /// In en, this message translates to:
  /// **'You opened this month for changes. Close it when you\'re done.'**
  String get monthReopenedBanner;

  /// Banner action: lock the reopened month again.
  ///
  /// In en, this message translates to:
  /// **'Close month'**
  String get closeMonthAction;

  /// Added to the reopen confirmation when another month is open; month is the capitalized month title.
  ///
  /// In en, this message translates to:
  /// **'{month} will be closed again.'**
  String reopenMonthClosesOther(String month);

  /// Archive tab without past months.
  ///
  /// In en, this message translates to:
  /// **'No past months yet'**
  String get archiveEmptyTitle;

  /// Archive tab without past months.
  ///
  /// In en, this message translates to:
  /// **'When a month ends, its numbers stay here.'**
  String get archiveEmptyBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
    case 'uz':
      return AppLocalizationsUz();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
