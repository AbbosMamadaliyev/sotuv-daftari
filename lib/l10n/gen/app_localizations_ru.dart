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

  @override
  String get actionSave => 'Сохранить';

  @override
  String get actionUndo => 'Отменить';

  @override
  String get actionCancel => 'Отмена';

  @override
  String get actionClose => 'Закрыть';

  @override
  String get actionClear => 'Очистить';

  @override
  String get actionAddRecord => 'Добавить запись';

  @override
  String get savedMessage => 'Сохранено';

  @override
  String get loadingLabel => 'Загрузка…';

  @override
  String get searchHint => 'Поиск';

  @override
  String get tabHome => 'Главная';

  @override
  String get tabProducts => 'Товары';

  @override
  String get tabArchive => 'Архив';

  @override
  String get tabMore => 'Ещё';

  @override
  String get recordSold => 'Продано';

  @override
  String get recordBought => 'Куплено';

  @override
  String get recordExpense => 'Расход';

  @override
  String get statProfit => 'Прибыль';

  @override
  String get statLoss => 'Убыток';

  @override
  String get statSales => 'Продажи';

  @override
  String get statBought => 'Куплено';

  @override
  String get statExpenses => 'Расходы';

  @override
  String get statNetProfit => 'Чистая прибыль';

  @override
  String get statStockLeft => 'Остаток';

  @override
  String get statOwedToMe => 'Мне должны';

  @override
  String piecesCount(String count) {
    return '$count шт.';
  }

  @override
  String inStockCount(String count) {
    return 'Остаток: $count';
  }

  @override
  String needsReviewBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count продажи нужно проверить',
      many: '$count продаж нужно проверить',
      few: '$count продажи нужно проверить',
      one: '$count продажу нужно проверить',
    );
    return '$_temp0';
  }

  @override
  String get needsReviewMark => 'Проверьте';

  @override
  String get lowStockMark => 'Заканчивается';

  @override
  String get monthClosed => 'Месяц закрыт';

  @override
  String get monthPrevious => 'Предыдущий месяц';

  @override
  String get monthNext => 'Следующий месяц';

  @override
  String get fieldProduct => 'Товар';

  @override
  String get fieldQuantity => 'Количество';

  @override
  String get fieldPrice => 'Цена за штуку';

  @override
  String get fieldDate => 'Дата';

  @override
  String get fieldMore => 'Ещё';

  @override
  String get fieldTotal => 'Итого';

  @override
  String get dateToday => 'Сегодня';

  @override
  String get quantityDecrease => 'Уменьшить';

  @override
  String get quantityIncrease => 'Увеличить';

  @override
  String get amountInvalid => 'Проверьте сумму';

  @override
  String get pickerRecent => 'Недавние';

  @override
  String pickerAddNew(String name) {
    return 'Добавить «$name» как новый товар';
  }

  @override
  String pickerRestore(String name) {
    return 'Вернуть «$name» из архива';
  }

  @override
  String get pickerNoResults => 'Ничего не найдено';

  @override
  String get emptyProductsTitle => 'Пока нет товаров';

  @override
  String get emptyProductsBody =>
      'Добавьте первый товар или просто запишите покупку — товар добавится сразу.';

  @override
  String get emptyProductsAction => 'Добавить товар';

  @override
  String reopenMonthTitle(String month) {
    return '$month: открыть для изменений?';
  }

  @override
  String get reopenMonthBody =>
      'Цифры следующих за ним месяцев могут измениться.';

  @override
  String get reopenMonthConfirm => 'Открыть месяц';

  @override
  String get dateYesterday => 'Вчера';

  @override
  String percentValue(String value) {
    return '$value %';
  }

  @override
  String savedSale(String name, String count) {
    return 'Продано: $name × $count';
  }

  @override
  String savedPurchase(String name, String count) {
    return 'Куплено: $name × $count';
  }

  @override
  String get undoFailedMonthClosed =>
      'Не удалось отменить: этот месяц уже закрыт. Запись осталась.';

  @override
  String get datePickerHint => 'Закрытые месяцы выбрать нельзя';

  @override
  String get dueDatePickerHint => 'Когда покупатель заплатит?';

  @override
  String get actionAddAnother => 'Добавить ещё';

  @override
  String get actionEdit => 'Изменить';

  @override
  String oversellWarning(String count) {
    return 'В наличии только $count. Сохранить можно — продажа будет отмечена «Проверьте».';
  }

  @override
  String get oversellNone =>
      'Нет в наличии. Сохранить можно — продажа будет отмечена «Проверьте».';

  @override
  String get fieldOwed => 'В долг';

  @override
  String get fieldOwedCaption => 'Покупатель заплатит позже';

  @override
  String get fieldCustomer => 'Покупатель';

  @override
  String get fieldDueDate => 'Срок оплаты';

  @override
  String get dueDateNone => 'Не указан';

  @override
  String get dueDateRemove => 'Убрать срок';

  @override
  String get fieldPaidNow => 'Оплачено сейчас';

  @override
  String get fieldChannel => 'Где продано';

  @override
  String get fieldChannelHint => 'Instagram, Telegram, магазин…';

  @override
  String get fieldNote => 'Заметка';

  @override
  String get fieldOpeningStock => 'Начальный остаток';

  @override
  String get fieldOpeningStockCaption =>
      'Товар, который был до начала. Идёт в остаток, но не в «Куплено».';

  @override
  String get fieldSupplier => 'Поставщик';

  @override
  String get fieldName => 'Название';

  @override
  String get fieldSku => 'Код (необязательно)';

  @override
  String get fieldMinStock => 'Предупредить, когда останется';

  @override
  String get fieldMinStockHint => 'Например, 5';

  @override
  String get fieldMinStockHelp => 'Оставьте пустым, чтобы не предупреждать';

  @override
  String get pickerChange => 'Сменить товар';

  @override
  String get errorPickProduct => 'Выберите товар';

  @override
  String get errorPriceMissing => 'Введите цену';

  @override
  String get errorCustomerMissing => 'Введите имя покупателя';

  @override
  String get errorDueBeforeSale => 'Не может быть раньше даты продажи';

  @override
  String get errorPaidNowTooLarge => 'Больше общей суммы';

  @override
  String get errorMonthClosed =>
      'Эта дата в закрытом месяце. Выберите другую дату.';

  @override
  String get errorFutureDate => 'Дата не может быть в будущем.';

  @override
  String get errorProductArchived =>
      'Этот товар в архиве. Сначала верните его.';

  @override
  String get errorNotFound => 'Этого больше нет.';

  @override
  String get errorNameTaken => 'Товар с таким названием уже есть.';

  @override
  String get errorNameArchived => 'Это название у товара в архиве.';

  @override
  String get errorNameEmpty => 'Введите название';

  @override
  String get errorWholeNumber => 'Введите целое число';

  @override
  String get errorSaveGeneric =>
      'Не удалось сохранить. Проверьте поля и попробуйте снова.';

  @override
  String get errorSaveFailed =>
      'Ошибка хранилища: ничего не сохранено. Попробуйте снова.';

  @override
  String get productsSearchHint => 'Поиск товара';

  @override
  String get filterActive => 'Активные';

  @override
  String get filterArchived => 'В архиве';

  @override
  String productCostShort(String amount) {
    return 'закупка $amount';
  }

  @override
  String productPriceShort(String amount) {
    return 'продажа $amount';
  }

  @override
  String productMarginShort(String percent) {
    return 'прибыль $percent';
  }

  @override
  String get productNewTitle => 'Новый товар';

  @override
  String get productEditTitle => 'Изменить товар';

  @override
  String productSavedMessage(String name) {
    return 'Добавлен: $name';
  }

  @override
  String get productArchive => 'Убрать в архив';

  @override
  String get productRestore => 'Вернуть';

  @override
  String get productDelete => 'Удалить товар';

  @override
  String get productArchivedBanner =>
      'Товар в архиве: при записи его не предлагают.';

  @override
  String productArchivedMessage(String name) {
    return 'В архиве: $name';
  }

  @override
  String productRestoredMessage(String name) {
    return 'Возвращён: $name';
  }

  @override
  String productDeletedMessage(String name) {
    return 'Удалён: $name';
  }

  @override
  String get statInStock => 'В наличии';

  @override
  String get statStockValue => 'Стоимость остатка';

  @override
  String get statAverageCost => 'Средняя закупочная цена';

  @override
  String get statLastSalePrice => 'Последняя цена продажи';

  @override
  String get statProfitPerPiece => 'Прибыль с 1 шт.';

  @override
  String lowStockAt(String count) {
    return 'Предупредить при $count';
  }

  @override
  String get sectionHistory => 'История';

  @override
  String get historyEmpty => 'Пока нет записей';

  @override
  String get historyReturn => 'Возврат';

  @override
  String get historyAdjustment => 'Исправление остатка';

  @override
  String get reasonCountCorrection => 'пересчёт';

  @override
  String get reasonDamaged => 'повреждён';

  @override
  String get reasonLost => 'потерян';

  @override
  String get reasonGift => 'подарок';

  @override
  String get reasonOther => 'другое';

  @override
  String get homeProfitCaption => 'Продажи минус себестоимость проданного';

  @override
  String homeProfitCaptionCorrections(String amount) {
    return 'Продажи − себестоимость, с учётом исправлений остатка: $amount';
  }

  @override
  String statSalesReturns(String amount) {
    return 'Возвраты: $amount';
  }

  @override
  String get sectionMonthRecords => 'Записи за месяц';

  @override
  String get actionSeeAll => 'Все';

  @override
  String get todayEmpty => 'Сегодня записей пока нет';

  @override
  String get homeEmptyTitle => 'Тетрадь пока пуста';

  @override
  String get homeEmptyBody =>
      'Запишите покупку или продажу — прибыль, остаток и долги посчитаются сами.';

  @override
  String get monthEmpty => 'В этом месяце записей нет';

  @override
  String get historySearchHint => 'Товар, клиент или заметка';

  @override
  String get filterType => 'Тип';

  @override
  String get filterMonth => 'Месяц';

  @override
  String get filterAllTypes => 'Все типы';

  @override
  String get filterAllProducts => 'Все товары';

  @override
  String get filterAllTime => 'За всё время';

  @override
  String get filterNeedsReview => 'Нужно проверить';

  @override
  String get recordPayment => 'Оплата';

  @override
  String recordOwedBy(String name) {
    return 'В долг: $name';
  }

  @override
  String get editSaleTitle => 'Изменить продажу';

  @override
  String get editPurchaseTitle => 'Изменить покупку';

  @override
  String get actionDelete => 'Удалить';

  @override
  String get changesSaved => 'Изменения сохранены';

  @override
  String get undoFailed => 'Не удалось отменить: запись уже изменилась.';

  @override
  String get errorSaleBelowReturned =>
      'Часть товара уже возвращена: количество не может быть меньше.';

  @override
  String get errorSaleAfterLinked =>
      'У продажи есть оплаты или возвраты: её дата не может быть позже них.';

  @override
  String get recordLocked => 'Этот месяц закрыт: его записи нельзя изменить.';

  @override
  String recordDeleted(String what) {
    return 'Удалено: $what';
  }

  @override
  String recordDeletedWithLinked(String what) {
    return 'Удалено: $what (вместе с оплатами и возвратами)';
  }

  @override
  String get errorDeleteClosed =>
      'Нельзя удалить: запись или связанная с ней в закрытом месяце.';

  @override
  String get errorDeleteFailed => 'Не удалось удалить. Попробуйте ещё раз.';

  @override
  String get categoryDelivery => 'Доставка';

  @override
  String get categoryPackaging => 'Упаковка';

  @override
  String get categoryAds => 'Реклама';

  @override
  String get categoryMarketplaceFee => 'Комиссия маркетплейса';

  @override
  String get categoryRent => 'Аренда';

  @override
  String get categoryOther => 'Другое';

  @override
  String monthOpenUntil(String date) {
    return 'Открыт до $date';
  }

  @override
  String get monthReopenedStatus => 'Открыт для изменений';

  @override
  String get monthReopenedBanner =>
      'Месяц открыт для изменений. Закройте его, когда закончите.';

  @override
  String get closeMonthAction => 'Закрыть месяц';

  @override
  String reopenMonthClosesOther(String month) {
    return '$month снова закроется.';
  }

  @override
  String get archiveEmptyTitle => 'Прошлых месяцев пока нет';

  @override
  String get archiveEmptyBody =>
      'Когда месяц закончится, его итоги останутся здесь.';

  @override
  String get sectionExpenses => 'Расходы';

  @override
  String get sectionOwed => 'Мне должны';

  @override
  String get sectionSettings => 'Настройки';

  @override
  String get settingsReminders => 'Напоминания о долгах';

  @override
  String get settingsRemindersCaption =>
      'Накануне срока оплаты и в сам день, около 9:00';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get remindersBlocked =>
      'В настройках телефона уведомления приложения выключены — напоминания не появятся.';

  @override
  String get remindersOpenPhoneSettings => 'Открыть настройки';

  @override
  String get reminderChannelName => 'Напоминания о долгах';

  @override
  String get reminderChannelDescription =>
      'Напоминания о сроках оплаты клиентов';

  @override
  String reminderTitleTomorrow(String name) {
    return '$name: срок оплаты завтра';
  }

  @override
  String reminderTitleToday(String name) {
    return '$name: срок оплаты сегодня';
  }

  @override
  String reminderBody(String amount) {
    return 'Долг $amount. Нажмите, чтобы открыть.';
  }

  @override
  String get dueDateReminderCaption =>
      'Напоминание накануне и в сам день, около 9:00';

  @override
  String get dueDateRemindersOff => 'Напоминания выключены в Настройках';

  @override
  String get dueDateRemindersBlocked =>
      'Уведомления выключены в настройках телефона';

  @override
  String recordSaved(String what) {
    return 'Сохранено: $what';
  }

  @override
  String get fieldAmount => 'Сумма';

  @override
  String get fieldAmountPaid => 'Сумма оплаты';

  @override
  String get fieldCategory => 'Категория';

  @override
  String get fieldReason => 'Причина';

  @override
  String get errorAmountMissing => 'Введите сумму';

  @override
  String get quickAddAlso => 'Также записать';

  @override
  String get otherExpense => 'Расход';

  @override
  String get otherPayment => 'Оплата долга';

  @override
  String get otherReturn => 'Возврат';

  @override
  String get saleAlso => 'Для этой продажи';

  @override
  String get saleReturnGoods => 'Вернуть товар';

  @override
  String get saleRecordPayment => 'Записать оплату';

  @override
  String saleReturnedCount(String count) {
    return 'возвращено $count';
  }

  @override
  String get expenseNewTitle => 'Новый расход';

  @override
  String get expenseEditTitle => 'Изменить расход';

  @override
  String get expenseAddAction => 'Добавить расход';

  @override
  String get expenseCategoriesAction => 'Категории';

  @override
  String get expenseCategoriesTitle => 'Категории расходов';

  @override
  String get expensesMonthTotal => 'Итого за месяц';

  @override
  String get expensesEmptyTitle => 'В этом месяце расходов нет';

  @override
  String get expensesEmptyBody =>
      'Доставка, упаковка, реклама, аренда — они уменьшают чистую прибыль месяца.';

  @override
  String get errorCategoryMissing => 'Выберите категорию';

  @override
  String get errorCategoryArchived =>
      'Эта категория в архиве. Выберите другую.';

  @override
  String get errorLastActiveCategory =>
      'Хотя бы одна категория должна остаться активной';

  @override
  String get categoryNewTitle => 'Новая категория';

  @override
  String get categoryEditTitle => 'Изменить категорию';

  @override
  String get categoryAddAction => 'Добавить категорию';

  @override
  String get owedEmptyTitle => 'Вам никто не должен';

  @override
  String get owedEmptyBody => 'Здесь появятся продажи в долг и их оплаты.';

  @override
  String get owedCustomersHeader => 'Клиенты';

  @override
  String get statOverdue => 'Просрочено';

  @override
  String get statOverpaid => 'Переплата';

  @override
  String owedSince(String date) {
    return 'Долг с $date';
  }

  @override
  String get owedSinceToday => 'Долг с сегодняшнего дня';

  @override
  String owedPayBy(String date) {
    return 'Срок: $date';
  }

  @override
  String owedOverdueSince(String date) {
    return 'Срок прошёл: $date';
  }

  @override
  String owedOverpaid(String amount) {
    return 'Переплата $amount';
  }

  @override
  String owedOfTotal(String amount) {
    return 'из $amount';
  }

  @override
  String get overpaidHint => 'После возврата оплачено больше стоимости товара';

  @override
  String get customerOwes => 'Должен';

  @override
  String get customerSalesHeader => 'Продажи в долг';

  @override
  String get customerPaymentsHeader => 'Оплаты';

  @override
  String get customerPaidUpTitle => 'Всё оплачено';

  @override
  String get customerPaidUpBody =>
      'Сейчас долга нет. Продажи и оплаты остаются в Истории.';

  @override
  String get recordPaymentAction => 'Записать оплату';

  @override
  String get customerPickerTitle => 'Кто платит?';

  @override
  String get customerSearchHint => 'Имя клиента';

  @override
  String paymentFromTitle(String name) {
    return 'Оплата: $name';
  }

  @override
  String get paymentEditTitle => 'Изменить оплату';

  @override
  String get paymentStillOwed => 'Осталось долга';

  @override
  String get paymentOwedWithout => 'Долг без этой оплаты';

  @override
  String get paymentDatePickerHint =>
      'Не раньше продажи; закрытые месяцы выбрать нельзя';

  @override
  String errorPaymentTooLarge(String amount) {
    return 'Больше долга ($amount)';
  }

  @override
  String get errorPaymentTooLargeNow => 'Оплата больше текущего долга';

  @override
  String get errorPaymentBeforeSale =>
      'Оплата не может быть раньше даты продажи';

  @override
  String get errorSaleNotOwed => 'Эта продажа не в долг';

  @override
  String get errorNothingOwedOnDate => 'На эту дату долга не было';

  @override
  String get lumpSumHint => 'Сначала идёт на самые старые долги';

  @override
  String lumpSumCapped(String amount) {
    return 'Это больше долга. Будет записано $amount.';
  }

  @override
  String get returnNewTitle => 'Возврат товара';

  @override
  String get returnEditTitle => 'Изменить возврат';

  @override
  String returnQuantityLabel(String count) {
    return 'Сколько вернули (до $count)';
  }

  @override
  String get returnValueLabel => 'Продано за';

  @override
  String returnReducesDebt(String name) {
    return 'Уменьшит долг: $name';
  }

  @override
  String get returnDatePickerHint =>
      'Не раньше продажи; закрытые месяцы выбрать нельзя';

  @override
  String get salePickerTitle => 'Какая продажа?';

  @override
  String get salePickerMore => 'Старые продажи: ищите по товару или клиенту';

  @override
  String get errorNothingToReturn => 'Все штуки этой продажи уже возвращены';

  @override
  String errorReturnTooMany(String count) {
    return 'Вернуть можно не больше $count';
  }

  @override
  String get errorReturnTooManyNow => 'Больше, чем осталось к возврату';

  @override
  String get errorReturnBeforeSale =>
      'Возврат не может быть раньше даты продажи';

  @override
  String get errorReturnSaleChanged =>
      'Возврат нельзя перенести на другую продажу';

  @override
  String get productCorrectStock => 'Скорректировать остаток';

  @override
  String get adjustmentNewTitle => 'Корректировка остатка';

  @override
  String get adjustmentEditTitle => 'Изменить корректировку';

  @override
  String inStockOn(String date, String count) {
    return 'Остаток ($date): $count';
  }

  @override
  String get adjustmentCountedLabel => 'Насчитано штук';

  @override
  String get adjustmentRemovedLabel => 'Сколько списать';

  @override
  String get adjustmentChangeLabel => 'Изменение';

  @override
  String get adjustmentNoChange => 'Без изменений';

  @override
  String adjustmentLossValue(String amount) {
    return 'Убыток $amount по себестоимости';
  }

  @override
  String adjustmentGainValue(String amount) {
    return 'Добавит $amount по себестоимости';
  }

  @override
  String adjustmentMoreThanStock(String count) {
    return 'На эту дату в наличии только $count. Сохранить можно.';
  }

  @override
  String get adjustmentNoStock =>
      'На эту дату на складе ничего нет. Сохранить можно — остаток уйдёт в минус.';

  @override
  String get adjustmentOpeningHint =>
      'Этот товар ни разу не закупался, у него нет себестоимости. Для уже имевшегося товара: Куплено → Начальный остаток.';

  @override
  String get errorAdjustmentNoChange =>
      'Это совпадает с остатком — корректировать нечего';

  @override
  String get sectionBackup => 'Резервная копия';

  @override
  String get backupIntro =>
      'Ваши записи хранятся только на этом телефоне. Сохраните резервную копию в Telegram, Google Drive или почту: с ней можно перейти на новый телефон или всё вернуть.';

  @override
  String get backupLastLabel => 'Последняя копия';

  @override
  String get backupNever => 'Никогда';

  @override
  String get backupSave => 'Сохранить копию';

  @override
  String get backupRestore => 'Восстановить из файла';

  @override
  String get backupShareTitle => 'Резервная копия Sotuv daftari';

  @override
  String get backupSaved => 'Копия сохранена';

  @override
  String get backupSaveFailed =>
      'Не удалось создать копию. Попробуйте ещё раз.';

  @override
  String get backupNotBackup =>
      'Это не резервная копия Sotuv daftari. Выберите файл «sotuv-daftari-backup-…». Ничего не изменено.';

  @override
  String get backupTooNew =>
      'Эта копия сделана в более новой версии приложения. Обновите приложение и попробуйте снова. Ничего не изменено.';

  @override
  String get backupDamaged =>
      'Файл копии повреждён, его нельзя восстановить. Ничего не изменено.';

  @override
  String get backupRestoreFailed =>
      'Не удалось восстановить. Ваши данные не изменились.';

  @override
  String get backupSafetyCopyFailed =>
      'Не удалось сохранить копию текущих данных, поэтому ничего не восстановлено. Освободите место на телефоне и попробуйте снова.';

  @override
  String get backupSafetyCopyRow => 'Данные до последнего восстановления';

  @override
  String get backupSafetyCopyUnreadable => 'Эту копию не удалось прочитать.';

  @override
  String get restoreTitle => 'Восстановить эту копию?';

  @override
  String get restorePutBackTitle => 'Вернуть прежние данные?';

  @override
  String get restoreSavedAt => 'Сохранена';

  @override
  String get restoreRecords => 'Записи';

  @override
  String get restoreDates => 'Даты';

  @override
  String restoreDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get restoreCurrency => 'Валюта';

  @override
  String get restoreReplaceWarning =>
      'Товары и записи на этом телефоне будут заменены этой копией. Их копия останется на телефоне — их можно будет вернуть.';

  @override
  String get restoreAction => 'Восстановить';

  @override
  String get restoredMessage => 'Копия восстановлена';

  @override
  String get restoredPutBackMessage => 'Прежние данные возвращены';

  @override
  String get backupNudgeNever =>
      'Резервной копии ещё нет: записи есть только на этом телефоне';

  @override
  String backupNudgeDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Последняя копия: $days дня назад',
      many: 'Последняя копия: $days дней назад',
      few: 'Последняя копия: $days дня назад',
      one: 'Последняя копия: $days день назад',
    );
    return '$_temp0';
  }

  @override
  String get sectionExport => 'Экспорт в Excel';

  @override
  String get exportIntro =>
      'Записи за месяц в виде таблицы (CSV) для Excel или Google Таблиц.';

  @override
  String exportRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записи',
      many: '$count записей',
      few: '$count записи',
      one: '$count запись',
    );
    return '$_temp0';
  }

  @override
  String get exportEmptyTitle => 'Пока нечего экспортировать';

  @override
  String get exportEmptyBody => 'Здесь появятся месяцы с записями.';

  @override
  String get exportFailed => 'Не удалось создать файл. Попробуйте ещё раз.';

  @override
  String exportShareTitle(String month) {
    return 'Sotuv daftari — $month';
  }

  @override
  String csvTitle(String month, String currency) {
    return 'Sotuv daftari — $month ($currency)';
  }

  @override
  String get csvCostOfSold => 'Себестоимость проданного';

  @override
  String get csvStockCorrections => 'Исправления остатка';

  @override
  String get csvType => 'Тип';

  @override
  String get csvCode => 'Код';

  @override
  String get csvPrice => 'Цена';

  @override
  String get csvCost => 'Себестоимость';

  @override
  String get csvCustomerOrSupplier => 'Покупатель / поставщик';

  @override
  String get csvPayment => 'Оплата';

  @override
  String get csvPaid => 'Оплачено';

  @override
  String get actionContinue => 'Продолжить';

  @override
  String get onboardingTagline =>
      'Записывайте, что купили и продали, — прибыль, остаток и долги приложение посчитает само.';

  @override
  String get onboardingLanguageTitle => 'Выберите язык';

  @override
  String get onboardingRestoreCaption => 'Переходите с другого телефона?';

  @override
  String get onboardingRestore => 'Восстановить из копии';

  @override
  String get onboardingCurrencyTitle => 'В какой валюте вы торгуете?';

  @override
  String get onboardingCurrencyBody =>
      'Суммы показываются с этим знаком. Потом можно изменить в настройках.';

  @override
  String get onboardingProductTitle => 'Добавьте первый товар';

  @override
  String get onboardingProductBody =>
      'Можно пропустить: товар можно добавить и прямо при записи покупки или продажи.';

  @override
  String get onboardingProductName => 'Название товара';

  @override
  String get onboardingOpeningHint =>
      'Товар уже есть? Запишите его так: + → Куплено → Ещё → «Начальный остаток». Он пойдёт в остаток, но не в «Куплено» за месяц.';

  @override
  String get onboardingStart => 'Начать';

  @override
  String get currencyUzs => 'Узбекский сум';

  @override
  String get currencyUsd => 'Доллар США';

  @override
  String get currencyEur => 'Евро';

  @override
  String get currencyRub => 'Российский рубль';

  @override
  String get currencyKzt => 'Казахстанский тенге';

  @override
  String get currencyKgs => 'Киргизский сом';

  @override
  String get currencyTjs => 'Таджикский сомони';

  @override
  String get currencyTry => 'Турецкая лира';

  @override
  String get settingsCurrency => 'Валюта';

  @override
  String get settingsCurrencyWarning =>
      'Меняется только знак рядом с суммами. Уже введённые суммы остаются как есть — ничего не пересчитывается.';

  @override
  String get settingsAbout => 'О приложении';

  @override
  String get settingsPrivacy => 'Политика конфиденциальности';

  @override
  String aboutVersion(String version) {
    return 'Версия $version';
  }

  @override
  String get aboutOffline =>
      'Ваши записи остаются на этом телефоне. Без аккаунта, интернета и рекламы.';

  @override
  String get aboutLicenses => 'Лицензии';

  @override
  String get privacyIntro =>
      'Sotuv daftari работает без аккаунта и без интернета. Здесь объяснено, что происходит с вашими данными.';

  @override
  String get privacyDataTitle => 'Что хранит приложение';

  @override
  String get privacyDataBody =>
      'Товары, покупки, продажи (с именами покупателей, которые вы вводите), расходы, долги и настройки. Они хранятся только на этом телефоне, в памяти приложения.';

  @override
  String get privacyNoCollectTitle => 'Чего приложение не делает';

  @override
  String get privacyNoCollectBody =>
      'Не отправляет ваши данные никуда. У него нет серверов, рекламы, аналитики и слежки; оно не спрашивает ваше имя, номер телефона или местоположение.';

  @override
  String get privacyBackupTitle => 'Резервные копии';

  @override
  String get privacyBackupBody =>
      'Файл копии создаётся, только когда вы нажимаете «Сохранить копию», и попадает только туда, куда вы его отправите (Telegram, Google Drive, почта…). Резервная копия самого телефона (iCloud или Google) тоже может включать данные приложения — в вашем аккаунте Apple или Google.';

  @override
  String get privacyRemindersTitle => 'Напоминания';

  @override
  String get privacyRemindersBody =>
      'Напоминания о долгах планируются на самом телефоне. Ничего не передаётся.';

  @override
  String get privacyDeleteTitle => 'Удаление данных';

  @override
  String get privacyDeleteBody =>
      'При удалении приложения его данные стираются с этого телефона. Сохранённые файлы копий остаются там, куда вы их положили, — удалите их там.';

  @override
  String get historyEmptyBody =>
      'Здесь появляются все покупки, продажи, расходы и оплаты — новые сверху.';
}
