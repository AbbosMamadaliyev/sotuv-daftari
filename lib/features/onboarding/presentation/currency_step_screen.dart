import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sotuv_daftari/app/routes.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/features/onboarding/presentation/onboarding_page.dart';
import 'package:sotuv_daftari/features/settings/presentation/app_choices.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// First launch, step 2 (spec §9): the currency, UZS unless another is
/// tapped (each tap is saved at once). It can be changed later in Settings.
class CurrencyStepScreen extends StatelessWidget {
  const CurrencyStepScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OnboardingPage(
      title: l10n.onboardingCurrencyTitle,
      intro: l10n.onboardingCurrencyBody,
      action: AppButton(
        label: l10n.actionContinue,
        onPressed: () => context.go(AppRoutes.welcomeProduct),
      ),
      children: [
        CurrencyChoices(onPick: (currency) => saveCurrency(context, currency)),
      ],
    );
  }
}
