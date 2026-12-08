import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:sotuv_daftari/app/onboarding/set_up_gate.dart';
import 'package:sotuv_daftari/app/routes.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/design_system/catalog/component_catalog_screen.dart';
import 'package:sotuv_daftari/domain/records/record_feed.dart';
import 'package:sotuv_daftari/features/archive/presentation/archive_month_screen.dart';
import 'package:sotuv_daftari/features/archive/presentation/archive_screen.dart';
import 'package:sotuv_daftari/features/backup/presentation/backup_screen.dart';
import 'package:sotuv_daftari/features/dashboard/presentation/home_screen.dart';
import 'package:sotuv_daftari/features/expenses/presentation/categories_screen.dart';
import 'package:sotuv_daftari/features/expenses/presentation/expenses_screen.dart';
import 'package:sotuv_daftari/features/export/presentation/export_screen.dart';
import 'package:sotuv_daftari/features/onboarding/presentation/currency_step_screen.dart';
import 'package:sotuv_daftari/features/onboarding/presentation/first_product_screen.dart';
import 'package:sotuv_daftari/features/onboarding/presentation/welcome_screen.dart';
import 'package:sotuv_daftari/features/owed/presentation/customer_debt_screen.dart';
import 'package:sotuv_daftari/features/owed/presentation/owed_screen.dart';
import 'package:sotuv_daftari/features/products/presentation/product_detail_screen.dart';
import 'package:sotuv_daftari/features/products/presentation/products_screen.dart';
import 'package:sotuv_daftari/features/records/presentation/history_screen.dart';
import 'package:sotuv_daftari/features/settings/presentation/about_screen.dart';
import 'package:sotuv_daftari/features/settings/presentation/privacy_screen.dart';
import 'package:sotuv_daftari/features/settings/presentation/settings_screen.dart';
import 'package:sotuv_daftari/features/shell/presentation/more_screen.dart';
import 'package:sotuv_daftari/features/shell/presentation/shell_screen.dart';

/// Debug builds start on the component catalog with
/// `--dart-define=SOTUV_CATALOG=true`.
const bool _startOnCatalog = bool.fromEnvironment('SOTUV_CATALOG');

/// Tabs are branches in `AppTab` order: Home · Products · Archive · More.
/// Until the [gate] opens every location leads to the first-launch screens;
/// after, those lead to Home (a one-way door: back can't return to them).
GoRouter createRouter(SetUpGate gate) => GoRouter(
  initialLocation: !kReleaseMode && _startOnCatalog
      ? AppRoutes.catalog
      : gate.isOpen
      ? AppRoutes.home
      : AppRoutes.welcome,
  refreshListenable: gate.changes,
  redirect: (_, state) => _gateRedirect(gate, state.matchedLocation),
  routes: [
    GoRoute(
      path: AppRoutes.welcome,
      builder: (_, _) => const WelcomeScreen(),
      routes: [
        GoRoute(
          path: 'currency',
          builder: (_, _) => const CurrencyStepScreen(),
          routes: [
            GoRoute(
              path: 'product',
              builder: (_, _) => const FirstProductScreen(),
            ),
          ],
        ),
      ],
    ),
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
                _owedRoute('owed', AppRoutes.owedCustomer),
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
                GoRoute(
                  path: 'expenses',
                  builder: (_, _) => const ExpensesScreen(),
                  routes: [
                    GoRoute(
                      path: 'categories',
                      builder: (_, _) => const ExpenseCategoriesScreen(),
                    ),
                  ],
                ),
                _owedRoute('owed', AppRoutes.moreOwedCustomer),
                GoRoute(
                  path: 'export',
                  builder: (_, _) => const ExportScreen(),
                ),
                GoRoute(
                  path: 'settings',
                  builder: (_, _) => const SettingsScreen(),
                  routes: [
                    GoRoute(
                      path: 'backup',
                      builder: (_, _) => const BackupScreen(),
                    ),
                    GoRoute(
                      path: 'categories',
                      builder: (_, _) => const ExpenseCategoriesScreen(),
                    ),
                    GoRoute(
                      path: 'about',
                      builder: (_, _) => const AboutScreen(),
                    ),
                    GoRoute(
                      path: 'privacy',
                      builder: (_, _) => const PrivacyScreen(),
                    ),
                  ],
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

String? _gateRedirect(SetUpGate gate, String location) {
  if (!kReleaseMode && location == AppRoutes.catalog) return null;
  final welcome =
      location == AppRoutes.welcome ||
      location.startsWith('${AppRoutes.welcome}/');
  if (gate.isOpen) return welcome ? AppRoutes.home : null;
  return welcome ? null : AppRoutes.welcome;
}

/// Owed and its customer page (`owed/customer?key=…`) under a tab.
GoRoute _owedRoute(String path, String Function(String key) customerRoute) =>
    GoRoute(
      path: path,
      builder: (_, _) => OwedScreen(customerRoute: customerRoute),
      routes: [
        GoRoute(
          path: 'customer',
          builder: (_, state) => CustomerDebtScreen(
            customerKey:
                state.uri.queryParameters[AppRoutes.customerParam] ?? '',
          ),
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
