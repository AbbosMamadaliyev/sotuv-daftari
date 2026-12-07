import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// Pumps [child] inside a themed, localized app (Uzbek, light, iOS look).
Future<void> pumpDs(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  Locale locale = const Locale('uz'),
  TargetPlatform platform = TargetPlatform.iOS,
  double textScale = 1,
  bool scroll = true,
}) async {
  await tester.pumpWidget(
    dsApp(
      child,
      brightness: brightness,
      locale: locale,
      platform: platform,
      textScale: textScale,
      scroll: scroll,
    ),
  );
  await tester.pump();
}

Widget dsApp(
  Widget child, {
  Brightness brightness = Brightness.light,
  Locale locale = const Locale('uz'),
  TargetPlatform platform = TargetPlatform.iOS,
  double textScale = 1,
  bool scroll = true,
  Key? bodyKey,
}) {
  final theme = brightness == Brightness.dark
      ? AppTheme.dark(platform: platform)
      : AppTheme.light(platform: platform);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: app!,
    ),
    home: Scaffold(
      body: scroll
          ? SingleChildScrollView(
              child: RepaintBoundary(
                key: bodyKey,
                child: ColoredBox(
                  color: theme.scaffoldBackgroundColor,
                  child: child,
                ),
              ),
            )
          : child,
    ),
  );
}
