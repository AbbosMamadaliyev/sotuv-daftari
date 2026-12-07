import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/dev/dev_appearance.dart';
import 'package:sotuv_daftari/app/di.dart';
import 'package:sotuv_daftari/app/locale_resolution.dart';
import 'package:sotuv_daftari/app/router.dart';
import 'package:sotuv_daftari/app/today/today_cubit.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/design_system/theme/app_theme.dart';
import 'package:sotuv_daftari/domain/repositories/product_repository.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';
import 'package:sotuv_daftari/features/quick_add/presentation/quick_add_cubit.dart';
import 'package:sotuv_daftari/features/records/presentation/record_actions.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// The app root: reads the registered dependencies once (`configureDependencies`
/// must have run) and hands them down through providers.
class App extends StatefulWidget {
  const App({required this.clock, super.key});

  final Clock clock;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final GoRouter _router = createRouter();
  late final BookCubit _book = BookCubit(books: getIt(), settings: getIt());

  /// Today's date for screens; catches up when the app comes back.
  late final TodayCubit _today = TodayCubit(widget.clock);
  late final AppLifecycleListener _lifecycle;

  /// App-scoped so the quick-add draft survives dismissing the sheet.
  late final QuickAddCubit _quickAdd = QuickAddCubit(
    book: _book,
    products: getIt(),
    sales: getIt(),
    purchases: getIt(),
    clock: widget.clock,
  );

  /// Delete / undo of any record (History, Home, product history).
  late final RecordActions _recordActions = RecordActions(
    sales: getIt(),
    purchases: getIt(),
    returns: getIt(),
    adjustments: getIt(),
    payments: getIt(),
    expenses: getIt(),
  );

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _today.refresh);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _router.dispose();
    _quickAdd.close();
    _book.close();
    _today.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<Clock>.value(value: widget.clock),
        RepositoryProvider<ProductRepository>.value(value: getIt()),
        RepositoryProvider<SaleRepository>.value(value: getIt()),
        RepositoryProvider<PurchaseRepository>.value(value: getIt()),
        RepositoryProvider<SettingsRepository>.value(value: getIt()),
        RepositoryProvider<RecordActions>.value(value: _recordActions),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: _book),
          BlocProvider.value(value: _today),
          BlocProvider.value(value: _quickAdd),
        ],
        child: ValueListenableBuilder<DevAppearance>(
          valueListenable: devAppearance,
          builder: (context, dev, _) => MaterialApp.router(
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: dev.themeMode,
            locale: dev.locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: supportedAppLocales,
            localeListResolutionCallback: (locales, _) =>
                resolveAppLocale(locales),
            routerConfig: _router,
            builder: dev.textScale == null
                ? null
                : (context, child) => MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(textScaler: TextScaler.linear(dev.textScale!)),
                    child: child!,
                  ),
          ),
        ),
      ),
    );
  }
}
