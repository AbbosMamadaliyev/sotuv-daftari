import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/reminders/reminder_sync.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Settings (spec §5.10). Phase 8: debt reminders on/off; currency,
/// language, backup, categories and "about" join in Phases 9–10.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = context.watch<BookCubit>().state.data;
    final sync = context.read<ReminderSync>();
    final enabled = data?.settings.remindersEnabled ?? true;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        children: [
          ScreenHeader(l10n.sectionSettings),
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
          const SizedBox(height: AppSpacing.s32),
        ],
      ),
    );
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
