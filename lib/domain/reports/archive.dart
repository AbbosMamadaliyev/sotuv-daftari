import 'package:sotuv_daftari/core/date/year_month.dart';

/// The past months the Archive lists, newest first (spec §5.7): from the
/// month of the first record to the month before [current]. Months without
/// records in between are listed too — their stock carries over. The
/// [reopenedMonth] is always listed, even when its records were deleted
/// since, so it can still be closed.
List<YearMonth> archiveMonths({
  required YearMonth current,
  YearMonth? firstRecordMonth,
  YearMonth? reopenedMonth,
}) {
  final first = earliestMonth(
    current: current,
    firstRecordMonth: firstRecordMonth,
    reopenedMonth: reopenedMonth,
  );
  return [for (var m = current.previous; !m.isBefore(first); m = m.previous) m];
}

/// The first month Home's ‹ › and the Archive reach: the month of the first
/// record or the reopened month, whichever is earlier; [current] when there
/// is neither (or both are later — the device clock went back).
YearMonth earliestMonth({
  required YearMonth current,
  YearMonth? firstRecordMonth,
  YearMonth? reopenedMonth,
}) {
  var first = current;
  for (final m in [firstRecordMonth, reopenedMonth]) {
    if (m != null && m.isBefore(first)) first = m;
  }
  return first;
}
