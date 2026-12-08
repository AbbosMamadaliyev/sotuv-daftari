import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/domain/entities/app_settings.dart';
import 'package:sotuv_daftari/domain/entities/currency.dart';

/// The single settings row (spec §3). Methods throw `WriteRejected` when a
/// rule is broken.
abstract interface class SettingsRepository {
  Stream<AppSettings> watch();
  Future<AppSettings> load();

  /// Symbol and format only — stored amounts never change (spec §9).
  Future<void> setCurrency(AppCurrency currency, String symbol);

  /// `uz` / `ru`, or `null` for the default, Uzbek (spec §11).
  Future<void> setLanguage(String? languageCode);
  Future<void> setRemindersEnabled({required bool enabled});
  Future<void> completeOnboarding();

  /// [at] is stored in UTC.
  Future<void> markBackedUp(DateTime at);

  /// Reopens a closed month; closes any other reopened month (spec §4.7.7,
  /// §4.7.12). Rejects a month that isn't closed (`monthNotLocked`).
  Future<void> reopenMonth(YearMonth month);

  /// Closes the reopened month again (no-op when none is open).
  Future<void> closeReopenedMonth();
}
