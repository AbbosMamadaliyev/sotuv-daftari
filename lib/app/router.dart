import 'package:go_router/go_router.dart';
import 'package:sotuv_daftari/features/dashboard/presentation/home_screen.dart';

abstract final class AppRoutes {
  static const String home = '/';
}

GoRouter createRouter() => GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    GoRoute(path: AppRoutes.home, builder: (_, _) => const HomeScreen()),
  ],
);
