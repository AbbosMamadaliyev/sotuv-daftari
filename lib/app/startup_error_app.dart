import 'package:flutter/material.dart';
import 'package:sotuv_daftari/app/locale_resolution.dart';
import 'package:sotuv_daftari/design_system/theme/app_theme.dart';
import 'package:sotuv_daftari/design_system/tokens/spacing.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Shown instead of the app when the database can't be opened. The data file
/// is left exactly as it was — nothing is deleted or recreated.
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({required this.databaseTooNew, super.key});

  /// The file comes from a newer app version.
  final bool databaseTooNew;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: supportedAppLocales,
      localeListResolutionCallback: (locales, _) => resolveAppLocale(locales),
      home: Builder(
        builder: (context) {
          final l10n = AppLocalizations.of(context);
          final textTheme = Theme.of(context).textTheme;
          return Scaffold(
            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.startupErrorTitle,
                        style: textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        databaseTooNew
                            ? l10n.startupErrorTooNew
                            : l10n.startupErrorGeneric,
                        style: textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
