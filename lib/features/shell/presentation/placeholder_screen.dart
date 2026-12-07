import 'package:flutter/material.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Temporary tab content until its phase lands (Archive: Phase 7; More:
/// Phases 6–10). Replaced, not extended.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({required this.title, required this.icon, super.key});

  final String Function(AppLocalizations l10n) title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          children: [
            ScreenHeader(title(l10n)),
            EmptyState(
              icon: icon,
              title: l10n.comingSoonTitle,
              message: l10n.comingSoonBody,
            ),
          ],
        ),
      ),
    );
  }
}
