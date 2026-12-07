import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/format/app_format.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/data/platform/reminder_scheduler.dart';
import 'package:sotuv_daftari/domain/reports/reminders.dart';

/// Debug builds with `--dart-define=SOTUV_REMINDERS_SOON=true` schedule
/// every reminder within a minute (simulator check of a real notification).
const bool _remindersSoon =
    !kReleaseMode && bool.fromEnvironment('SOTUV_REMINDERS_SOON');

/// Keeps the phone's pending debt reminders equal to the plan for the latest
/// book (spec §4.7.9): scheduled when a due date is set, rescheduled when a
/// sale, payment or return changes the debt, cancelled when it is paid or
/// deleted, re-planned on app start, at midnight, when the app comes back
/// (a new time zone too) and when the language changes. Reminders off in
/// Settings → nothing pending.
///
/// Permission is asked only when the user sets a due date (never at first
/// launch), at most once per app run; the app works the same without it.
final class ReminderSync {
  ReminderSync({
    required this._scheduler,
    required this._clock,
    this._soon = _remindersSoon,
  });

  final ReminderScheduler _scheduler;
  final Clock _clock;
  final bool _soon;

  /// Whether the phone lets the app notify: `true` yes; `false` the user
  /// refused (or turned notifications off later); `null` not known yet, not
  /// asked yet or being asked — the app then talks as if reminders will come.
  final ValueNotifier<bool?> permitted = ValueNotifier(null);

  bool _started = false;
  bool _askedThisRun = false;
  bool _enabled = false;
  _Plan? _plan;
  bool _running = false;
  bool _dirty = false;

  /// Sets the plugin up; [onOpen] gets the customer key of a tapped
  /// reminder (also the one that launched the app).
  Future<void> start({required void Function(String customerKey) onOpen}) =>
      _guard('start', () async {
        await _scheduler.init(onOpen: onOpen);
        _started = true;
        permitted.value = await _permission();
        final payload = await _scheduler.launchPayload();
        if (payload != null) onOpen(payload);
        _kick();
      });

  /// A new book, day, language or setting: plan again.
  void update({
    required BookData data,
    required CalendarDate today,
    required AppFormat format,
  }) {
    final l10n = format.l10n;
    _enabled = data.settings.remindersEnabled;
    final now = _clock.now();
    final planned = _enabled
        ? planReminders(data.debtsOf(today), now: now)
        : const <DebtReminder>[];
    _plan = _Plan(
      reminders: [
        for (final (i, r) in planned.indexed)
          ScheduledReminder(
            id: r.id,
            at: _soon ? now.add(Duration(seconds: 20 * (i + 1))) : r.at,
            title: r.kind == ReminderKind.dayBefore
                ? l10n.reminderTitleTomorrow(r.customerName)
                : l10n.reminderTitleToday(r.customerName),
            body: l10n.reminderBody(format.money(r.amount)),
            payload: r.customerKey,
          ),
      ],
      channelName: l10n.reminderChannelName,
      channelDescription: l10n.reminderChannelDescription,
    );
    _kick();
  }

  /// The app came back: permission or time zone may have changed.
  Future<void> resume() => _guard('resume', () async {
    if (!_started) return;
    permitted.value = await _permission();
    _kick();
  });

  /// The user set a due date: ask for permission once per run, if reminders
  /// are on and the phone doesn't allow notifications yet.
  Future<void> dueDateSet() => _guard('permission', () async {
    if (!_started || !_enabled || _askedThisRun) return;
    _askedThisRun = true;
    await _ask();
    _kick();
  });

  /// Reminders were switched on in Settings: ask if the phone doesn't allow
  /// them yet (an explicit request, so not limited to once per run).
  Future<void> remindersEnabled() => _guard('permission', () async {
    if (!_started) return;
    _askedThisRun = true;
    await _ask();
    _kick();
  });

  Future<bool?> _permission() async {
    if (await _scheduler.isPermitted()) return true;
    return await _scheduler.hasAsked() ? false : null;
  }

  /// Not "refused" while the system prompt is up.
  Future<void> _ask() async {
    if (await _scheduler.isPermitted()) {
      permitted.value = true;
      return;
    }
    permitted.value = null;
    permitted.value = await _scheduler.requestPermission();
  }

  Future<void> openSettings() => _guard('settings', _scheduler.openSettings);

  /// Runs the latest plan; a plan that arrives meanwhile runs right after.
  void _kick() {
    if (!_started || _plan == null) return;
    if (_running) {
      _dirty = true;
      return;
    }
    _running = true;
    unawaited(_drain());
  }

  Future<void> _drain() async {
    try {
      do {
        _dirty = false;
        final plan = _plan!;
        final now = _clock.now();
        await _guard(
          'schedule',
          () => _scheduler.replaceAll(
            // A planned time can pass while the plan waits; Android would
            // show a past one at once.
            [
              for (final r in plan.reminders)
                if (r.at.isAfter(now)) r,
            ],
            channelName: plan.channelName,
            channelDescription: plan.channelDescription,
          ),
        );
      } while (_dirty);
    } finally {
      _running = false;
    }
  }

  /// Reminders never break the app: a failure is logged and the next plan
  /// tries again.
  Future<void> _guard(String what, Future<void> Function() body) async {
    try {
      await body();
    } on Object catch (error, stack) {
      debugPrint('[reminders] $what failed: $error\n$stack');
    }
  }

  void dispose() => permitted.dispose();
}

final class _Plan {
  const _Plan({
    required this.reminders,
    required this.channelName,
    required this.channelDescription,
  });

  final List<ScheduledReminder> reminders;
  final String channelName;
  final String channelDescription;
}
