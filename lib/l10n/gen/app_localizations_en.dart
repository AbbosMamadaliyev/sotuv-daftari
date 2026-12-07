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
}
