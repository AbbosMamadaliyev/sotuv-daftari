import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sotuv_daftari/app/backup/backup_controller.dart';
import 'package:sotuv_daftari/app/routes.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/features/backup/presentation/backup_actions.dart';
import 'package:sotuv_daftari/features/backup/presentation/backup_cubit.dart';
import 'package:sotuv_daftari/features/backup/presentation/restore_preview_sheet.dart';
import 'package:sotuv_daftari/features/onboarding/presentation/onboarding_page.dart';
import 'package:sotuv_daftari/features/settings/presentation/app_choices.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// First launch, step 1 (spec §5.11): what the app does and the language —
/// the app switches as soon as one is tapped. A new phone can restore a
/// backup here instead (the Settings → Backup flow); a restored book is set
/// up, so the app goes straight to Home.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => BackupCubit(context.read<BackupController>()),
    child: const _WelcomeView(),
  );
}

class _WelcomeView extends StatelessWidget {
  const _WelcomeView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final backup = context.watch<BackupCubit>().state;
    final issue = backup.issue;
    return OnboardingPage(
      showBack: false,
      title: l10n.appTitle,
      intro: l10n.onboardingTagline,
      action: AppButton(
        label: l10n.actionContinue,
        onPressed: backup.busy
            ? null
            : () => context.go(AppRoutes.welcomeCurrency),
      ),
      children: [
        Text(l10n.onboardingLanguageTitle, style: context.type.headline),
        const SizedBox(height: AppSpacing.s4),
        LanguageChoices(
          current: Localizations.localeOf(context),
          onPick: (locale) => saveLanguage(context, locale),
        ),
        const SizedBox(height: AppSpacing.s32),
        Text(
          l10n.onboardingRestoreCaption,
          style: context.type.callout.copyWith(color: c.textSecondary),
        ),
        if (issue != null) ...[
          const SizedBox(height: AppSpacing.s8),
          AppBanner(
            tone: BannerTone.negative,
            message: backupIssueText(l10n, issue),
          ),
        ],
        const SizedBox(height: AppSpacing.s12),
        AppButton.secondary(
          label: l10n.onboardingRestore,
          icon: AppIcons.restore,
          loading: backup.task == BackupTask.reading,
          onPressed: backup.busy ? null : () => _restore(context),
        ),
      ],
    );
  }

  Future<void> _restore(BuildContext context) async {
    final cubit = context.read<BackupCubit>();
    final backup = await cubit.pick();
    if (backup == null || !context.mounted) return;
    await showRestorePreview(context, cubit: cubit, backup: backup);
  }
}
