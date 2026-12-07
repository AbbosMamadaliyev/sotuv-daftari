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

  @override
  String get dateYesterday => 'Kecha';

  @override
  String percentValue(String value) {
    return '$value%';
  }

  @override
  String savedSale(String name, String count) {
    return 'Sotildi: $name × $count';
  }

  @override
  String savedPurchase(String name, String count) {
    return 'Olindi: $name × $count';
  }

  @override
  String get undoFailedMonthClosed =>
      'Bekor qilib boʻlmadi: bu oy endi yopilgan. Yozuv saqlanib qoldi.';

  @override
  String get datePickerHint => 'Yopilgan oylarni tanlab boʻlmaydi';

  @override
  String get dueDatePickerHint => 'Mijoz qachon toʻlaydi?';

  @override
  String get actionAddAnother => 'Yana qoʻshish';

  @override
  String get actionEdit => 'Tahrirlash';

  @override
  String oversellWarning(String count) {
    return 'Omborda faqat $count bor. Baribir saqlash mumkin — sotuv «Tekshiring» deb belgilanadi.';
  }

  @override
  String get oversellNone =>
      'Omborda yoʻq. Baribir saqlash mumkin — sotuv «Tekshiring» deb belgilanadi.';

  @override
  String get fieldOwed => 'Nasiya';

  @override
  String get fieldOwedCaption => 'Mijoz keyinroq toʻlaydi';

  @override
  String get fieldCustomer => 'Mijoz';

  @override
  String get fieldDueDate => 'Toʻlov muddati';

  @override
  String get dueDateNone => 'Belgilanmagan';

  @override
  String get dueDateRemove => 'Muddatni olib tashlash';

  @override
  String get fieldPaidNow => 'Hozir toʻlandi';

  @override
  String get fieldChannel => 'Qayerda sotildi';

  @override
  String get fieldChannelHint => 'Instagram, Telegram, doʻkon…';

  @override
  String get fieldNote => 'Izoh';

  @override
  String get fieldOpeningStock => 'Boshlangʻich qoldiq';

  @override
  String get fieldOpeningStockCaption =>
      'Ilovadan oldin bor boʻlgan tovar. Qoldiqqa qoʻshiladi, «Olindi»ga kirmaydi.';

  @override
  String get fieldSupplier => 'Yetkazib beruvchi';

  @override
  String get fieldName => 'Nomi';

  @override
  String get fieldSku => 'Kod (ixtiyoriy)';

  @override
  String get fieldMinStock => 'Shuncha qolganda ogohlantirish';

  @override
  String get fieldMinStockHint => 'Masalan, 5';

  @override
  String get fieldMinStockHelp =>
      'Ogohlantirish kerak boʻlmasa, boʻsh qoldiring';

  @override
  String get pickerChange => 'Mahsulotni almashtirish';

  @override
  String get errorPickProduct => 'Mahsulotni tanlang';

  @override
  String get errorPriceMissing => 'Narxni kiriting';

  @override
  String get errorCustomerMissing => 'Mijoz ismini kiriting';

  @override
  String get errorDueBeforeSale => 'Sotuv sanasidan oldin boʻlishi mumkin emas';

  @override
  String get errorPaidNowTooLarge => 'Jami summadan koʻp';

  @override
  String get errorMonthClosed =>
      'Bu sana yopilgan oyda. Boshqa sanani tanlang.';

  @override
  String get errorFutureDate => 'Sana kelajakda boʻlishi mumkin emas.';

  @override
  String get errorProductArchived => 'Bu mahsulot arxivda. Avval uni tiklang.';

  @override
  String get errorNotFound => 'Bu endi mavjud emas.';

  @override
  String get errorNameTaken => 'Bu nomli mahsulot allaqachon bor.';

  @override
  String get errorNameArchived => 'Bu nom arxivdagi mahsulotniki.';

  @override
  String get errorNameEmpty => 'Nomini kiriting';

  @override
  String get errorWholeNumber => 'Butun son kiriting';

  @override
  String get errorSaveGeneric =>
      'Saqlab boʻlmadi. Maydonlarni tekshirib, qayta urinib koʻring.';

  @override
  String get errorSaveFailed =>
      'Xotira xatosi: hech narsa saqlanmadi. Qayta urinib koʻring.';

  @override
  String get productsSearchHint => 'Mahsulot qidirish';

  @override
  String get filterActive => 'Faol';

  @override
  String get filterArchived => 'Arxivdagilar';

  @override
  String productCostShort(String amount) {
    return 'tannarx $amount';
  }

  @override
  String productPriceShort(String amount) {
    return 'sotuv $amount';
  }

  @override
  String productMarginShort(String percent) {
    return 'foyda $percent';
  }

  @override
  String get productNewTitle => 'Yangi mahsulot';

  @override
  String get productEditTitle => 'Mahsulotni tahrirlash';

  @override
  String productSavedMessage(String name) {
    return 'Qoʻshildi: $name';
  }

  @override
  String get productArchive => 'Arxivga oʻtkazish';

  @override
  String get productRestore => 'Tiklash';

  @override
  String get productDelete => 'Mahsulotni oʻchirish';

  @override
  String get productArchivedBanner =>
      'Bu mahsulot arxivda: yozishda taklif qilinmaydi.';

  @override
  String productArchivedMessage(String name) {
    return 'Arxivga oʻtkazildi: $name';
  }

  @override
  String productRestoredMessage(String name) {
    return 'Tiklandi: $name';
  }

  @override
  String productDeletedMessage(String name) {
    return 'Oʻchirildi: $name';
  }

  @override
  String get statInStock => 'Qoldiq';

  @override
  String get statStockValue => 'Qoldiq qiymati';

  @override
  String get statAverageCost => 'Oʻrtacha tannarx';

  @override
  String get statLastSalePrice => 'Oxirgi sotuv narxi';

  @override
  String get statProfitPerPiece => '1 donadan foyda';

  @override
  String lowStockAt(String count) {
    return 'Ogohlantirish: $count';
  }

  @override
  String get sectionHistory => 'Tarix';

  @override
  String get historyEmpty => 'Hali yozuv yoʻq';

  @override
  String get historyReturn => 'Qaytarish';

  @override
  String get historyAdjustment => 'Qoldiqni tuzatish';

  @override
  String get reasonCountCorrection => 'qayta sanash';

  @override
  String get reasonDamaged => 'shikastlangan';

  @override
  String get reasonLost => 'yoʻqolgan';

  @override
  String get reasonGift => 'sovgʻa';

  @override
  String get reasonOther => 'boshqa';

  @override
  String get homeProfitCaption => 'Sotuvdan sotilgan tovar tannarxi ayirilgan';

  @override
  String homeProfitCaptionCorrections(String amount) {
    return 'Sotuv − tannarx, qoldiq tuzatishlari bilan: $amount';
  }

  @override
  String statSalesReturns(String amount) {
    return 'Qaytarilgan: $amount';
  }

  @override
  String get sectionMonthRecords => 'Oy yozuvlari';

  @override
  String get actionSeeAll => 'Hammasi';

  @override
  String get todayEmpty => 'Bugun hali yozuv yoʻq';

  @override
  String get homeEmptyTitle => 'Daftaringiz boʻsh';

  @override
  String get homeEmptyBody =>
      'Xarid yoki sotuvni yozing — foyda, qoldiq va nasiyalar oʻzi hisoblanadi.';

  @override
  String get monthEmpty => 'Bu oyda yozuv yoʻq';

  @override
  String get historySearchHint => 'Mahsulot, mijoz yoki izoh';

  @override
  String get filterType => 'Turi';

  @override
  String get filterMonth => 'Oy';

  @override
  String get filterAllTypes => 'Barcha turlar';

  @override
  String get filterAllProducts => 'Barcha mahsulotlar';

  @override
  String get filterAllTime => 'Butun davr';

  @override
  String get filterNeedsReview => 'Tekshirish kerak';

  @override
  String get recordPayment => 'Toʻlov';

  @override
  String recordOwedBy(String name) {
    return 'Nasiya: $name';
  }

  @override
  String get editSaleTitle => 'Sotuvni tahrirlash';

  @override
  String get editPurchaseTitle => 'Xaridni tahrirlash';

  @override
  String get actionDelete => 'Oʻchirish';

  @override
  String get changesSaved => 'Oʻzgarishlar saqlandi';

  @override
  String get undoFailed =>
      'Bekor qilib boʻlmadi: yozuv oʻshandan beri oʻzgargan.';

  @override
  String get errorSaleBelowReturned =>
      'Bu sotuvdan qaytarilgan dona bor: miqdor undan kam boʻlolmaydi.';

  @override
  String get errorSaleAfterLinked =>
      'Bu sotuvga toʻlov yoki qaytarish bogʻlangan: sanasi ulardan keyin boʻlolmaydi.';

  @override
  String get recordLocked =>
      'Bu oy yopilgan: yozuvlarini oʻzgartirib boʻlmaydi.';

  @override
  String recordDeleted(String what) {
    return 'Oʻchirildi: $what';
  }

  @override
  String recordDeletedWithLinked(String what) {
    return 'Oʻchirildi: $what (toʻlov va qaytarishlari bilan)';
  }

  @override
  String get errorDeleteClosed =>
      'Oʻchirib boʻlmaydi: yozuv yoki unga bogʻliq yozuv yopilgan oyda.';

  @override
  String get errorDeleteFailed => 'Oʻchirib boʻlmadi. Qaytadan urinib koʻring.';

  @override
  String get categoryDelivery => 'Yetkazib berish';

  @override
  String get categoryPackaging => 'Qadoqlash';

  @override
  String get categoryAds => 'Reklama';

  @override
  String get categoryMarketplaceFee => 'Marketpleys komissiyasi';

  @override
  String get categoryRent => 'Ijara';

  @override
  String get categoryOther => 'Boshqa';

  @override
  String monthOpenUntil(String date) {
    return '${date}gacha ochiq';
  }

  @override
  String get monthReopenedStatus => 'Oʻzgartirish uchun ochiq';

  @override
  String get monthReopenedBanner =>
      'Bu oy oʻzgartirish uchun ochilgan. Ishingiz tugagach, yoping.';

  @override
  String get closeMonthAction => 'Oyni yopish';

  @override
  String reopenMonthClosesOther(String month) {
    return '$month yana yopiladi.';
  }

  @override
  String get archiveEmptyTitle => 'Oʻtgan oylar hali yoʻq';

  @override
  String get archiveEmptyBody =>
      'Oy tugagach, uning hisobi shu yerda saqlanadi.';
}
