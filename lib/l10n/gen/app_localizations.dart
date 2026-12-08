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

  /// More tab row and screen title.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get sectionExpenses;

  /// More tab row and the Owed screen title.
  ///
  /// In en, this message translates to:
  /// **'Owed to me'**
  String get sectionOwed;

  /// More tab row and screen title.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get sectionSettings;

  /// Settings switch.
  ///
  /// In en, this message translates to:
  /// **'Debt reminders'**
  String get settingsReminders;

  /// Caption of the reminders switch (09:00 local; Android may deliver a little later, hence "around").
  ///
  /// In en, this message translates to:
  /// **'The day before a due date and on the day, around 9:00'**
  String get settingsRemindersCaption;

  /// Settings row and the language sheet's title. The options are each language's own name (Oʻzbekcha, Русский), not translated.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// Settings banner when the phone denies notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications for this app are off in the phone settings, so reminders won’t show.'**
  String get remindersBlocked;

  /// Banner action: opens the phone settings of the app.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get remindersOpenPhoneSettings;

  /// Android notification channel name.
  ///
  /// In en, this message translates to:
  /// **'Debt reminders'**
  String get reminderChannelName;

  /// Android notification channel description.
  ///
  /// In en, this message translates to:
  /// **'Reminders about customers’ due dates'**
  String get reminderChannelDescription;

  /// Notification title the day before; name is the customer.
  ///
  /// In en, this message translates to:
  /// **'{name}: payment due tomorrow'**
  String reminderTitleTomorrow(String name);

  /// Notification title on the due date; name is the customer.
  ///
  /// In en, this message translates to:
  /// **'{name}: payment due today'**
  String reminderTitleToday(String name);

  /// Notification body; amount is formatted money.
  ///
  /// In en, this message translates to:
  /// **'Owes {amount}. Tap to see the debt.'**
  String reminderBody(String amount);

  /// Under a set due date in the sale form.
  ///
  /// In en, this message translates to:
  /// **'Reminder the day before and on the day, around 9:00'**
  String get dueDateReminderCaption;

  /// Under a set due date when reminders are switched off.
  ///
  /// In en, this message translates to:
  /// **'Reminders are off in Settings'**
  String get dueDateRemindersOff;

  /// Under a set due date when the phone denies notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off in the phone settings'**
  String get dueDateRemindersBlocked;

  /// Snackbar after adding an expense, payment, return or stock correction (with Undo).
  ///
  /// In en, this message translates to:
  /// **'Saved: {what}'**
  String recordSaved(String what);

  /// Money field of an expense.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get fieldAmount;

  /// Money field of a debt payment.
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get fieldAmountPaid;

  /// Expense category chips label.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fieldCategory;

  /// Stock correction reason chips label.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get fieldReason;

  /// Form error: empty amount.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount'**
  String get errorAmountMissing;

  /// Quick add: label over links to an expense, debt payment or return.
  ///
  /// In en, this message translates to:
  /// **'Also record'**
  String get quickAddAlso;

  /// Quick add link chip.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get otherExpense;

  /// Quick add link chip.
  ///
  /// In en, this message translates to:
  /// **'Debt payment'**
  String get otherPayment;

  /// Quick add link chip.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get otherReturn;

  /// Edit-sale form: label over the return / payment links.
  ///
  /// In en, this message translates to:
  /// **'For this sale'**
  String get saleAlso;

  /// Edit-sale link chip.
  ///
  /// In en, this message translates to:
  /// **'Return goods'**
  String get saleReturnGoods;

  /// Edit-sale link chip.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get saleRecordPayment;

  /// Detail in a sale row; count is formatted pieces.
  ///
  /// In en, this message translates to:
  /// **'{count} returned'**
  String saleReturnedCount(String count);

  /// Sheet title.
  ///
  /// In en, this message translates to:
  /// **'New expense'**
  String get expenseNewTitle;

  /// Sheet title.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get expenseEditTitle;

  /// Button / tooltip.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get expenseAddAction;

  /// Expenses header action.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get expenseCategoriesAction;

  /// Screen title.
  ///
  /// In en, this message translates to:
  /// **'Expense categories'**
  String get expenseCategoriesTitle;

  /// Stat on the Expenses screen.
  ///
  /// In en, this message translates to:
  /// **'Month total'**
  String get expensesMonthTotal;

  /// Empty state.
  ///
  /// In en, this message translates to:
  /// **'No expenses this month'**
  String get expensesEmptyTitle;

  /// Empty state.
  ///
  /// In en, this message translates to:
  /// **'Delivery, packaging, ads, rent — they lower the month’s net profit.'**
  String get expensesEmptyBody;

  /// Expense form error.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get errorCategoryMissing;

  /// Write refused: archived category.
  ///
  /// In en, this message translates to:
  /// **'This category is in the archive. Choose another one.'**
  String get errorCategoryArchived;

  /// Archiving the last active category is refused.
  ///
  /// In en, this message translates to:
  /// **'At least one category must stay active'**
  String get errorLastActiveCategory;

  /// Sheet title.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get categoryNewTitle;

  /// Sheet title.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get categoryEditTitle;

  /// Tooltip.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get categoryAddAction;

  /// Owed empty state.
  ///
  /// In en, this message translates to:
  /// **'Nobody owes you'**
  String get owedEmptyTitle;

  /// Owed empty state.
  ///
  /// In en, this message translates to:
  /// **'Sales on credit and their payments show up here.'**
  String get owedEmptyBody;

  /// List header on Owed.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get owedCustomersHeader;

  /// Stat: overdue total.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get statOverdue;

  /// Stat: overpaid by the customer.
  ///
  /// In en, this message translates to:
  /// **'Overpaid'**
  String get statOverpaid;

  /// Customer row detail; date is "3 December" ("3 December 2025" in another year; uz appends the suffix directly). Today has its own text.
  ///
  /// In en, this message translates to:
  /// **'Owed since {date}'**
  String owedSince(String date);

  /// Customer row detail when the oldest unpaid sale is from today.
  ///
  /// In en, this message translates to:
  /// **'Owed since today'**
  String get owedSinceToday;

  /// Debt row detail: the due date.
  ///
  /// In en, this message translates to:
  /// **'Pay by: {date}'**
  String owedPayBy(String date);

  /// Overdue warning; date is the missed due date.
  ///
  /// In en, this message translates to:
  /// **'Was due: {date}'**
  String owedOverdueSince(String date);

  /// Row detail: paid more than the sale after a return.
  ///
  /// In en, this message translates to:
  /// **'Overpaid {amount}'**
  String owedOverpaid(String amount);

  /// Under the outstanding amount of one sale; amount is the sale total after returns.
  ///
  /// In en, this message translates to:
  /// **'of {amount}'**
  String owedOfTotal(String amount);

  /// Explains an overpaid amount.
  ///
  /// In en, this message translates to:
  /// **'Paid more than the goods cost after a return'**
  String get overpaidHint;

  /// Stat / line: what the customer owes now.
  ///
  /// In en, this message translates to:
  /// **'Owes'**
  String get customerOwes;

  /// List header.
  ///
  /// In en, this message translates to:
  /// **'Sales on credit'**
  String get customerSalesHeader;

  /// List header.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get customerPaymentsHeader;

  /// Customer page when nothing is owed.
  ///
  /// In en, this message translates to:
  /// **'All paid'**
  String get customerPaidUpTitle;

  /// Customer page when nothing is owed.
  ///
  /// In en, this message translates to:
  /// **'Nothing is owed now. Sales and payments stay in History.'**
  String get customerPaidUpBody;

  /// Customer page button.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get recordPaymentAction;

  /// Customer picker sheet title.
  ///
  /// In en, this message translates to:
  /// **'Who is paying?'**
  String get customerPickerTitle;

  /// Customer picker search hint.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get customerSearchHint;

  /// Payment sheet title; name is the customer.
  ///
  /// In en, this message translates to:
  /// **'Payment: {name}'**
  String paymentFromTitle(String name);

  /// Sheet title.
  ///
  /// In en, this message translates to:
  /// **'Edit payment'**
  String get paymentEditTitle;

  /// Payment sheet line.
  ///
  /// In en, this message translates to:
  /// **'Still owed'**
  String get paymentStillOwed;

  /// Payment sheet line when editing.
  ///
  /// In en, this message translates to:
  /// **'Owed without this payment'**
  String get paymentOwedWithout;

  /// Date picker hint.
  ///
  /// In en, this message translates to:
  /// **'Not before the sale; closed months can’t be picked'**
  String get paymentDatePickerHint;

  /// Payment form error; amount is what is owed.
  ///
  /// In en, this message translates to:
  /// **'More than is owed ({amount})'**
  String errorPaymentTooLarge(String amount);

  /// Write refused: payment too large.
  ///
  /// In en, this message translates to:
  /// **'The payment is more than is owed now'**
  String get errorPaymentTooLargeNow;

  /// Write refused.
  ///
  /// In en, this message translates to:
  /// **'A payment can’t be before the sale date'**
  String get errorPaymentBeforeSale;

  /// Write refused.
  ///
  /// In en, this message translates to:
  /// **'This sale isn’t on credit'**
  String get errorSaleNotOwed;

  /// Lump-sum payment error.
  ///
  /// In en, this message translates to:
  /// **'Nothing was owed on this date'**
  String get errorNothingOwedOnDate;

  /// Lump-sum payment hint.
  ///
  /// In en, this message translates to:
  /// **'Goes to the oldest debts first'**
  String get lumpSumHint;

  /// Lump-sum warning; amount is what is owed.
  ///
  /// In en, this message translates to:
  /// **'That’s more than is owed. {amount} will be recorded.'**
  String lumpSumCapped(String amount);

  /// Sheet title.
  ///
  /// In en, this message translates to:
  /// **'Return goods'**
  String get returnNewTitle;

  /// Sheet title.
  ///
  /// In en, this message translates to:
  /// **'Edit return'**
  String get returnEditTitle;

  /// Stepper label; count is formatted pieces left to return.
  ///
  /// In en, this message translates to:
  /// **'Pieces back (up to {count})'**
  String returnQuantityLabel(String count);

  /// The money the returned pieces were sold for.
  ///
  /// In en, this message translates to:
  /// **'Sold for'**
  String get returnValueLabel;

  /// Detail when the sale was on credit; name is the customer.
  ///
  /// In en, this message translates to:
  /// **'Lowers the debt: {name}'**
  String returnReducesDebt(String name);

  /// Date picker hint.
  ///
  /// In en, this message translates to:
  /// **'Not before the sale; closed months can’t be picked'**
  String get returnDatePickerHint;

  /// Sale picker title.
  ///
  /// In en, this message translates to:
  /// **'Which sale?'**
  String get salePickerTitle;

  /// Under the first 50 sales.
  ///
  /// In en, this message translates to:
  /// **'Older sales: search by product or customer'**
  String get salePickerMore;

  /// Return form.
  ///
  /// In en, this message translates to:
  /// **'All pieces of this sale are already returned'**
  String get errorNothingToReturn;

  /// Return form error; count is formatted pieces.
  ///
  /// In en, this message translates to:
  /// **'At most {count} can come back'**
  String errorReturnTooMany(String count);

  /// Write refused.
  ///
  /// In en, this message translates to:
  /// **'More pieces than are left to return'**
  String get errorReturnTooManyNow;

  /// Write refused.
  ///
  /// In en, this message translates to:
  /// **'A return can’t be before the sale date'**
  String get errorReturnBeforeSale;

  /// Write refused.
  ///
  /// In en, this message translates to:
  /// **'A return can’t move to another sale'**
  String get errorReturnSaleChanged;

  /// Product page button.
  ///
  /// In en, this message translates to:
  /// **'Correct stock'**
  String get productCorrectStock;

  /// Sheet title.
  ///
  /// In en, this message translates to:
  /// **'Correct stock'**
  String get adjustmentNewTitle;

  /// Sheet title.
  ///
  /// In en, this message translates to:
  /// **'Edit stock correction'**
  String get adjustmentEditTitle;

  /// Stock on a past date; count is formatted pieces.
  ///
  /// In en, this message translates to:
  /// **'In stock ({date}): {count}'**
  String inStockOn(String date, String count);

  /// Recount stepper label.
  ///
  /// In en, this message translates to:
  /// **'Pieces counted'**
  String get adjustmentCountedLabel;

  /// Write-off stepper label.
  ///
  /// In en, this message translates to:
  /// **'Pieces gone'**
  String get adjustmentRemovedLabel;

  /// Line label.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get adjustmentChangeLabel;

  /// Line value.
  ///
  /// In en, this message translates to:
  /// **'No change'**
  String get adjustmentNoChange;

  /// Detail; amount is formatted money.
  ///
  /// In en, this message translates to:
  /// **'Loss of {amount} at cost'**
  String adjustmentLossValue(String amount);

  /// Detail; amount is formatted money.
  ///
  /// In en, this message translates to:
  /// **'Adds {amount} at cost'**
  String adjustmentGainValue(String amount);

  /// Non-blocking warning; count is formatted pieces.
  ///
  /// In en, this message translates to:
  /// **'Only {count} in stock on this date. You can still save.'**
  String adjustmentMoreThanStock(String count);

  /// Non-blocking warning.
  ///
  /// In en, this message translates to:
  /// **'Nothing in stock on this date. You can still save — the stock will go below zero.'**
  String get adjustmentNoStock;

  /// Hint when the product has no cost.
  ///
  /// In en, this message translates to:
  /// **'This product was never bought, so it has no cost. For goods you already had, use Bought → Opening stock.'**
  String get adjustmentOpeningHint;

  /// Adjustment form error.
  ///
  /// In en, this message translates to:
  /// **'That matches the stock — nothing to correct'**
  String get errorAdjustmentNoChange;

  /// Settings row and screen title: backup and restore.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get sectionBackup;

  /// Backup screen intro.
  ///
  /// In en, this message translates to:
  /// **'Your records are kept only on this phone. Save a backup file to Telegram, Google Drive or email: with it you can move to a new phone or bring everything back.'**
  String get backupIntro;

  /// Row label; the value is a date or "Never".
  ///
  /// In en, this message translates to:
  /// **'Last backup'**
  String get backupLastLabel;

  /// Value of "Last backup" before the first backup.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get backupNever;

  /// Button: builds the backup file and opens the share sheet.
  ///
  /// In en, this message translates to:
  /// **'Save a backup'**
  String get backupSave;

  /// Button: pick a backup file to restore.
  ///
  /// In en, this message translates to:
  /// **'Restore from a file'**
  String get backupRestore;

  /// Title of the share sheet / e-mail subject for the backup file.
  ///
  /// In en, this message translates to:
  /// **'Sotuv daftari backup'**
  String get backupShareTitle;

  /// Snackbar after the backup file was shared.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get backupSaved;

  /// Export failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t make the backup. Try again.'**
  String get backupSaveFailed;

  /// Restore: the picked file is not a backup.
  ///
  /// In en, this message translates to:
  /// **'This file isn\'t a Sotuv daftari backup. Pick a file named “sotuv-daftari-backup-…”. Nothing was changed.'**
  String get backupNotBackup;

  /// Restore: the file comes from a newer app version.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of the app. Update the app and try again. Nothing was changed.'**
  String get backupTooNew;

  /// Restore: the backup file is broken or was edited.
  ///
  /// In en, this message translates to:
  /// **'This backup file is damaged and can\'t be restored. Nothing was changed.'**
  String get backupDamaged;

  /// Restore: the database refused; everything was rolled back.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t restore. Your data wasn\'t changed.'**
  String get backupRestoreFailed;

  /// Restore: the safety copy could not be written.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t keep a copy of the current data, so nothing was restored. Free up some space on the phone and try again.'**
  String get backupSafetyCopyFailed;

  /// Row on the Backup screen: opens the copy kept before the last restore; the value is when it was made.
  ///
  /// In en, this message translates to:
  /// **'Data from before the last restore'**
  String get backupSafetyCopyRow;

  /// The safety copy is missing or broken.
  ///
  /// In en, this message translates to:
  /// **'That copy can\'t be read.'**
  String get backupSafetyCopyUnreadable;

  /// Restore preview sheet title.
  ///
  /// In en, this message translates to:
  /// **'Restore this backup?'**
  String get restoreTitle;

  /// Preview title for the copy kept before the last restore.
  ///
  /// In en, this message translates to:
  /// **'Put back the earlier data?'**
  String get restorePutBackTitle;

  /// Preview row: when the file was made.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get restoreSavedAt;

  /// Preview row: number of records.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get restoreRecords;

  /// Preview row: first and last record date.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get restoreDates;

  /// Preview value: a date range.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String restoreDateRange(String from, String to);

  /// Preview row: the backup currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get restoreCurrency;

  /// Preview warning when the phone already has data.
  ///
  /// In en, this message translates to:
  /// **'The products and records on this phone will be replaced by this backup. A copy of them stays on the phone, so they can be put back.'**
  String get restoreReplaceWarning;

  /// Destructive button of the restore preview.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreAction;

  /// Snackbar after a restore (with Undo when a safety copy exists).
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get restoredMessage;

  /// Snackbar after the safety copy was restored.
  ///
  /// In en, this message translates to:
  /// **'Earlier data put back'**
  String get restoredPutBackMessage;

  /// Home banner 30 days after the first record when no backup was ever made.
  ///
  /// In en, this message translates to:
  /// **'No backup yet: your records are only on this phone'**
  String get backupNudgeNever;

  /// Home banner when the last backup is 30+ days old and records changed since.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {days} days ago'**
  String backupNudgeDays(int days);

  /// More row and screen title: month CSV export.
  ///
  /// In en, this message translates to:
  /// **'Export to Excel'**
  String get sectionExport;

  /// Export screen intro.
  ///
  /// In en, this message translates to:
  /// **'A month\'s records as a table (CSV) for Excel or Google Sheets.'**
  String get exportIntro;

  /// Export row value: records in the month.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 record} other{{count} records}}'**
  String exportRecordCount(int count);

  /// Export screen without records.
  ///
  /// In en, this message translates to:
  /// **'Nothing to export yet'**
  String get exportEmptyTitle;

  /// Export screen without records.
  ///
  /// In en, this message translates to:
  /// **'Months with records show up here.'**
  String get exportEmptyBody;

  /// CSV export failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t make the file. Try again.'**
  String get exportFailed;

  /// Share sheet title of a month CSV.
  ///
  /// In en, this message translates to:
  /// **'Sotuv daftari — {month}'**
  String exportShareTitle(String month);

  /// First line of the month CSV; currency is the symbol.
  ///
  /// In en, this message translates to:
  /// **'Sotuv daftari — {month} ({currency})'**
  String csvTitle(String month, String currency);

  /// CSV summary line.
  ///
  /// In en, this message translates to:
  /// **'Cost of goods sold'**
  String get csvCostOfSold;

  /// CSV summary line: value change from stock corrections.
  ///
  /// In en, this message translates to:
  /// **'Stock corrections'**
  String get csvStockCorrections;

  /// CSV column.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get csvType;

  /// CSV column: product code (SKU).
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get csvCode;

  /// CSV column: price per piece.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get csvPrice;

  /// CSV column: cost of the goods sold.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get csvCost;

  /// CSV column.
  ///
  /// In en, this message translates to:
  /// **'Customer / supplier'**
  String get csvCustomerOrSupplier;

  /// CSV column: paid or on credit.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get csvPayment;

  /// CSV value of the payment column.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get csvPaid;

  /// Button: next first-launch step.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// First launch, under the app name.
  ///
  /// In en, this message translates to:
  /// **'Write down what you buy and sell — profit, stock and debts are counted for you.'**
  String get onboardingTagline;

  /// First launch: heading above the language options.
  ///
  /// In en, this message translates to:
  /// **'Choose a language'**
  String get onboardingLanguageTitle;

  /// First launch: line above the restore button.
  ///
  /// In en, this message translates to:
  /// **'Moving from another phone?'**
  String get onboardingRestoreCaption;

  /// First launch: restore a backup file (a new phone).
  ///
  /// In en, this message translates to:
  /// **'Restore from a backup'**
  String get onboardingRestore;

  /// First launch: currency step heading.
  ///
  /// In en, this message translates to:
  /// **'Which currency do you trade in?'**
  String get onboardingCurrencyTitle;

  /// First launch: currency step text.
  ///
  /// In en, this message translates to:
  /// **'Amounts are shown with its sign. You can change it later in Settings.'**
  String get onboardingCurrencyBody;

  /// First launch: last step heading.
  ///
  /// In en, this message translates to:
  /// **'Add your first product'**
  String get onboardingProductTitle;

  /// First launch: the product is optional.
  ///
  /// In en, this message translates to:
  /// **'You can skip this: a product can also be added right while recording a purchase or a sale.'**
  String get onboardingProductBody;

  /// First launch: the product name field.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get onboardingProductName;

  /// First launch hint; must match the quick-add labels (Bought, More, Opening stock).
  ///
  /// In en, this message translates to:
  /// **'Already have goods on the shelf? Record them with + → Bought → More → “Opening stock”: they count in stock, not in the month’s “Bought”.'**
  String get onboardingOpeningHint;

  /// First launch: finishes set-up (saves the product when a name is typed).
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get onboardingStart;

  /// Currency name.
  ///
  /// In en, this message translates to:
  /// **'Uzbek som'**
  String get currencyUzs;

  /// Currency name.
  ///
  /// In en, this message translates to:
  /// **'US dollar'**
  String get currencyUsd;

  /// Currency name.
  ///
  /// In en, this message translates to:
  /// **'Euro'**
  String get currencyEur;

  /// Currency name.
  ///
  /// In en, this message translates to:
  /// **'Russian ruble'**
  String get currencyRub;

  /// Currency name.
  ///
  /// In en, this message translates to:
  /// **'Kazakh tenge'**
  String get currencyKzt;

  /// Currency name.
  ///
  /// In en, this message translates to:
  /// **'Kyrgyz som'**
  String get currencyKgs;

  /// Currency name.
  ///
  /// In en, this message translates to:
  /// **'Tajik somoni'**
  String get currencyTjs;

  /// Currency name.
  ///
  /// In en, this message translates to:
  /// **'Turkish lira'**
  String get currencyTry;

  /// Settings row and the currency sheet's title.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get settingsCurrency;

  /// Currency sheet warning (spec §9).
  ///
  /// In en, this message translates to:
  /// **'Only the sign next to amounts changes. Amounts you already entered stay as they are — nothing is converted.'**
  String get settingsCurrencyWarning;

  /// Settings row and screen title.
  ///
  /// In en, this message translates to:
  /// **'About the app'**
  String get settingsAbout;

  /// Settings row and screen title.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacy;

  /// About: the app version.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// About: how the app works.
  ///
  /// In en, this message translates to:
  /// **'Your records stay on this phone. No account, no internet, no ads.'**
  String get aboutOffline;

  /// About: opens the open-source licenses page.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get aboutLicenses;

  /// Privacy policy: first paragraph.
  ///
  /// In en, this message translates to:
  /// **'Sotuv daftari works without an account and without the internet. This page explains what happens to your data.'**
  String get privacyIntro;

  /// Privacy policy heading.
  ///
  /// In en, this message translates to:
  /// **'What the app keeps'**
  String get privacyDataTitle;

  /// Privacy policy paragraph.
  ///
  /// In en, this message translates to:
  /// **'The products, purchases, sales (with the customer names you type), expenses, debts and settings you enter. They are kept only on this phone, in the app’s own storage.'**
  String get privacyDataBody;

  /// Privacy policy heading.
  ///
  /// In en, this message translates to:
  /// **'What the app doesn’t do'**
  String get privacyNoCollectTitle;

  /// Privacy policy paragraph.
  ///
  /// In en, this message translates to:
  /// **'It doesn’t send your data anywhere. It has no servers, ads, analytics or tracking, and it never asks for your name, phone number or location.'**
  String get privacyNoCollectBody;

  /// Privacy policy heading.
  ///
  /// In en, this message translates to:
  /// **'Backups'**
  String get privacyBackupTitle;

  /// Privacy policy paragraph; quotes the backup button label.
  ///
  /// In en, this message translates to:
  /// **'A backup file is made only when you tap “Save a backup”, and it goes only where you send it (Telegram, Google Drive, email…). The phone’s own backup (iCloud or Google) may also include the app’s data, in your Apple or Google account.'**
  String get privacyBackupBody;

  /// Privacy policy heading.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get privacyRemindersTitle;

  /// Privacy policy paragraph.
  ///
  /// In en, this message translates to:
  /// **'Debt reminders are planned on this phone itself. Nothing leaves it.'**
  String get privacyRemindersBody;

  /// Privacy policy heading.
  ///
  /// In en, this message translates to:
  /// **'Deleting your data'**
  String get privacyDeleteTitle;

  /// Privacy policy paragraph.
  ///
  /// In en, this message translates to:
  /// **'Removing the app deletes its data from this phone. Backup files you saved stay where you put them — delete them there.'**
  String get privacyDeleteBody;

  /// History screen empty state body.
  ///
  /// In en, this message translates to:
  /// **'Every purchase, sale, expense and payment shows up here, newest first.'**
  String get historyEmptyBody;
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
