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

  @override
  String get sectionExpenses => 'Xarajatlar';

  @override
  String get sectionOwed => 'Nasiyalar';

  @override
  String get sectionSettings => 'Sozlamalar';

  @override
  String get settingsReminders => 'Qarz eslatmalari';

  @override
  String get settingsRemindersCaption =>
      'Toʻlov muddatidan bir kun oldin va shu kuni, soat 9:00 atrofida';

  @override
  String get settingsLanguage => 'Til';

  @override
  String get remindersBlocked =>
      'Telefon sozlamalarida bu ilova bildirishnomalari oʻchirilgan — eslatmalar chiqmaydi.';

  @override
  String get remindersOpenPhoneSettings => 'Sozlamalarni ochish';

  @override
  String get reminderChannelName => 'Qarz eslatmalari';

  @override
  String get reminderChannelDescription =>
      'Mijozlar toʻlov muddati haqida eslatmalar';

  @override
  String reminderTitleTomorrow(String name) {
    return '$name: toʻlov muddati ertaga';
  }

  @override
  String reminderTitleToday(String name) {
    return '$name: toʻlov muddati bugun';
  }

  @override
  String reminderBody(String amount) {
    return 'Qarzi $amount. Koʻrish uchun bosing.';
  }

  @override
  String get dueDateReminderCaption =>
      'Eslatma: bir kun oldin va shu kuni, soat 9:00 atrofida';

  @override
  String get dueDateRemindersOff => 'Eslatmalar Sozlamalarda oʻchirilgan';

  @override
  String get dueDateRemindersBlocked =>
      'Telefon sozlamalarida bildirishnomalar oʻchirilgan';

  @override
  String recordSaved(String what) {
    return 'Saqlandi: $what';
  }

  @override
  String get fieldAmount => 'Summa';

  @override
  String get fieldAmountPaid => 'Toʻlangan summa';

  @override
  String get fieldCategory => 'Toifa';

  @override
  String get fieldReason => 'Sabab';

  @override
  String get errorAmountMissing => 'Summani kiriting';

  @override
  String get quickAddAlso => 'Yana yozish';

  @override
  String get otherExpense => 'Xarajat';

  @override
  String get otherPayment => 'Qarz toʻlovi';

  @override
  String get otherReturn => 'Qaytarish';

  @override
  String get saleAlso => 'Bu sotuv uchun';

  @override
  String get saleReturnGoods => 'Tovarni qaytarish';

  @override
  String get saleRecordPayment => 'Toʻlovni yozish';

  @override
  String saleReturnedCount(String count) {
    return '$count qaytarilgan';
  }

  @override
  String get expenseNewTitle => 'Yangi xarajat';

  @override
  String get expenseEditTitle => 'Xarajatni tahrirlash';

  @override
  String get expenseAddAction => 'Xarajat qoʻshish';

  @override
  String get expenseCategoriesAction => 'Toifalar';

  @override
  String get expenseCategoriesTitle => 'Xarajat toifalari';

  @override
  String get expensesMonthTotal => 'Oy boʻyicha jami';

  @override
  String get expensesEmptyTitle => 'Bu oyda xarajat yoʻq';

  @override
  String get expensesEmptyBody =>
      'Yetkazish, qadoq, reklama, ijara — ular oylik sof foydani kamaytiradi.';

  @override
  String get errorCategoryMissing => 'Toifani tanlang';

  @override
  String get errorCategoryArchived => 'Bu toifa arxivda. Boshqasini tanlang.';

  @override
  String get errorLastActiveCategory => 'Kamida bitta toifa faol qolishi kerak';

  @override
  String get categoryNewTitle => 'Yangi toifa';

  @override
  String get categoryEditTitle => 'Toifani tahrirlash';

  @override
  String get categoryAddAction => 'Toifa qoʻshish';

  @override
  String get owedEmptyTitle => 'Hech kim qarzdor emas';

  @override
  String get owedEmptyBody =>
      'Nasiya sotuvlar va ularning toʻlovlari shu yerda koʻrinadi.';

  @override
  String get owedCustomersHeader => 'Mijozlar';

  @override
  String get statOverdue => 'Muddati oʻtgan';

  @override
  String get statOverpaid => 'Ortiqcha toʻlangan';

  @override
  String owedSince(String date) {
    return '${date}dan beri';
  }

  @override
  String get owedSinceToday => 'Bugundan beri';

  @override
  String owedPayBy(String date) {
    return 'Muddat: $date';
  }

  @override
  String owedOverdueSince(String date) {
    return 'Muddati oʻtdi: $date';
  }

  @override
  String owedOverpaid(String amount) {
    return 'Ortiqcha toʻlangan: $amount';
  }

  @override
  String owedOfTotal(String amount) {
    return 'jami $amount';
  }

  @override
  String get overpaidHint => 'Qaytarishdan keyin tovar narxidan koʻp toʻlangan';

  @override
  String get customerOwes => 'Qarzi';

  @override
  String get customerSalesHeader => 'Nasiya sotuvlar';

  @override
  String get customerPaymentsHeader => 'Toʻlovlar';

  @override
  String get customerPaidUpTitle => 'Hammasi toʻlangan';

  @override
  String get customerPaidUpBody =>
      'Hozir qarz yoʻq. Sotuvlar va toʻlovlar Tarixda qoladi.';

  @override
  String get recordPaymentAction => 'Toʻlovni yozish';

  @override
  String get customerPickerTitle => 'Kim toʻlayapti?';

  @override
  String get customerSearchHint => 'Mijoz ismi';

  @override
  String paymentFromTitle(String name) {
    return 'Toʻlov: $name';
  }

  @override
  String get paymentEditTitle => 'Toʻlovni tahrirlash';

  @override
  String get paymentStillOwed => 'Qolgan qarz';

  @override
  String get paymentOwedWithout => 'Bu toʻlovsiz qarz';

  @override
  String get paymentDatePickerHint =>
      'Sotuvdan oldin emas; yopilgan oylarni tanlab boʻlmaydi';

  @override
  String errorPaymentTooLarge(String amount) {
    return 'Qarzdan koʻp ($amount)';
  }

  @override
  String get errorPaymentTooLargeNow => 'Toʻlov hozirgi qarzdan koʻp';

  @override
  String get errorPaymentBeforeSale =>
      'Toʻlov sotuv sanasidan oldin boʻlishi mumkin emas';

  @override
  String get errorSaleNotOwed => 'Bu sotuv nasiya emas';

  @override
  String get errorNothingOwedOnDate => 'Bu sanada qarz boʻlmagan';

  @override
  String get lumpSumHint => 'Avval eng eski qarzlarga yoziladi';

  @override
  String lumpSumCapped(String amount) {
    return 'Bu qarzdan koʻp. $amount yoziladi.';
  }

  @override
  String get returnNewTitle => 'Tovarni qaytarish';

  @override
  String get returnEditTitle => 'Qaytarishni tahrirlash';

  @override
  String returnQuantityLabel(String count) {
    return 'Qaytgan dona (${count}gacha)';
  }

  @override
  String get returnValueLabel => 'Sotilgan narxi';

  @override
  String returnReducesDebt(String name) {
    return 'Qarzni kamaytiradi: $name';
  }

  @override
  String get returnDatePickerHint =>
      'Sotuvdan oldin emas; yopilgan oylarni tanlab boʻlmaydi';

  @override
  String get salePickerTitle => 'Qaysi sotuv?';

  @override
  String get salePickerMore =>
      'Eskiroq sotuvlar: mahsulot yoki mijoz boʻyicha qidiring';

  @override
  String get errorNothingToReturn => 'Bu sotuvning barcha donalari qaytarilgan';

  @override
  String errorReturnTooMany(String count) {
    return 'Koʻpi bilan $count qaytarish mumkin';
  }

  @override
  String get errorReturnTooManyNow => 'Qaytarish mumkin boʻlgan donadan koʻp';

  @override
  String get errorReturnBeforeSale =>
      'Qaytarish sotuv sanasidan oldin boʻlishi mumkin emas';

  @override
  String get errorReturnSaleChanged =>
      'Qaytarishni boshqa sotuvga koʻchirib boʻlmaydi';

  @override
  String get productCorrectStock => 'Qoldiqni tuzatish';

  @override
  String get adjustmentNewTitle => 'Qoldiqni tuzatish';

  @override
  String get adjustmentEditTitle => 'Tuzatishni tahrirlash';

  @override
  String inStockOn(String date, String count) {
    return 'Qoldiq ($date): $count';
  }

  @override
  String get adjustmentCountedLabel => 'Sanalgan dona';

  @override
  String get adjustmentRemovedLabel => 'Chiqib ketgan dona';

  @override
  String get adjustmentChangeLabel => 'Oʻzgarish';

  @override
  String get adjustmentNoChange => 'Oʻzgarish yoʻq';

  @override
  String adjustmentLossValue(String amount) {
    return 'Tannarx boʻyicha $amount zarar';
  }

  @override
  String adjustmentGainValue(String amount) {
    return 'Tannarx boʻyicha $amount qoʻshiladi';
  }

  @override
  String adjustmentMoreThanStock(String count) {
    return 'Bu sanada omborda faqat $count. Baribir saqlash mumkin.';
  }

  @override
  String get adjustmentNoStock =>
      'Bu sanada omborda hech narsa yoʻq. Baribir saqlash mumkin — qoldiq noldan pastga tushadi.';

  @override
  String get adjustmentOpeningHint =>
      'Bu mahsulot hech qachon olinmagan, tannarxi yoʻq. Oldindan bor tovar uchun: Olindi → Boshlangʻich qoldiq.';

  @override
  String get errorAdjustmentNoChange =>
      'Bu qoldiq bilan bir xil — tuzatadigan narsa yoʻq';

  @override
  String get sectionBackup => 'Zaxira nusxa';

  @override
  String get backupIntro =>
      'Yozuvlaringiz faqat shu telefonda saqlanadi. Zaxira nusxani Telegram, Google Drive yoki pochtaga saqlab qoʻying: u bilan yangi telefonga oʻtasiz yoki hammasini qaytarasiz.';

  @override
  String get backupLastLabel => 'Oxirgi zaxira nusxa';

  @override
  String get backupNever => 'Hech qachon';

  @override
  String get backupSave => 'Zaxira nusxa olish';

  @override
  String get backupRestore => 'Fayldan tiklash';

  @override
  String get backupShareTitle => 'Sotuv daftari zaxira nusxasi';

  @override
  String get backupSaved => 'Zaxira nusxa saqlandi';

  @override
  String get backupSaveFailed =>
      'Zaxira nusxa olinmadi. Qaytadan urinib koʻring.';

  @override
  String get backupNotBackup =>
      'Bu fayl Sotuv daftari zaxira nusxasi emas. «sotuv-daftari-backup-…» nomli faylni tanlang. Hech narsa oʻzgarmadi.';

  @override
  String get backupTooNew =>
      'Bu zaxira nusxa ilovaning yangiroq versiyasida olingan. Ilovani yangilab, qaytadan urinib koʻring. Hech narsa oʻzgarmadi.';

  @override
  String get backupDamaged =>
      'Bu zaxira fayl buzilgan, uni tiklab boʻlmaydi. Hech narsa oʻzgarmadi.';

  @override
  String get backupRestoreFailed =>
      'Tiklab boʻlmadi. Maʼlumotlaringiz oʻzgarmadi.';

  @override
  String get backupSafetyCopyFailed =>
      'Hozirgi maʼlumotlarning nusxasini saqlab boʻlmadi, shuning uchun hech narsa tiklanmadi. Telefonda joy boʻshatib, qaytadan urinib koʻring.';

  @override
  String get backupSafetyCopyRow => 'Oxirgi tiklashdan oldingi maʼlumotlar';

  @override
  String get backupSafetyCopyUnreadable => 'Bu nusxani oʻqib boʻlmadi.';

  @override
  String get restoreTitle => 'Shu zaxira nusxa tiklansinmi?';

  @override
  String get restorePutBackTitle => 'Oldingi maʼlumotlar qaytarilsinmi?';

  @override
  String get restoreSavedAt => 'Saqlangan';

  @override
  String get restoreRecords => 'Yozuvlar';

  @override
  String get restoreDates => 'Sanalar';

  @override
  String restoreDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get restoreCurrency => 'Valyuta';

  @override
  String get restoreReplaceWarning =>
      'Bu telefondagi mahsulotlar va yozuvlar shu nusxa bilan almashtiriladi. Ularning nusxasi telefonda qoladi — keyin qaytarish mumkin.';

  @override
  String get restoreAction => 'Tiklash';

  @override
  String get restoredMessage => 'Zaxira nusxa tiklandi';

  @override
  String get restoredPutBackMessage => 'Oldingi maʼlumotlar qaytarildi';

  @override
  String get backupNudgeNever =>
      'Hali zaxira nusxa yoʻq: yozuvlaringiz faqat shu telefonda';

  @override
  String backupNudgeDays(int days) {
    return 'Oxirgi zaxira nusxa: $days kun oldin';
  }

  @override
  String get sectionExport => 'Excelga eksport';

  @override
  String get exportIntro =>
      'Bir oylik yozuvlar Excel yoki Google Sheets uchun jadval (CSV) koʻrinishida.';

  @override
  String exportRecordCount(int count) {
    return '$count ta yozuv';
  }

  @override
  String get exportEmptyTitle => 'Hali eksport qilinadigan narsa yoʻq';

  @override
  String get exportEmptyBody => 'Yozuvlari bor oylar shu yerda chiqadi.';

  @override
  String get exportFailed => 'Fayl tayyorlanmadi. Qaytadan urinib koʻring.';

  @override
  String exportShareTitle(String month) {
    return 'Sotuv daftari — $month';
  }

  @override
  String csvTitle(String month, String currency) {
    return 'Sotuv daftari — $month ($currency)';
  }

  @override
  String get csvCostOfSold => 'Sotilgan tovar tannarxi';

  @override
  String get csvStockCorrections => 'Qoldiq tuzatishlari';

  @override
  String get csvType => 'Turi';

  @override
  String get csvCode => 'Kod';

  @override
  String get csvPrice => 'Narxi';

  @override
  String get csvCost => 'Tannarx';

  @override
  String get csvCustomerOrSupplier => 'Mijoz / yetkazib beruvchi';

  @override
  String get csvPayment => 'Toʻlov';

  @override
  String get csvPaid => 'Toʻlangan';

  @override
  String get actionContinue => 'Davom etish';

  @override
  String get onboardingTagline =>
      'Nima olib, nima sotganingizni yozing — foyda, qoldiq va qarzlarni ilova hisoblaydi.';

  @override
  String get onboardingLanguageTitle => 'Tilni tanlang';

  @override
  String get onboardingRestoreCaption => 'Boshqa telefondan oʻtyapsizmi?';

  @override
  String get onboardingRestore => 'Zaxira nusxadan tiklash';

  @override
  String get onboardingCurrencyTitle => 'Qaysi valyutada savdo qilasiz?';

  @override
  String get onboardingCurrencyBody =>
      'Summalar shu belgi bilan koʻrsatiladi. Keyin Sozlamalarda oʻzgartirsa boʻladi.';

  @override
  String get onboardingProductTitle => 'Birinchi mahsulotni qoʻshing';

  @override
  String get onboardingProductBody =>
      'Buni oʻtkazib yuborsa ham boʻladi: mahsulotni xarid yoki sotuvni yozayotganda ham qoʻshish mumkin.';

  @override
  String get onboardingProductName => 'Mahsulot nomi';

  @override
  String get onboardingOpeningHint =>
      'Tovaringiz allaqachon bormi? Uni + → Olindi → Koʻproq → «Boshlangʻich qoldiq» bilan yozing: qoldiqqa qoʻshiladi, oyning «Olindi»siga kirmaydi.';

  @override
  String get onboardingStart => 'Boshlash';

  @override
  String get currencyUzs => 'Oʻzbek soʻmi';

  @override
  String get currencyUsd => 'AQSh dollari';

  @override
  String get currencyEur => 'Yevro';

  @override
  String get currencyRub => 'Rossiya rubli';

  @override
  String get currencyKzt => 'Qozogʻiston tengesi';

  @override
  String get currencyKgs => 'Qirgʻiziston somi';

  @override
  String get currencyTjs => 'Tojikiston somonisi';

  @override
  String get currencyTry => 'Turkiya lirasi';

  @override
  String get settingsCurrency => 'Valyuta';

  @override
  String get settingsCurrencyWarning =>
      'Faqat summalar yonidagi belgi oʻzgaradi. Kiritilgan summalar oʻzgarmaydi — hech narsa konvertatsiya qilinmaydi.';

  @override
  String get settingsAbout => 'Ilova haqida';

  @override
  String get settingsPrivacy => 'Maxfiylik siyosati';

  @override
  String aboutVersion(String version) {
    return 'Versiya $version';
  }

  @override
  String get aboutOffline =>
      'Yozuvlaringiz shu telefonda qoladi. Hisob, internet va reklama yoʻq.';

  @override
  String get aboutLicenses => 'Litsenziyalar';

  @override
  String get privacyIntro =>
      'Sotuv daftari hisobsiz va internetsiz ishlaydi. Bu sahifa maʼlumotlaringiz bilan nima boʻlishini tushuntiradi.';

  @override
  String get privacyDataTitle => 'Ilova nimani saqlaydi';

  @override
  String get privacyDataBody =>
      'Siz kiritgan mahsulotlar, xaridlar, sotuvlar (siz yozgan mijoz ismlari bilan), xarajatlar, qarzlar va sozlamalar. Ular faqat shu telefonda, ilovaning oʻz xotirasida saqlanadi.';

  @override
  String get privacyNoCollectTitle => 'Ilova nima qilmaydi';

  @override
  String get privacyNoCollectBody =>
      'Maʼlumotlaringizni hech qayerga yubormaydi. Serveri, reklamasi, analitikasi va kuzatuvi yoʻq; ismingiz, telefon raqamingiz yoki joylashuvingizni soʻramaydi.';

  @override
  String get privacyBackupTitle => 'Zaxira nusxalar';

  @override
  String get privacyBackupBody =>
      'Zaxira fayl faqat «Zaxira nusxa olish»ni bosganingizda yaratiladi va faqat siz yuborgan joyga boradi (Telegram, Google Drive, pochta…). Telefonning oʻz zaxirasi (iCloud yoki Google) ham ilova maʼlumotlarini Apple yoki Google hisobingizda saqlashi mumkin.';

  @override
  String get privacyRemindersTitle => 'Eslatmalar';

  @override
  String get privacyRemindersBody =>
      'Qarz eslatmalari shu telefonning oʻzida rejalashtiriladi. Hech narsa tashqariga chiqmaydi.';

  @override
  String get privacyDeleteTitle => 'Maʼlumotlarni oʻchirish';

  @override
  String get privacyDeleteBody =>
      'Ilovani oʻchirsangiz, uning maʼlumotlari shu telefondan oʻchadi. Saqlagan zaxira fayllaringiz siz qoʻygan joyda qoladi — ularni oʻsha yerda oʻchiring.';

  @override
  String get historyEmptyBody =>
      'Har bir xarid, sotuv, xarajat va toʻlov shu yerda chiqadi — eng yangisi tepada.';
}
