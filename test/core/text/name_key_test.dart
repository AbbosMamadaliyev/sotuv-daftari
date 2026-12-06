import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/core/text/name_key.dart';

void main() {
  test('normalizeDisplayName trims and collapses whitespace', () {
    expect(normalizeDisplayName('  Futbolka   M  '), 'Futbolka M');
    expect(normalizeDisplayName('a\tb\nc'), 'a b c');
  });

  test('nameKey folds case, Uzbek apostrophes and ё', () {
    final variants = [
      'Qoʻlqop',
      "qo'lqop",
      'Qo\u02BClqop',
      'qo`lqop',
      'qo\u2018lqop',
      'QO\u2019LQOP',
      '  qoʻlqop ',
    ];
    expect(variants.map(nameKey).toSet(), {"qo'lqop"});
    expect(nameKey('ЁМКОСТЬ  Большая'), 'емкость большая');
    expect(nameKey('Тетрадь'), nameKey('тетрадь'));
    expect(nameKey('Ali'), isNot(nameKey('Alim')));
  });
}
