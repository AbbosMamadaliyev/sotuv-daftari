/// Source of "now". Inject it wherever "today" matters (month lock, overdue,
/// dashboard, reminders) so behaviour is deterministic in tests.
abstract interface class Clock {
  DateTime now();
}

/// The device clock (local time).
final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

/// A clock frozen at [instant]. For tests and debug tooling.
final class FixedClock implements Clock {
  const FixedClock(this.instant);

  final DateTime instant;

  @override
  DateTime now() => instant;
}
