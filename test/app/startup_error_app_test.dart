import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/app/startup_error_app.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    required Locale locale,
    required bool tooNew,
  }) async {
    tester.platformDispatcher.localesTestValue = [locale];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(StartupErrorApp(databaseTooNew: tooNew));
    await tester.pumpAndSettle();
  }

  testWidgets('newer data file, Uzbek', (tester) async {
    await pump(tester, locale: const Locale('uz'), tooNew: true);
    expect(find.text('Maʼlumotlarni ochib boʻlmadi'), findsOneWidget);
    expect(find.textContaining('Ilovani yangilang'), findsOneWidget);
  });

  testWidgets('other failure, Russian', (tester) async {
    await pump(tester, locale: const Locale('ru'), tooNew: false);
    expect(find.text('Не удалось открыть данные'), findsOneWidget);
    expect(find.textContaining('Ничего не изменено'), findsOneWidget);
  });
}
