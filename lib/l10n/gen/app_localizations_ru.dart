// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Sotuv daftari';

  @override
  String get startupErrorTitle => 'Не удалось открыть данные';

  @override
  String get startupErrorTooNew =>
      'Данные сохранены более новой версией приложения. Обновите приложение — данные в сохранности и не изменены.';

  @override
  String get startupErrorGeneric =>
      'При открытии данных произошла ошибка. Ничего не изменено. Перезапустите приложение; если ошибка повторится, обновите его.';
}
