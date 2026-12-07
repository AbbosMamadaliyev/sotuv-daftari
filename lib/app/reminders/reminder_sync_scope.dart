import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/app_format.dart';
import 'package:sotuv_daftari/app/reminders/reminder_sync.dart';
import 'package:sotuv_daftari/app/today/today_cubit.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';

/// Feeds [sync] with every new book, day and app language (reminder texts
/// are written in the app language). Sits under the app's localizations.
class ReminderSyncScope extends StatefulWidget {
  const ReminderSyncScope({required this.sync, required this.child, super.key});

  final ReminderSync sync;
  final Widget child;

  @override
  State<ReminderSyncScope> createState() => _ReminderSyncScopeState();
}

class _ReminderSyncScopeState extends State<ReminderSyncScope> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _push();
  }

  void _push() {
    final data = context.read<BookCubit>().state.data;
    if (data == null) return;
    widget.sync.update(
      data: data,
      today: context.read<TodayCubit>().state,
      format: AppFormat.of(context, data),
    );
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<BookCubit, BookState>(listener: (_, _) => _push()),
      BlocListener<TodayCubit, CalendarDate>(listener: (_, _) => _push()),
    ],
    child: widget.child,
  );
}
