import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/app_format.dart';
import 'package:sotuv_daftari/app/today/today_cubit.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/records/record_feed.dart';
import 'package:sotuv_daftari/domain/rules/month_lock.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';
import 'package:sotuv_daftari/features/dashboard/presentation/month_lock_actions.dart';
import 'package:sotuv_daftari/features/quick_add/presentation/quick_add_sheet.dart';
import 'package:sotuv_daftari/features/quick_add/presentation/quick_add_state.dart';
import 'package:sotuv_daftari/features/records/presentation/record_actions.dart';
import 'package:sotuv_daftari/features/records/presentation/record_text.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Records of a closed month are read-only (spec §4.4, §4.7.7).
bool isRecordLocked(RecordEntry entry, BookData data, CalendarDate today) =>
    isDateLocked(entry.date, today, reopenedMonth: data.settings.reopenedMonth);

/// Tap on a record (spec §6.3): a sale or purchase opens the same sheet as
/// quick add, prefilled. A record of a closed month says why it can't be
/// changed and offers to open the month. Other types get their forms in
/// Phase 8.
Future<void> openRecord(BuildContext context, RecordEntry entry) async {
  final data = context.read<BookCubit>().state.data;
  if (data == null) return;
  final today = context.read<TodayCubit>().refresh();
  final l10n = AppLocalizations.of(context);
  if (isRecordLocked(entry, data, today)) {
    showMessageSnackBarOn(
      ScaffoldMessenger.of(context),
      l10n.recordLocked,
      actionLabel: l10n.reopenMonthConfirm,
      onAction: () {
        if (context.mounted) reopenMonth(context, entry.date.yearMonth);
      },
    );
    return;
  }
  final target = switch (entry) {
    SaleEntry(:final sale) => EditSale(sale),
    PurchaseEntry(:final purchase) => EditPurchase(purchase),
    _ => null,
  };
  if (target == null) return;
  final summary = describeRecord(
    entry,
    data,
    AppFormat.of(context, data),
  ).summary;
  await openEditSheet(context, target, summary: summary);
}

/// Whether tapping [entry] does anything (edit, or the "month closed" note).
bool isRecordTappable(RecordEntry entry, BookData data, CalendarDate today) =>
    entry is SaleEntry ||
    entry is PurchaseEntry ||
    isRecordLocked(entry, data, today);

/// Deletes [entry] (swipe in a list). Returns whether it is gone; a refusal
/// is explained in a snackbar and the row stays.
Future<bool> deleteRecord(BuildContext context, RecordEntry entry) async {
  final data = context.read<BookCubit>().state.data;
  if (data == null) return false;
  final actions = context.read<RecordActions>();
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  final summary = describeRecord(
    entry,
    data,
    AppFormat.of(context, data),
  ).summary;
  try {
    final deleted = await actions.delete(entry);
    unawaited(AppHaptics.success());
    showDeletedSnackBar(messenger, l10n, actions, deleted, summary);
    return true;
  } on WriteRejected catch (e) {
    // Already gone (deleted elsewhere): the next snapshot drops the row.
    if (e.reason == WriteRejection.notFound) return true;
    showMessageSnackBarOn(
      messenger,
      e.reason == WriteRejection.monthLocked
          ? l10n.errorDeleteClosed
          : l10n.errorDeleteFailed,
    );
  } on Object catch (error, stack) {
    debugPrint('[records] delete failed: $error\n$stack');
    showMessageSnackBarOn(messenger, l10n.errorDeleteFailed);
  }
  return false;
}

/// Records as slivers, in the given order: optional date headers ("Today",
/// "Yesterday", "5 dekabr"), tap to edit, swipe left to delete with Undo
/// (spec §6.3). Records of closed months don't swipe. Rows are built lazily,
/// so long lists stay fast.
class RecordSliverList extends StatefulWidget {
  const RecordSliverList({
    required this.entries,
    required this.data,
    this.dateHeaders = false,
    this.forProduct = false,
    super.key,
  });

  final List<RecordEntry> entries;
  final BookData data;
  final bool dateHeaders;

  /// The list is one product's history: rows name the type, not the
  /// product.
  final bool forProduct;

  @override
  State<RecordSliverList> createState() => _RecordSliverListState();
}

class _RecordSliverListState extends State<RecordSliverList> {
  /// Rows swiped away whose delete hasn't reached a new snapshot yet: a
  /// dismissed row must leave the list at once.
  final Set<String> _hidden = {};

  @override
  void didUpdateWidget(RecordSliverList oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A new snapshot shows the truth (an undo brings the row back).
    if (!identical(oldWidget.data.book, widget.data.book)) _hidden.clear();
  }

  @override
  Widget build(BuildContext context) {
    final items = <Object>[];
    CalendarDate? lastDate;
    for (final entry in widget.entries) {
      if (_hidden.contains(entry.key)) continue;
      if (widget.dateHeaders && entry.date != lastDate) {
        items.add(entry.date);
        lastDate = entry.date;
      }
      items.add(entry);
    }
    final format = AppFormat.of(context, widget.data);
    final today = context.watch<TodayCubit>().state;
    return SliverList.builder(
      itemCount: items.length,
      itemBuilder: (context, i) {
        final item = items[i];
        if (item is CalendarDate) {
          return ListHeader(format.date(item, today));
        }
        final entry = item as RecordEntry;
        final last = i == items.length - 1 || items[i + 1] is CalendarDate;
        return _RecordTile(
          key: ValueKey(entry.key),
          entry: entry,
          data: widget.data,
          format: format,
          today: today,
          divider: !last,
          forProduct: widget.forProduct,
          onDismissed: () => setState(() => _hidden.add(entry.key)),
        );
      },
    );
  }
}

class _RecordTile extends StatelessWidget {
  const _RecordTile({
    required this.entry,
    required this.data,
    required this.format,
    required this.today,
    required this.divider,
    required this.forProduct,
    required this.onDismissed,
    super.key,
  });

  final RecordEntry entry;
  final BookData data;
  final AppFormat format;
  final CalendarDate today;
  final bool divider;
  final bool forProduct;
  final VoidCallback onDismissed;

  @override
  Widget build(BuildContext context) {
    final text = describeRecord(entry, data, format, forProduct: forProduct);
    final locked = isRecordLocked(entry, data, today);
    final l10n = format.l10n;
    final row = RecordRow(
      icon: text.icon,
      title: text.title,
      subtitle: text.subtitle,
      amount: text.amount,
      amountTone: text.tone,
      needsReview: text.needsReview,
      divider: divider,
      onTap: isRecordTappable(entry, data, today)
          ? () => openRecord(context, entry)
          : null,
    );
    if (locked) return row;
    return Semantics(
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.actionDelete): () =>
            deleteRecord(context, entry),
      },
      child: Dismissible(
        key: ValueKey('dismiss:${entry.key}'),
        direction: DismissDirection.endToStart,
        background: const _DeleteBackground(),
        confirmDismiss: (_) => deleteRecord(context, entry),
        onDismissed: (_) => onDismissed(),
        child: row,
      ),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ColoredBox(
      color: c.negativeSoft,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Flexible(
              child: Text(
                AppLocalizations.of(context).actionDelete,
                style: context.type.calloutStrong.copyWith(color: c.negative),
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Icon(AppIcons.delete, size: AppSizes.icon, color: c.negative),
          ],
        ),
      ),
    );
  }
}
