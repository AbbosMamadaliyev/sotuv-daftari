import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/messages.dart';
import 'package:sotuv_daftari/app/locale_resolution.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/currency.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// The app languages, each in its own words (Oʻzbekcha, Русский), so they
/// can always be found whatever the app speaks now; [current] is checked.
/// Used by Settings and the first launch.
class LanguageChoices extends StatelessWidget {
  const LanguageChoices({
    required this.current,
    required this.onPick,
    super.key,
  });

  final Locale current;
  final ValueChanged<Locale> onPick;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final locale in supportedAppLocales)
        AppChoiceRow(
          label: appLanguageName(locale),
          selected: locale == current,
          onTap: () => onPick(locale),
        ),
    ],
  );
}

/// The currencies of spec §4.7.11 with their signs; the app currency is
/// checked and shows the stored sign. Used by Settings and the first launch.
class CurrencyChoices extends StatelessWidget {
  const CurrencyChoices({required this.onPick, super.key});

  final ValueChanged<AppCurrency> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = context.watch<BookCubit>().state.data;
    final current = data?.currency ?? AppCurrency.fallback;
    final language = data?.settings.languageCode ?? l10n.localeName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final currency in AppCurrency.values)
          AppChoiceRow(
            label: currencyName(l10n, currency),
            value: currency == current && data != null
                ? data.settings.currencySymbol
                : currency.defaultSymbol(language),
            selected: currency == current,
            onTap: () => onPick(currency),
          ),
      ],
    );
  }
}

/// Saves [locale] as the app language; the whole app switches at once (spec
/// §11). Picking the current one writes nothing.
Future<void> saveLanguage(BuildContext context, Locale locale) async {
  final settings = context.read<SettingsRepository>();
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  if (locale == Localizations.localeOf(context)) return;
  try {
    await settings.setLanguage(locale.languageCode);
    unawaited(AppHaptics.success());
  } on Object catch (error) {
    debugPrint('[settings] language: $error');
    showMessageSnackBarOn(messenger, l10n.errorSaveGeneric);
  }
}

/// Makes [currency] the app currency with its sign in the app language.
/// Only the sign changes, never a stored amount (spec §9). Picking the
/// current one writes nothing.
Future<void> saveCurrency(BuildContext context, AppCurrency currency) async {
  final settings = context.read<SettingsRepository>();
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  final data = context.read<BookCubit>().state.data;
  if (data != null && data.settings.currencyCode == currency.code) return;
  final language = data?.settings.languageCode ?? l10n.localeName;
  try {
    await settings.setCurrency(currency, currency.defaultSymbol(language));
    unawaited(AppHaptics.success());
  } on Object catch (error) {
    debugPrint('[settings] currency: $error');
    showMessageSnackBarOn(messenger, l10n.errorSaveGeneric);
  }
}
