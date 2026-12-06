import 'package:get_it/get_it.dart';
import 'package:sotuv_daftari/core/clock.dart';

/// Service locator. Only `bootstrap()` and the app root read from it; widgets
/// receive dependencies through providers, never from `getIt` directly.
final GetIt getIt = GetIt.instance;

void configureDependencies() {
  getIt.registerSingleton<Clock>(const SystemClock());
}
