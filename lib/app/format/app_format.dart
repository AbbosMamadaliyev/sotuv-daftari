import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/core/money/money_formatter.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Display formatting for screens: money in the app currency, pieces,
/// percents and record dates, all in the current app language.
final class AppFormat {
  AppFormat._(this.l10n, this._money);

  factory AppFormat.of(BuildContext context, BookData data) {
    final l10n = AppLocalizations.of(context);
    return AppFormat._(
      l10n,
      MoneyFormatter(
        localeName: l10n.localeName,
        symbol: data.settings.currencySymbol,
        alwaysShowDecimals: data.currency.alwaysShowDecimals,
        wholeUnits: !data.currency.allowsDecimals,
      ),
    );
  }

  final AppLocalizations l10n;
  final MoneyFormatter _money;

  String get currencySymbol => _money.symbol;

  /// "1 500 000 soʻm".
  String money(Money amount) => _money.format(amount);

  /// "1 500 000".
  String moneyNumber(Money amount) => _money.formatNumber(amount);

  /// "1 200" with locale grouping, "−3" for negatives.
  String count(int value) {
    final digits = groupDigits(value.abs().toString(), _money.groupSeparator);
    return value < 0 ? '${MoneyFormatter.minusSign}$digits' : digits;
  }

  /// "12 dona".
  String pieces(int value) => l10n.piecesCount(count(value));

  /// "+12 dona" / "−3 dona" for stock movements.
  String piecesDelta(int value) =>
      value > 0 ? '+${pieces(value)}' : pieces(value);

  /// "33%" / "−5 %" as the language writes it.
  String percent(int value) => l10n.percentValue(count(value));

  /// "5 dekabr" — a day of this year, never "Today".
  String dayMonth(CalendarDate date) =>
      DateFormat('d MMMM', l10n.localeName).format(date.toLocalDateTime());

  /// "Today", "Yesterday", "5 dekabr", or "5 dekabr 2025" in another year.
  String date(CalendarDate date, CalendarDate today) {
    if (date == today) return l10n.dateToday;
    if (date == today.addDays(-1)) return l10n.dateYesterday;
    return calendarDate(date, today);
  }

  /// "5 dekabr", or "5 dekabr 2025" in another year — never "Today", for
  /// text that puts the date mid-sentence.
  String calendarDate(CalendarDate date, CalendarDate today) {
    final pattern = date.year == today.year ? 'd MMMM' : 'd MMMM y';
    return DateFormat(pattern, l10n.localeName).format(date.toLocalDateTime());
  }

  /// "Today, 14:05", "5 December, 14:05" or "5 December 2025, 14:05" — an
  /// instant in the phone's time zone.
  String dateTime(DateTime instant, CalendarDate today) {
    final local = instant.toLocal();
    final time = DateFormat.Hm(l10n.localeName).format(local);
    return '${date(CalendarDate.fromDateTime(local), today)}, $time';
  }

  /// "Owed since 3 December" / "Owed since today".
  String owedSince(CalendarDate since, CalendarDate today) => since == today
      ? l10n.owedSinceToday
      : l10n.owedSince(calendarDate(since, today));
}
