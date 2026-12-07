// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Sotuv daftari';

  @override
  String get startupErrorTitle => 'Couldn\'t open your data';

  @override
  String get startupErrorTooNew =>
      'Your data was saved by a newer version of the app. Update the app — your data is safe and was not changed.';

  @override
  String get startupErrorGeneric =>
      'Something went wrong while opening your data. Nothing was changed. Restart the app; if this happens again, update it.';
}
