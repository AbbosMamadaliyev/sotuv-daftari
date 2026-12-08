import 'package:sotuv_daftari/core/date/year_month.dart';

/// Route paths. Tabs are branches of one shell (per-tab back stacks).
abstract final class AppRoutes {
  static const String home = '/';
  static const String products = '/products';
  static const String archive = '/archive';
  static const String more = '/more';

  static String product(int id) => '$products/$id';

  /// First launch (spec §5.11): the language, then the currency, then an
  /// optional first product. Nested, so back steps through them in order.
  static const String welcome = '/welcome';
  static const String welcomeCurrency = '$welcome/currency';
  static const String welcomeProduct = '$welcomeCurrency/product';

  /// History opened from Home (stays in the Home tab's stack), optionally
  /// filtered to a [month] or to sales that need checking.
  static String history({YearMonth? month, bool needsReview = false}) =>
      _withFilter('/history', month: month, needsReview: needsReview);

  /// A past month's dashboard in the Archive tab (`/archive/202611`).
  static String archiveMonth(YearMonth month) => '$archive/${month.key}';

  /// History opened from an Archive month (stays in the Archive tab).
  static String archiveHistory({YearMonth? month, bool needsReview = false}) =>
      _withFilter('$archive/history', month: month, needsReview: needsReview);

  /// History opened from the More tab.
  static const String moreHistory = '$more/history';

  /// Owed (spec §5.6) from Home's "Owed to me" tile and from a reminder
  /// (stays in the Home tab), and from the More tab.
  static const String owed = '/owed';
  static const String moreOwed = '$more/owed';

  /// One customer's debts (`key` = `nameKey` of the name).
  static String owedCustomer(String key) => _customer(owed, key);
  static String moreOwedCustomer(String key) => _customer(moreOwed, key);

  static String _customer(String base, String key) => Uri(
    path: '$base/customer',
    queryParameters: {customerParam: key},
  ).toString();

  static const String customerParam = 'key';

  static const String moreExpenses = '$more/expenses';
  static const String moreExpenseCategories = '$moreExpenses/categories';
  static const String moreSettings = '$more/settings';
  static const String moreBackup = '$moreSettings/backup';
  static const String moreSettingsCategories = '$moreSettings/categories';
  static const String moreAbout = '$moreSettings/about';
  static const String morePrivacy = '$moreSettings/privacy';
  static const String moreExport = '$more/export';

  /// Query parameters of a History route.
  static const String monthParam = 'month';
  static const String needsReviewParam = 'review';

  static String _withFilter(
    String path, {
    YearMonth? month,
    bool needsReview = false,
  }) {
    final query = {
      if (month != null) monthParam: '${month.key}',
      if (needsReview) needsReviewParam: '1',
    };
    return query.isEmpty
        ? path
        : Uri(path: path, queryParameters: query).toString();
  }

  /// Debug builds only.
  static const String catalog = '/dev/catalog';
}
