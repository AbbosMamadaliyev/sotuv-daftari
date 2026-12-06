import 'package:intl/intl.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';

/// "Dekabr 2026" / "Декабрь 2026".
///
/// Uses the stand-alone month form (`LLLL`), which is nominative in Russian,
/// and capitalizes the first letter because CLDR month names are lower-case in
/// Russian. Date symbols for [localeName] must already be loaded (in the app
/// the `flutter_localizations` delegates do this).
String formatMonthTitle(YearMonth month, String localeName) {
  final text = DateFormat(
    'LLLL y',
    localeName,
  ).format(DateTime(month.year, month.month));
  return capitalizeFirst(text);
}

/// Upper-cases the first character (code point) of [text].
String capitalizeFirst(String text) {
  if (text.isEmpty) return text;
  final first = String.fromCharCode(text.runes.first);
  return first.toUpperCase() + text.substring(first.length);
}
