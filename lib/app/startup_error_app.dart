import 'package:flutter/material.dart';
import 'package:sotuv_daftari/app/locale_resolution.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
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
      // The settings can't be read here: the app's default language.
      locale: resolveAppLocale(null),
      home: Builder(
        builder: (context) {
          final l10n = AppLocalizations.of(context);
          return Scaffold(
            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.s24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.startupErrorTitle,
                        style: context.type.title2,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      Text(
                        databaseTooNew
                            ? l10n.startupErrorTooNew
                            : l10n.startupErrorGeneric,
                        style: context.type.body.copyWith(
                          color: context.colors.textSecondary,
                        ),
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
