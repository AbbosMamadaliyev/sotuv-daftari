import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sotuv_daftari/app/dev/dev_appearance.dart';
import 'package:sotuv_daftari/app/locale_resolution.dart';
import 'package:sotuv_daftari/app/router.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/design_system/theme/app_theme.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

class App extends StatefulWidget {
  const App({required this.clock, super.key});

  final Clock clock;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final GoRouter _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<Clock>.value(
      value: widget.clock,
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
    );
  }
}
