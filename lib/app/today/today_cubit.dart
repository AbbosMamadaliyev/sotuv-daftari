import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';

/// Today's date for screens, so they move on by themselves when the day
/// changes while the app is open (a new month on Home, a month that just
/// locked on the 6th). Refreshed by a timer at the next local midnight and
/// whenever the app comes back to the foreground (the app root calls
/// [refresh]); timers don't run while the app is suspended.
///
/// Writes never rely on this: the database re-checks every rule with the
/// clock (spec §4.7.13).
class TodayCubit extends Cubit<CalendarDate> {
  TodayCubit(this._clock) : super(CalendarDate.fromDateTime(_clock.now())) {
    _scheduleMidnight();
  }

  final Clock _clock;
  Timer? _timer;

  /// Re-reads the clock; emits only when the date changed. Returns today.
  CalendarDate refresh() {
    final today = CalendarDate.fromDateTime(_clock.now());
    if (!isClosed) {
      if (today != state) emit(today);
      _scheduleMidnight();
    }
    return today;
  }

  void _scheduleMidnight() {
    _timer?.cancel();
    final now = _clock.now();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    // A little after midnight, so the clock surely reads the new day.
    _timer = Timer(
      midnight.difference(now) + const Duration(seconds: 1),
      refresh,
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
