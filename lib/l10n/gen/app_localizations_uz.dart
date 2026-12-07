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

  @override
  String get actionSave => 'Saqlash';

  @override
  String get actionUndo => 'Bekor qilish';

  @override
  String get actionCancel => 'Bekor qilish';

  @override
  String get actionClose => 'Yopish';

  @override
  String get actionClear => 'Tozalash';

  @override
  String get actionAddRecord => 'Yozuv qoʻshish';

  @override
  String get savedMessage => 'Saqlandi';

  @override
  String get loadingLabel => 'Yuklanmoqda…';

  @override
  String get searchHint => 'Qidirish';

  @override
  String get tabHome => 'Asosiy';

  @override
  String get tabProducts => 'Mahsulotlar';

  @override
  String get tabArchive => 'Arxiv';

  @override
  String get tabMore => 'Boshqa';

  @override
  String get recordSold => 'Sotildi';

  @override
  String get recordBought => 'Olindi';

  @override
  String get recordExpense => 'Xarajat';

  @override
  String get statProfit => 'Foyda';

  @override
  String get statLoss => 'Zarar';

  @override
  String get statSales => 'Sotuv';

  @override
  String get statBought => 'Olindi';

  @override
  String get statExpenses => 'Xarajat';

  @override
  String get statNetProfit => 'Sof foyda';

  @override
  String get statStockLeft => 'Qoldiq';

  @override
  String get statOwedToMe => 'Nasiya';

  @override
  String piecesCount(String count) {
    return '$count dona';
  }

  @override
  String inStockCount(String count) {
    return 'Qoldiq: $count';
  }

  @override
  String needsReviewBanner(int count) {
    return '$count ta sotuvni tekshirish kerak';
  }

  @override
  String get needsReviewMark => 'Tekshiring';

  @override
  String get lowStockMark => 'Kam qoldi';

  @override
  String get monthClosed => 'Oy yopilgan';

  @override
  String get monthPrevious => 'Oldingi oy';

  @override
  String get monthNext => 'Keyingi oy';

  @override
  String get fieldProduct => 'Mahsulot';

  @override
  String get fieldQuantity => 'Soni';

  @override
  String get fieldPrice => 'Narxi (1 dona)';

  @override
  String get fieldDate => 'Sana';

  @override
  String get fieldMore => 'Koʻproq';

  @override
  String get fieldTotal => 'Jami';

  @override
  String get dateToday => 'Bugun';

  @override
  String get quantityDecrease => 'Kamaytirish';

  @override
  String get quantityIncrease => 'Koʻpaytirish';

  @override
  String get amountInvalid => 'Summani tekshiring';

  @override
  String get pickerRecent => 'Oxirgilar';

  @override
  String pickerAddNew(String name) {
    return '«$name» — yangi mahsulot qoʻshish';
  }

  @override
  String pickerRestore(String name) {
    return '«$name»ni arxivdan tiklash';
  }

  @override
  String get pickerNoResults => 'Hech narsa topilmadi';

  @override
  String get emptyProductsTitle => 'Hali mahsulot yoʻq';

  @override
  String get emptyProductsBody =>
      'Birinchi mahsulotni qoʻshing yoki shunchaki xaridni yozing — mahsulot shu yerning oʻzida qoʻshiladi.';

  @override
  String get emptyProductsAction => 'Mahsulot qoʻshish';

  @override
  String reopenMonthTitle(String month) {
    return '$month oʻzgartirish uchun ochilsinmi?';
  }

  @override
  String get reopenMonthBody =>
      'Undan keyingi oylarning raqamlari oʻzgarishi mumkin.';

  @override
  String get reopenMonthConfirm => 'Oyni ochish';
}
