import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sotuv_daftari/app/dev/dev_appearance.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/format/month_title.dart';
import 'package:sotuv_daftari/design_system/catalog/catalog_sections.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// DEBUG-ONLY catalog of every design-system component (route
/// `/dev/catalog`, never registered in release builds). The app bar flips
/// theme, language and text size app-wide; the buttons at the end open the
/// sheet, dialog and undo snackbar.
class ComponentCatalogScreen extends StatelessWidget {
  const ComponentCatalogScreen({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<DevAppearance>(
    valueListenable: devAppearance,
    builder: (context, dev, _) => _build(context, dev),
  );

  Widget _build(BuildContext context, DevAppearance dev) {
    final l10n = AppLocalizations.of(context);
    void set(DevAppearance value) => devAppearance.value = value;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catalog'),
        actions: [
          _DevToggle(
            label: switch (dev.themeMode) {
              ThemeMode.system => 'Auto',
              ThemeMode.light => 'Light',
              ThemeMode.dark => 'Dark',
            },
            onTap: () => set(
              dev.copyWith(
                themeMode: switch (dev.themeMode) {
                  ThemeMode.system => ThemeMode.light,
                  ThemeMode.light => ThemeMode.dark,
                  ThemeMode.dark => ThemeMode.system,
                },
              ),
            ),
          ),
          _DevToggle(
            label: l10n.localeName,
            onTap: () => set(
              dev.copyWith(
                locale: () => Locale(l10n.localeName == 'uz' ? 'ru' : 'uz'),
              ),
            ),
          ),
          _DevToggle(
            label: dev.textScale == null ? '1.0×' : '1.3×',
            onTap: () => set(
              dev.copyWith(textScale: () => dev.textScale == null ? 1.3 : null),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.s48),
        children: [
          for (final group in CatalogGroup.values) CatalogGroupView(group),
          const CatalogTitle('Overlays'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
            child: Column(
              children: [
                AppButton.secondary(
                  label: l10n.recordSold,
                  icon: AppIcons.add,
                  onPressed: () => showAppSheet<void>(
                    context,
                    builder: (_) => const QuickAddDemo(),
                  ),
                ),
                const SizedBox(height: AppSpacing.s12),
                AppButton.secondary(
                  label: l10n.reopenMonthConfirm,
                  icon: AppIcons.unlocked,
                  onPressed: () => showConfirmDialog(
                    context,
                    title: l10n.reopenMonthTitle(
                      formatMonthTitle(YearMonth(2026, 11), l10n.localeName),
                    ),
                    message: l10n.reopenMonthBody,
                    confirmLabel: l10n.reopenMonthConfirm,
                  ),
                ),
                const SizedBox(height: AppSpacing.s12),
                AppButton.secondary(
                  label: l10n.savedMessage,
                  icon: AppIcons.undo,
                  onPressed: () => showUndoSnackBar(
                    context,
                    message: l10n.savedMessage,
                    onUndo: () {},
                  ),
                ),
                const SizedBox(height: AppSpacing.s12),
                AppButton.text(
                  label: l10n.tabHome,
                  icon: AppIcons.home,
                  onPressed: () => context.go('/'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DevToggle extends StatelessWidget {
  const _DevToggle({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(
      foregroundColor: context.colors.accent,
      textStyle: context.type.calloutStrong,
    ),
    child: Text(label),
  );
}

/// The quick-add layout (Phase 5 builds the real one): segmented Sold/Bought,
/// product picker with the keyboard up, quantity + price, total, date, more,
/// and Save pinned above the keyboard.
class QuickAddDemo extends StatefulWidget {
  const QuickAddDemo({super.key});

  @override
  State<QuickAddDemo> createState() => _QuickAddDemoState();
}

class _QuickAddDemoState extends State<QuickAddDemo> {
  final TextEditingController _price = TextEditingController();
  int _quantity = 1;

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final money = catalogMoney(context);
    return AppSheet(
      header: const SegmentDemo(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FieldLabel(l10n.fieldProduct),
          const PickerDemo(query: '', autofocus: true),
          const SizedBox(height: AppSpacing.s16),
          FieldPair(
            leading: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FieldLabel(l10n.fieldQuantity),
                QuantityStepper(
                  value: _quantity,
                  onChanged: (value) => setState(() => _quantity = value),
                ),
              ],
            ),
            trailing: MoneyField(
              controller: _price,
              symbol: money.symbol,
              allowDecimals: false,
              label: l10n.fieldPrice,
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          AppListRow(
            icon: AppIcons.date,
            label: l10n.fieldDate,
            value: l10n.dateToday,
            padded: false,
            onTap: () {},
          ),
          AppListRow(
            icon: AppIcons.note,
            label: l10n.fieldMore,
            trailingIcon: AppIcons.expand,
            padded: false,
            divider: false,
            onTap: () {},
          ),
        ],
      ),
      footer: AppButton(
        label: l10n.actionSave,
        onPressed: () {
          AppHaptics.success();
          showUndoSnackBar(context, message: l10n.savedMessage, onUndo: () {});
          Navigator.of(context).pop();
        },
      ),
    );
  }
}
