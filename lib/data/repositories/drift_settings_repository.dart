import 'package:drift/drift.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/data/db/app_database.dart';
import 'package:sotuv_daftari/data/db/mappers.dart';
import 'package:sotuv_daftari/data/repositories/write_support.dart';
import 'package:sotuv_daftari/domain/entities/app_settings.dart';
import 'package:sotuv_daftari/domain/entities/currency.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';
import 'package:sotuv_daftari/domain/rules/month_lock.dart';
import 'package:sotuv_daftari/domain/rules/write_rules.dart';

/// Longest accepted currency symbol.
const int maxCurrencySymbolLength = 8;

/// Languages the app ships (spec §11).
const Set<String> supportedLanguageCodes = {'uz', 'ru'};

final class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  @override
  Stream<AppSettings> watch() =>
      _db.select(_db.appSettingsTable).watchSingle().map((r) => r.toEntity());

  @override
  Future<AppSettings> load() async =>
      (await _db.select(_db.appSettingsTable).getSingle()).toEntity();

  @override
  Future<void> setCurrency(AppCurrency currency, String symbol) async {
    final clean = cleanLine(symbol);
    if (clean == null || clean.length > maxCurrencySymbolLength) {
      throw const WriteRejected(WriteRejection.invalidSetting);
    }
    await _write(
      AppSettingsTableCompanion(
        currencyCode: Value(currency.code),
        currencySymbol: Value(clean),
      ),
    );
  }

  /// A currency sign written in a language ("soʻm" / "сум") follows the new
  /// language; any other sign (e.g. from an old backup) is kept.
  @override
  Future<void> setLanguage(String? languageCode) async {
    if (languageCode != null &&
        !supportedLanguageCodes.contains(languageCode)) {
      throw const WriteRejected(WriteRejection.invalidSetting);
    }
    await _db.transaction(() async {
      final current = await load();
      final currency = AppCurrency.fromCode(current.currencyCode);
      final followsLanguage =
          currency != null &&
          supportedLanguageCodes.any(
            (code) => currency.defaultSymbol(code) == current.currencySymbol,
          );
      await _write(
        AppSettingsTableCompanion(
          languageCode: Value(languageCode),
          currencySymbol: followsLanguage
              ? Value(currency.defaultSymbol(languageCode ?? 'uz'))
              : const Value.absent(),
        ),
      );
    });
  }

  @override
  Future<void> setRemindersEnabled({required bool enabled}) =>
      _write(AppSettingsTableCompanion(remindersEnabled: Value(enabled)));

  @override
  Future<void> completeOnboarding() =>
      _write(const AppSettingsTableCompanion(onboardingDone: Value(true)));

  @override
  Future<void> markBackedUp(DateTime at) =>
      _write(AppSettingsTableCompanion(lastBackupAt: Value(at.toUtc())));

  @override
  Future<void> reopenMonth(YearMonth month) => _db.transaction(() async {
    final context = await _db.loadWriteContext(_clock);
    if (!canReopen(
      month,
      context.today,
      reopenedMonth: context.reopenedMonth,
    )) {
      throw const WriteRejected(WriteRejection.monthNotLocked);
    }
    await _write(AppSettingsTableCompanion(reopenedMonth: Value(month)));
  });

  @override
  Future<void> closeReopenedMonth() =>
      _write(const AppSettingsTableCompanion(reopenedMonth: Value(null)));

  Future<void> _write(AppSettingsTableCompanion changes) =>
      _db.update(_db.appSettingsTable).write(changes);
}
