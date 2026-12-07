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
