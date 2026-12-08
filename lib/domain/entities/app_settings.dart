import 'package:equatable/equatable.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';

/// App-wide settings, one row (spec §3).
final class AppSettings extends Equatable {
  const AppSettings({
    required this.currencyCode,
    required this.currencySymbol,
    this.languageCode,
    this.lastBackupAt,
    this.reopenedMonth,
    this.remindersEnabled = true,
    this.onboardingDone = false,
  });

  final String currencyCode;
  final String currencySymbol;

  /// `uz` / `ru`; `null` = the default, Uzbek (spec §11).
  final String? languageCode;

  /// UTC.
  final DateTime? lastBackupAt;

  /// The one past month the user reopened for editing (spec §4.7.7).
  final YearMonth? reopenedMonth;
  final bool remindersEnabled;
  final bool onboardingDone;

  @override
  List<Object?> get props => [
    currencyCode,
    currencySymbol,
    languageCode,
    lastBackupAt,
    reopenedMonth,
    remindersEnabled,
    onboardingDone,
  ];
}
