import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sotuv_daftari/app/routes.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// The More tab (spec §5): History, Expenses, Owed, Export, Settings.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          children: [
            ScreenHeader(l10n.tabMore),
            AppListRow(
              icon: AppIcons.history,
              label: l10n.sectionHistory,
              onTap: () => context.go(AppRoutes.moreHistory),
            ),
            AppListRow(
              icon: AppIcons.expense,
              label: l10n.sectionExpenses,
              onTap: () => context.go(AppRoutes.moreExpenses),
            ),
            AppListRow(
              icon: AppIcons.customer,
              label: l10n.sectionOwed,
              onTap: () => context.go(AppRoutes.moreOwed),
            ),
            AppListRow(
              icon: AppIcons.csv,
              label: l10n.sectionExport,
              onTap: () => context.go(AppRoutes.moreExport),
            ),
            AppListRow(
              icon: AppIcons.settings,
              label: l10n.sectionSettings,
              divider: false,
              onTap: () => context.go(AppRoutes.moreSettings),
            ),
          ],
        ),
      ),
    );
  }
}
