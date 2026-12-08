import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/onboarding/set_up_gate.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/repositories/product_repository.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';
import 'package:sotuv_daftari/features/onboarding/presentation/first_product_cubit.dart';
import 'package:sotuv_daftari/features/onboarding/presentation/onboarding_page.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// First launch, step 3 (spec §5.11): an optional first product, with the
/// hint that goods already on the shelf go in as Bought → Opening stock
/// (§4.7.3). "Start" finishes; an empty name just skips the product.
class FirstProductScreen extends StatelessWidget {
  const FirstProductScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => FirstProductCubit(
      products: context.read<ProductRepository>(),
      settings: context.read<SettingsRepository>(),
      gate: context.read<SetUpGate>(),
    ),
    child: const _FirstProductView(),
  );
}

class _FirstProductView extends StatefulWidget {
  const _FirstProductView();

  @override
  State<_FirstProductView> createState() => _FirstProductViewState();
}

class _FirstProductViewState extends State<_FirstProductView> {
  final TextEditingController _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    FocusScope.of(context).unfocus();
    if (await context.read<FirstProductCubit>().start()) {
      unawaited(AppHaptics.success());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<FirstProductCubit>().state;
    return OnboardingPage(
      title: l10n.onboardingProductTitle,
      intro: l10n.onboardingProductBody,
      action: AppButton(
        label: l10n.onboardingStart,
        loading: state.saving,
        onPressed: _start,
      ),
      children: [
        if (state.failed) ...[
          AppBanner(tone: BannerTone.negative, message: l10n.errorSaveFailed),
          const SizedBox(height: AppSpacing.s16),
        ],
        AppTextField(
          controller: _name,
          label: l10n.onboardingProductName,
          maxLength: TextLimits.line,
          textInputAction: TextInputAction.done,
          onChanged: context.read<FirstProductCubit>().typeName,
          onSubmitted: (_) => _start(),
        ),
        const SizedBox(height: AppSpacing.s16),
        AppBanner(message: l10n.onboardingOpeningHint),
      ],
    );
  }
}
