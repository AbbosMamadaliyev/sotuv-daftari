import 'package:flutter/material.dart';
import 'package:sotuv_daftari/design_system/components/form_fields.dart';
import 'package:sotuv_daftari/design_system/components/selection.dart';
import 'package:sotuv_daftari/design_system/icons/app_icons.dart';
import 'package:sotuv_daftari/design_system/theme/theme_context.dart';
import 'package:sotuv_daftari/design_system/tokens/shape.dart';
import 'package:sotuv_daftari/design_system/tokens/spacing.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// A product the picker can offer.
class PickerItem {
  const PickerItem({required this.title, required this.onTap, this.subtitle});

  final String title;
  final String? subtitle;
  final VoidCallback onTap;
}

enum PickerCreateKind {
  /// The typed name is new: "Add 'xyz' as a new product".
  add,

  /// The typed name belongs to an archived product: "Restore 'xyz'".
  restore,
}

class PickerCreateOption {
  const PickerCreateOption({
    required this.kind,
    required this.name,
    required this.onTap,
  });

  final PickerCreateKind kind;
  final String name;
  final VoidCallback onTap;
}

/// Product picker (spec §6.2): search field focused automatically, recent
/// products as chips while the search is empty, matching products while
/// typing, and an inline "Add … / Restore …" option inside the same flow.
/// Presentational only — the caller filters (by `nameKey`) and decides
/// which create option applies.
class ProductPicker extends StatelessWidget {
  const ProductPicker({
    required this.controller,
    required this.recent,
    required this.results,
    this.createOption,
    this.onQueryChanged,
    this.autofocus = true,
    super.key,
  });

  final TextEditingController controller;

  /// Recently/frequently used products, shown while the query is empty.
  final List<PickerItem> recent;

  /// Matches for the current query.
  final List<PickerItem> results;
  final PickerCreateOption? createOption;
  final ValueChanged<String>? onQueryChanged;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final searching = value.text.trim().isNotEmpty;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AppSearchField(
              controller: controller,
              autofocus: autofocus,
              onChanged: onQueryChanged,
            ),
            if (!searching && recent.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(
                  top: AppSpacing.s12,
                  bottom: AppSpacing.s4,
                ),
                child: Text(
                  l10n.pickerRecent,
                  style: context.type.calloutStrong.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ),
              Wrap(
                spacing: AppSpacing.s8,
                children: [
                  for (final item in recent)
                    AppChip(label: item.title, onTap: item.onTap),
                ],
              ),
            ],
            if (searching) ...[
              const SizedBox(height: AppSpacing.s4),
              for (final item in results) _ResultRow(item: item),
              if (createOption != null) _CreateRow(option: createOption!),
              if (results.isEmpty && createOption == null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.s16),
                  child: Text(
                    l10n.pickerNoResults,
                    style: context.type.callout.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.item});

  final PickerItem item;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: item.onTap,
        borderRadius: AppRadii.controlBorder,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.control),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.type.bodyMedium,
                      ),
                      if (item.subtitle != null)
                        Text(
                          item.subtitle!,
                          style: context.type.callout.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CreateRow extends StatelessWidget {
  const _CreateRow({required this.option});

  final PickerCreateOption option;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final label = switch (option.kind) {
      PickerCreateKind.add => l10n.pickerAddNew(option.name),
      PickerCreateKind.restore => l10n.pickerRestore(option.name),
    };
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: option.onTap,
        borderRadius: AppRadii.controlBorder,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.control),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
            child: Row(
              children: [
                Icon(
                  option.kind == PickerCreateKind.add
                      ? AppIcons.add
                      : AppIcons.archive,
                  size: AppSizes.icon,
                  color: c.accent,
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Text(
                    label,
                    style: context.type.headline.copyWith(color: c.accent),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
