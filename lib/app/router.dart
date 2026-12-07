import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:sotuv_daftari/app/routes.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/design_system/catalog/component_catalog_screen.dart';
import 'package:sotuv_daftari/domain/records/record_feed.dart';
import 'package:sotuv_daftari/features/archive/presentation/archive_month_screen.dart';
import 'package:sotuv_daftari/features/archive/presentation/archive_screen.dart';
import 'package:sotuv_daftari/features/dashboard/presentation/home_screen.dart';
import 'package:sotuv_daftari/features/products/presentation/product_detail_screen.dart';
import 'package:sotuv_daftari/features/products/presentation/products_screen.dart';
import 'package:sotuv_daftari/features/records/presentation/history_screen.dart';
import 'package:sotuv_daftari/features/shell/presentation/more_screen.dart';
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
              builder: (_, _) => const ArchiveScreen(),
              routes: [
                // Before ':month', which would otherwise match "history".
                GoRoute(
                  path: 'history',
                  builder: (_, state) =>
                      HistoryScreen(initialFilter: _historyFilter(state)),
                ),
                GoRoute(
                  path: ':month',
                  builder: (_, state) => ArchiveMonthScreen(
                    month: _parseMonth(state.pathParameters['month']),
                  ),
                ),
              ],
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
  return RecordFilter(
    month: _parseMonth(query[AppRoutes.monthParam]),
    needsReviewOnly: query[AppRoutes.needsReviewParam] == '1',
  );
}

/// A `yyyymm` route value; `null` when missing or broken.
YearMonth? _parseMonth(String? value) {
  final key = int.tryParse(value ?? '');
  if (key == null) return null;
  try {
    return YearMonth.fromKey(key);
  } on ArgumentError {
    return null;
  }
}
