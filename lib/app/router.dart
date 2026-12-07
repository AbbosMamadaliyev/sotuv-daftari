import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:sotuv_daftari/design_system/catalog/component_catalog_screen.dart';
import 'package:sotuv_daftari/features/dashboard/presentation/home_screen.dart';

abstract final class AppRoutes {
  static const String home = '/';

  /// Debug builds only.
  static const String catalog = '/dev/catalog';
}

/// Debug builds start on the component catalog with
/// `--dart-define=SOTUV_CATALOG=true`.
const bool _startOnCatalog = bool.fromEnvironment('SOTUV_CATALOG');

GoRouter createRouter() => GoRouter(
  initialLocation: !kReleaseMode && _startOnCatalog
      ? AppRoutes.catalog
      : AppRoutes.home,
  routes: [
    GoRoute(path: AppRoutes.home, builder: (_, _) => const HomeScreen()),
    if (!kReleaseMode)
      GoRoute(
        path: AppRoutes.catalog,
        builder: (_, _) => const ComponentCatalogScreen(),
      ),
  ],
);
