import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/app/app.dart';
import 'package:sotuv_daftari/core/clock.dart';

void main() {
  final clock = FixedClock(DateTime(2026, 12, 7, 10));

  Future<void> pumpApp(WidgetTester tester, List<Locale> deviceLocales) async {
    tester.platformDispatcher.localesTestValue = deviceLocales;
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(App(clock: clock));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the app name and the current month in Uzbek', (
    tester,
  ) async {
    await pumpApp(tester, const [Locale('uz', 'UZ')]);
    expect(find.text('Sotuv daftari'), findsOneWidget);
    expect(find.text('Dekabr 2026'), findsOneWidget);
  });

  testWidgets('follows a Russian device', (tester) async {
    await pumpApp(tester, const [Locale('ru', 'RU')]);
    expect(find.text('Sotuv daftari'), findsOneWidget);
    expect(find.text('Декабрь 2026'), findsOneWidget);
  });

  testWidgets('falls back to Uzbek on an unsupported device language', (
    tester,
  ) async {
    await pumpApp(tester, const [Locale('en', 'US')]);
    expect(find.text('Dekabr 2026'), findsOneWidget);
  });
}
