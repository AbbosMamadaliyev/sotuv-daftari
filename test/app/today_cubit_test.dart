import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/app/today/today_cubit.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';

/// Device time set by the test. Timers run on the widget tester's fake
/// time, so the test moves this clock before pumping past a timer.
final class _ManualClock implements Clock {
  _ManualClock(this.time);

  DateTime time;

  @override
  DateTime now() => time;
}

void main() {
  testWidgets('starts on today and moves on at midnight by itself', (
    tester,
  ) async {
    final clock = _ManualClock(DateTime(2026, 12, 5, 23, 59, 30));
    final cubit = TodayCubit(clock);
    expect(cubit.state, CalendarDate(2026, 12, 5));

    // The timer is due 30 s (+1 s) from now; 20 s is not enough.
    clock.time = DateTime(2026, 12, 5, 23, 59, 50);
    await tester.pump(const Duration(seconds: 20));
    expect(cubit.state, CalendarDate(2026, 12, 5));

    // The timer fires; the clock reads late on the 6th, so the next timer
    // is due in 3 s (keeps the fake time short).
    clock.time = DateTime(2026, 12, 6, 23, 59, 58);
    await tester.pump(const Duration(seconds: 11));
    expect(cubit.state, CalendarDate(2026, 12, 6));

    // And again the next night.
    clock.time = DateTime(2026, 12, 7, 0, 0, 1);
    await tester.pump(const Duration(seconds: 3));
    expect(cubit.state, CalendarDate(2026, 12, 7));

    // Closing cancels the timer (a pending timer would fail the test).
    await cubit.close();
  });

  testWidgets('refresh catches up after the app was away', (tester) async {
    final clock = _ManualClock(DateTime(2026, 12, 5, 10));
    final cubit = TodayCubit(clock);
    expect(cubit.refresh(), CalendarDate(2026, 12, 5));

    // Suspended for two days: no timer ran; resuming refreshes.
    clock.time = DateTime(2026, 12, 7, 9);
    expect(cubit.refresh(), CalendarDate(2026, 12, 7));
    expect(cubit.state, CalendarDate(2026, 12, 7));

    await cubit.close();
  });

  test('refresh after close only reads the clock', () async {
    final cubit = TodayCubit(FixedClock(DateTime(2026, 12, 7)));
    await cubit.close();
    expect(cubit.refresh(), CalendarDate(2026, 12, 7));
  });
}
