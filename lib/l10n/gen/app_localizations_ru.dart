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
}
