import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/app_format.dart';
import 'package:sotuv_daftari/app/format/messages.dart';
import 'package:sotuv_daftari/app/locale_resolution.dart';
import 'package:sotuv_daftari/app/reminders/reminder_sync.dart';
import 'package:sotuv_daftari/app/routes.dart';
import 'package:sotuv_daftari/app/today/today_cubit.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/entities/currency.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';
import 'package:sotuv_daftari/features/records/presentation/record_form_sheet.dart';
import 'package:sotuv_daftari/features/settings/presentation/app_choices.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Settings (spec §5.10): language, currency (sign only), backup (with the
/// last backup's date), debt reminders on/off, expense categories, about the
/// app and the privacy policy.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = context.watch<BookCubit>().state.data;
    final sync = context.read<ReminderSync>();
    final enabled = data?.settings.remindersEnabled ?? true;
    final lastBackup = data?.settings.lastBackupAt;
    final today = context.watch<TodayCubit>().state;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        children: [
          ScreenHeader(l10n.sectionSettings),
          AppListRow(
            icon: AppIcons.language,
            label: l10n.settingsLanguage,
            value: appLanguageName(Localizations.localeOf(context)),
            onTap: () => _pickLanguage(context),
          ),
          AppListRow(
            icon: AppIcons.currency,
            label: l10n.settingsCurrency,
            value: currencyName(l10n, data?.currency ?? AppCurrency.fallback),
            onTap: () => _pickCurrency(context),
          ),
          AppListRow(
            icon: AppIcons.backup,
            label: l10n.sectionBackup,
            value: lastBackup == null || data == null
                ? l10n.backupNever
                : AppFormat.of(context, data).date(
                    CalendarDate.fromDateTime(lastBackup.toLocal()),
                    today,
                  ),
            onTap: () => context.go(AppRoutes.moreBackup),
          ),
          AppSwitchRow(
            icon: AppIcons.reminders,
            label: l10n.settingsReminders,
            caption: l10n.settingsRemindersCaption,
            value: enabled,
            padded: true,
            onChanged: (on) => _setReminders(context, on: on),
          ),
          ValueListenableBuilder<bool?>(
            valueListenable: sync.permitted,
            builder: (context, permitted, _) {
              if (!enabled || permitted != false) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.s12,
                  AppSpacing.gutter,
                  0,
                ),
                child: AppBanner(
                  tone: BannerTone.warning,
                  message: l10n.remindersBlocked,
                  actionLabel: l10n.remindersOpenPhoneSettings,
                  onTap: sync.openSettings,
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.s12),
          AppListRow(
            icon: AppIcons.expense,
            label: l10n.expenseCategoriesTitle,
            onTap: () => context.go(AppRoutes.moreSettingsCategories),
          ),
          AppListRow(
            icon: AppIcons.info,
            label: l10n.settingsAbout,
            onTap: () => context.go(AppRoutes.moreAbout),
          ),
          AppListRow(
            icon: AppIcons.privacy,
            label: l10n.settingsPrivacy,
            divider: false,
            onTap: () => context.go(AppRoutes.morePrivacy),
          ),
          const SizedBox(height: AppSpacing.s32),
        ],
      ),
    );
  }

  /// The app switches as soon as the choice is saved (spec §11).
  Future<void> _pickLanguage(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final current = Localizations.localeOf(context);
    final picked = await showAppSheet<Locale>(
      context,
      builder: (context) => AppSheet(
        header: SheetTitle(l10n.settingsLanguage),
        body: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s16),
          child: LanguageChoices(
            current: current,
            onPick: (locale) => Navigator.of(context).pop(locale),
          ),
        ),
      ),
    );
    if (picked == null || !context.mounted) return;
    await saveLanguage(context, picked);
  }

  /// Only the sign changes; the sheet says so first (spec §9).
  Future<void> _pickCurrency(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showAppSheet<AppCurrency>(
      context,
      builder: (context) => AppSheet(
        header: SheetTitle(l10n.settingsCurrency),
        body: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppBanner(
                tone: BannerTone.warning,
                message: l10n.settingsCurrencyWarning,
              ),
              const SizedBox(height: AppSpacing.s8),
              CurrencyChoices(
                onPick: (currency) => Navigator.of(context).pop(currency),
              ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || !context.mounted) return;
    await saveCurrency(context, picked);
  }

  Future<void> _setReminders(BuildContext context, {required bool on}) async {
    final settings = context.read<SettingsRepository>();
    final sync = context.read<ReminderSync>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    try {
      await settings.setRemindersEnabled(enabled: on);
      unawaited(AppHaptics.success());
      if (on) await sync.remindersEnabled();
    } on Object catch (error) {
      debugPrint('[settings] reminders: $error');
      showMessageSnackBarOn(messenger, l10n.errorSaveGeneric);
    }
  }
}
