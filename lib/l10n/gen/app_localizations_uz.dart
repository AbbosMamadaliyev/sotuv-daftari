// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class AppLocalizationsUz extends AppLocalizations {
  AppLocalizationsUz([String locale = 'uz']) : super(locale);

  @override
  String get appTitle => 'Sotuv daftari';

  @override
  String get startupErrorTitle => 'Maʼlumotlarni ochib boʻlmadi';

  @override
  String get startupErrorTooNew =>
      'Maʼlumotlaringiz ilovaning yangiroq versiyasida saqlangan. Ilovani yangilang — maʼlumotlaringiz joyida, hech narsa oʻzgarmadi.';

  @override
  String get startupErrorGeneric =>
      'Maʼlumotlarni ochishda xatolik yuz berdi. Hech narsa oʻzgarmadi. Ilovani qayta ishga tushiring; yana takrorlansa, ilovani yangilang.';
}
