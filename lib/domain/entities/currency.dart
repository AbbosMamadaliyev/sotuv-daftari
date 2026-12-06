/// Currencies offered at onboarding (spec §4.7.11). Changing the currency
/// changes only the symbol and format — never stored amounts (spec §9).
enum AppCurrency {
  uzs('UZS', allowsDecimals: false),
  usd('USD', alwaysShowDecimals: true),
  eur('EUR', alwaysShowDecimals: true),
  rub('RUB'),
  kzt('KZT'),
  kgs('KGS'),
  tjs('TJS'),
  try_('TRY');

  const AppCurrency(
    this.code, {
    this.allowsDecimals = true,
    this.alwaysShowDecimals = false,
  });

  /// ISO 4217 code.
  final String code;

  /// Whether amounts can be typed with a fraction (UZS: whole so'm only).
  final bool allowsDecimals;

  /// Whether display always shows two decimals (otherwise only when the
  /// amount has a fraction).
  final bool alwaysShowDecimals;

  /// Default (the onboarding currency).
  static const AppCurrency fallback = AppCurrency.uzs;

  static AppCurrency? fromCode(String code) {
    for (final currency in values) {
      if (currency.code == code) return currency;
    }
    return null;
  }

  /// Suggested symbol for an app language (`uz` / `ru`).
  String defaultSymbol(String languageCode) {
    final russian = languageCode == 'ru';
    return switch (this) {
      AppCurrency.uzs => russian ? 'сум' : 'soʻm',
      AppCurrency.usd => r'$',
      AppCurrency.eur => '€',
      AppCurrency.rub => '₽',
      AppCurrency.kzt => '₸',
      AppCurrency.kgs => russian ? 'сом' : 'som',
      AppCurrency.tjs => russian ? 'сомони' : 'somoni',
      AppCurrency.try_ => '₺',
    };
  }
}
