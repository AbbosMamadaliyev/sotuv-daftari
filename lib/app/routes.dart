/// Route paths. Tabs are branches of one shell (per-tab back stacks).
abstract final class AppRoutes {
  static const String home = '/';
  static const String products = '/products';
  static const String archive = '/archive';
  static const String more = '/more';

  static String product(int id) => '$products/$id';

  /// Debug builds only.
  static const String catalog = '/dev/catalog';
}
