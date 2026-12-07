import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:sotuv_daftari/app/routes.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/design_system/catalog/component_catalog_screen.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/records/record_feed.dart';
import 'package:sotuv_daftari/features/dashboard/presentation/home_screen.dart';
import 'package:sotuv_daftari/features/products/presentation/product_detail_screen.dart';
import 'package:sotuv_daftari/features/products/presentation/products_screen.dart';
import 'package:sotuv_daftari/features/records/presentation/history_screen.dart';
import 'package:sotuv_daftari/features/shell/presentation/more_screen.dart';
import 'package:sotuv_daftari/features/shell/presentation/placeholder_screen.dart';
import 'package:sotuv_daftari/features/shell/presentation/shell_screen.dart';

/// Debug builds start on the component catalog with
/// `--dart-define=SOTUV_CATALOG=true`.
const bool _startOnCatalog = bool.fromEnvironment('SOTUV_CATALOG');

/// Tabs are branches in `AppTab` order: Home · Products · Archive · More.
GoRouter createRouter() => GoRouter(
  initialLocation: !kReleaseMode && _startOnCatalog
      ? AppRoutes.catalog
      : AppRoutes.home,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => ShellScreen(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (_, _) => const HomeScreen(),
              routes: [
                GoRoute(
                  path: 'history',
                  builder: (_, state) =>
                      HistoryScreen(initialFilter: _historyFilter(state)),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.products,
              builder: (_, _) => const ProductsScreen(),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (_, state) => ProductDetailScreen(
                    productId: int.tryParse(state.pathParameters['id']!) ?? -1,
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.archive,
              builder: (_, _) => PlaceholderScreen(
                title: (l10n) => l10n.tabArchive,
                icon: AppIcons.archive,
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.more,
              builder: (_, _) => const MoreScreen(),
              routes: [
                GoRoute(
                  path: 'history',
                  builder: (_, state) =>
                      HistoryScreen(initialFilter: _historyFilter(state)),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    if (!kReleaseMode)
      GoRoute(
        path: AppRoutes.catalog,
        builder: (_, _) => const ComponentCatalogScreen(),
      ),
  ],
);

/// The History filter a route asks for (`?month=202612&review=1`). Unknown
/// or broken values are ignored.
RecordFilter _historyFilter(GoRouterState state) {
  final query = state.uri.queryParameters;
  final monthKey = int.tryParse(query[AppRoutes.monthParam] ?? '');
  YearMonth? month;
  if (monthKey != null) {
    try {
      month = YearMonth.fromKey(monthKey);
    } on ArgumentError {
      month = null;
    }
  }
  return RecordFilter(
    month: month,
    needsReviewOnly: query[AppRoutes.needsReviewParam] == '1',
  );
}
