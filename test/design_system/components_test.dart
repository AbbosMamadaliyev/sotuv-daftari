import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';

import 'ds_test_utils.dart';

void main() {
  group('AppButton', () {
    testWidgets('calls onPressed when enabled', (tester) async {
      var taps = 0;
      await pumpDs(
        tester,
        AppButton(label: 'Saqlash', onPressed: () => taps++),
      );
      await tester.tap(find.text('Saqlash'));
      expect(taps, 1);
    });

    testWidgets('disabled and loading buttons ignore taps', (tester) async {
      var taps = 0;
      await pumpDs(
        tester,
        Column(
          children: [
            const AppButton(label: 'A', onPressed: null),
            AppButton(label: 'B', onPressed: () => taps++, loading: true),
          ],
        ),
      );
      await tester.tap(find.text('A'), warnIfMissed: false);
      await tester.tap(find.text('B'), warnIfMissed: false);
      expect(taps, 0);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.bySemanticsLabel('Yuklanmoqda…'), findsOneWidget);
    });

    testWidgets('is at least 48 high even with one short word', (tester) async {
      await pumpDs(tester, AppButton.text(label: 'OK', onPressed: () {}));
      expect(
        tester.getSize(find.byType(AppButton)).height,
        greaterThanOrEqualTo(AppSizes.minTouch),
      );
    });
  });

  group('AppButtonBar', () {
    Future<void> pumpBar(WidgetTester tester, String secondary) => pumpDs(
      tester,
      Center(
        child: SizedBox(
          width: 400,
          child: AppButtonBar(
            primary: AppButton(label: 'Saqlash', onPressed: () {}),
            secondary: AppButton.secondary(
              label: secondary,
              icon: AppIcons.archive,
              onPressed: () {},
            ),
          ),
        ),
      ),
    );

    testWidgets('short labels sit side by side, primary on the right', (
      tester,
    ) async {
      await pumpBar(tester, 'Oʻchirish');
      final primary = tester.getRect(find.text('Saqlash'));
      final secondary = tester.getRect(find.text('Oʻchirish'));
      expect(primary.center.dy, secondary.center.dy);
      expect(primary.left, greaterThan(secondary.right));
    });

    testWidgets('a label that would wrap stacks them, primary on top', (
      tester,
    ) async {
      await pumpBar(tester, 'Arxivga oʻtkazish');
      final primary = tester.getRect(find.text('Saqlash'));
      final secondary = tester.getRect(find.text('Arxivga oʻtkazish'));
      expect(secondary.top, greaterThan(primary.bottom));
      // One line: as tall as the primary label.
      expect(secondary.height, primary.height);
    });
  });

  group('QuantityStepper', () {
    Future<List<int>> pumpStepper(WidgetTester tester, int value) async {
      final changes = <int>[];
      await pumpDs(
        tester,
        QuantityStepper(value: value, onChanged: changes.add, max: 999),
      );
      return changes;
    }

    testWidgets('+ and − step by one; − is disabled at the minimum', (
      tester,
    ) async {
      final changes = await pumpStepper(tester, 1);
      await tester.tap(find.byTooltip('Kamaytirish'));
      await tester.tap(find.byTooltip('Koʻpaytirish'));
      expect(changes, [2]);
    });

    testWidgets('accepts a typed quantity within bounds only', (tester) async {
      final changes = await pumpStepper(tester, 3);
      await tester.enterText(find.byType(TextField), '120');
      await tester.enterText(find.byType(TextField), '0');
      expect(changes, [120]);
    });

    testWidgets('an emptied field shows the value again when focus leaves', (
      tester,
    ) async {
      await pumpStepper(tester, 7);
      await tester.enterText(find.byType(TextField), '');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      expect(find.text('7'), findsOneWidget);
    });

    testWidgets('+ is disabled at the maximum', (tester) async {
      final changes = await pumpStepper(tester, 999);
      await tester.tap(find.byTooltip('Koʻpaytirish'));
      expect(changes, isEmpty);
    });
  });

  testWidgets('segmented control reports the other segment and marks the '
      'selected one for screen readers', (tester) async {
    final picked = <int>[];
    await pumpDs(
      tester,
      AppSegmentedControl<int>(
        segments: const [
          AppSegment(value: 1, label: 'Sotildi', icon: AppIcons.sold),
          AppSegment(value: 2, label: 'Olindi', icon: AppIcons.bought),
        ],
        selected: 1,
        onChanged: picked.add,
      ),
    );
    await tester.tap(find.text('Sotildi'));
    await tester.tap(find.text('Olindi'));
    expect(picked, [2]);
    expect(
      tester.getSemantics(find.text('Sotildi')),
      isSemantics(
        isButton: true,
        isSelected: true,
        isInMutuallyExclusiveGroup: true,
        label: 'Sotildi',
        hasTapAction: true,
      ),
    );
  });

  testWidgets('bottom bar: tabs select, centre + adds', (tester) async {
    final tabs = <AppTab>[];
    var adds = 0;
    await pumpDs(
      tester,
      AppBottomBar(
        current: AppTab.home,
        onSelect: tabs.add,
        onAdd: () => adds++,
      ),
    );
    await tester.tap(find.text('Mahsulotlar'));
    await tester.tap(find.text('Arxiv'));
    await tester.tap(find.bySemanticsLabel('Yozuv qoʻshish'));
    expect(tabs, [AppTab.products, AppTab.archive]);
    expect(adds, 1);
  });

  testWidgets('bottom bar keeps its own height inside a Scaffold', (
    tester,
  ) async {
    // Regression: the centre "+" once grew the bar to the full screen.
    await pumpDs(
      tester,
      Scaffold(
        body: const SizedBox.expand(),
        bottomNavigationBar: AppBottomBar(
          current: AppTab.home,
          onSelect: (_) {},
          onAdd: () {},
        ),
      ),
      scroll: false,
    );
    final height = tester.getSize(find.byType(AppBottomBar)).height;
    expect(height, lessThan(AppSizes.bottomBar + AppSpacing.s16));
    expect(height, greaterThanOrEqualTo(AppSizes.bottomBar));
  });

  group('ProductPicker', () {
    Widget picker(
      TextEditingController controller, {
      PickerCreateOption? create,
    }) => ProductPicker(
      controller: controller,
      autofocus: false,
      recent: [PickerItem(title: 'Futbolka', onTap: () {})],
      results: [PickerItem(title: 'Sumka, charm', onTap: () {})],
      createOption: create,
    );

    testWidgets('shows recent chips while the search is empty', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await pumpDs(tester, picker(controller));
      expect(find.text('Oxirgilar'), findsOneWidget);
      expect(find.text('Futbolka'), findsOneWidget);
      expect(find.text('Sumka, charm'), findsNothing);
    });

    testWidgets('shows matches and an inline add option while typing', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      var created = 0;
      await pumpDs(
        tester,
        picker(
          controller,
          create: PickerCreateOption(
            kind: PickerCreateKind.add,
            name: 'Sumka',
            onTap: () => created++,
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'Sumka');
      await tester.pump();
      expect(find.text('Futbolka'), findsNothing);
      expect(find.text('Sumka, charm'), findsOneWidget);
      await tester.tap(find.text('«Sumka» — yangi mahsulot qoʻshish'));
      expect(created, 1);
    });

    testWidgets('offers restore for an archived name', (tester) async {
      final controller = TextEditingController(text: 'Ruchka');
      addTearDown(controller.dispose);
      await pumpDs(
        tester,
        picker(
          controller,
          create: PickerCreateOption(
            kind: PickerCreateKind.restore,
            name: 'Ruchka',
            onTap: () {},
          ),
        ),
      );
      expect(find.text('«Ruchka»ni arxivdan tiklash'), findsOneWidget);
    });
  });

  group('MonthSwitcher', () {
    testWidgets('disabled next arrow and the closed state', (tester) async {
      var back = 0;
      await pumpDs(
        tester,
        MonthSwitcher(
          title: 'Noyabr 2026',
          onPrevious: () => back++,
          onNext: null,
          closed: true,
        ),
      );
      await tester.tap(find.byTooltip('Keyingi oy'), warnIfMissed: false);
      await tester.tap(find.byTooltip('Oldingi oy'));
      expect(back, 1);
      expect(find.text('Oy yopilgan'), findsOneWidget);
    });

    testWidgets('an open month shows its status; closed wins', (tester) async {
      await pumpDs(
        tester,
        const MonthSwitcher(
          title: 'Noyabr 2026',
          onPrevious: null,
          onNext: null,
          status: '5 dekabrgacha ochiq',
          statusIcon: AppIcons.unlocked,
        ),
      );
      expect(find.text('5 dekabrgacha ochiq'), findsOneWidget);
      expect(find.byIcon(AppIcons.unlocked), findsOneWidget);

      await pumpDs(
        tester,
        const MonthSwitcher(
          title: 'Noyabr 2026',
          onPrevious: null,
          onNext: null,
          closed: true,
          status: '5 dekabrgacha ochiq',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Oy yopilgan'), findsOneWidget);
      expect(find.text('5 dekabrgacha ochiq'), findsNothing);
      expect(find.byIcon(AppIcons.locked), findsOneWidget);
    });
  });

  group('MonthCard', () {
    testWidgets('one button with its title, status and figures', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      var taps = 0;
      await pumpDs(
        tester,
        MonthCard(
          title: 'Noyabr 2026',
          status: 'Oy yopilgan',
          statusIcon: AppIcons.locked,
          onTap: () => taps++,
          rows: const [
            [
              StatTile(label: 'Foyda', value: '10 000'),
              StatTile(label: 'Sof foyda', value: '−2 000'),
            ],
            [StatTile(label: 'Sotuv', value: '30 000')],
          ],
        ),
      );
      expect(find.byIcon(AppIcons.forward), findsOneWidget);
      await tester.tap(find.text('Sotuv'));
      expect(taps, 1);

      final node = tester.getSemantics(find.text('Noyabr 2026'));
      expect(node, isSemantics(isButton: true, hasTapAction: true));
      final label = node.getSemanticsData().label;
      for (final part in [
        'Noyabr 2026',
        'Oy yopilgan',
        'Foyda',
        '10 000',
        'Sof foyda',
        '−2 000',
        'Sotuv',
        '30 000',
      ]) {
        expect(label, contains(part));
      }
      semantics.dispose();
    });
  });

  group('HeroNumber', () {
    testWidgets('positive gets a plus and an up icon', (tester) async {
      await pumpDs(
        tester,
        const HeroNumber(
          label: 'Foyda',
          value: '12 450 000',
          unit: 'soʻm',
          tone: AmountTone.positive,
        ),
      );
      expect(find.byIcon(AppIcons.trendUp), findsOneWidget);
      expect(find.bySemanticsLabel('Foyda +12 450 000 soʻm'), findsOneWidget);
    });

    testWidgets('negative reads as a loss with a down icon', (tester) async {
      await pumpDs(
        tester,
        const HeroNumber(
          label: 'Foyda',
          value: '−320 000',
          tone: AmountTone.negative,
        ),
      );
      expect(find.byIcon(AppIcons.trendDown), findsOneWidget);
      expect(find.bySemanticsLabel('Zarar −320 000'), findsOneWidget);
    });

    testWidgets('the caption is read after the number', (tester) async {
      await pumpDs(
        tester,
        const HeroNumber(
          label: 'Foyda',
          value: '5 000',
          unit: 'soʻm',
          tone: AmountTone.positive,
          caption: 'Sotuv − tannarx',
        ),
      );
      expect(
        find.bySemanticsLabel('Foyda +5 000 soʻm\nSotuv − tannarx'),
        findsOneWidget,
      );
    });
  });

  testWidgets('record row shows the needs-review mark in words', (
    tester,
  ) async {
    await pumpDs(
      tester,
      const RecordRow(
        icon: AppIcons.sold,
        title: 'Ruchka',
        amount: '30 000',
        needsReview: true,
      ),
    );
    expect(find.text('Tekshiring'), findsOneWidget);
    expect(find.byIcon(AppIcons.warning), findsOneWidget);
  });

  testWidgets('undo snackbar: Undo calls back and the bar hides by itself', (
    tester,
  ) async {
    var undos = 0;
    await pumpDs(
      tester,
      Builder(
        builder: (context) => AppButton(
          label: 'go',
          onPressed: () => showUndoSnackBar(
            context,
            message: 'Saqlandi',
            onUndo: () => undos++,
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('Saqlandi'), findsOneWidget);
    await tester.tap(find.text('Bekor qilish'));
    await tester.pumpAndSettle();
    expect(undos, 1);

    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text('Saqlandi'), findsNothing);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('confirm dialog returns the choice ($platform)', (
      tester,
    ) async {
      final results = <bool>[];
      await pumpDs(
        tester,
        Builder(
          builder: (context) => AppButton(
            label: 'ask',
            onPressed: () async => results.add(
              await showConfirmDialog(
                context,
                title: 'Ochilsinmi?',
                message: 'Raqamlar oʻzgarishi mumkin.',
                confirmLabel: 'Oyni ochish',
              ),
            ),
          ),
        ),
        platform: platform,
      );
      await tester.tap(find.text('ask'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Oyni ochish'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ask'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bekor qilish'));
      await tester.pumpAndSettle();
      expect(results, [true, false]);
    });
  }

  testWidgets('sheet keeps the footer above the keyboard', (tester) async {
    tester.view.physicalSize = const Size(390, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      dsApp(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(390, 700),
            viewInsets: EdgeInsets.only(bottom: 300),
          ),
          child: AppSheet(
            body: Column(
              children: [for (var i = 0; i < 30; i++) Text('row $i')],
            ),
            footer: AppButton(label: 'Saqlash', onPressed: () {}),
          ),
        ),
        scroll: false,
      ),
    );
    final footer = tester.getRect(find.text('Saqlash'));
    expect(footer.bottom, lessThanOrEqualTo(700 - 300));
  });

  for (final (locale, close) in [('uz', 'Yopish'), ('ru', 'Закрыть')]) {
    testWidgets('$locale: a screen reader calls the area above a sheet '
        '"$close"', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpDs(
        tester,
        Builder(
          builder: (context) => AppButton.text(
            label: 'Open',
            onPressed: () => showAppSheet<void>(
              context,
              builder: (_) => const AppSheet(body: Text('Sheet')),
            ),
          ),
        ),
        locale: Locale(locale),
        platform: TargetPlatform.android,
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(close), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Kanop|Маска')), findsNothing);
      handle.dispose();
    });
  }

  testWidgets('loading shows nothing at first, then an announced spinner', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(dsApp(const AppLoading(), scroll: false));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.pump(AppMotion.loadingDelay - const Duration(milliseconds: 1));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.bySemanticsLabel('Yuklanmoqda…'), findsOneWidget);
    // Data arrived before the delay: no timer left behind.
    await tester.pumpWidget(dsApp(const AppLoading(), scroll: false));
    await tester.pumpWidget(dsApp(const SizedBox(), scroll: false));
    handle.dispose();
  });

  testWidgets('motion turns off when the system disables animations', (
    tester,
  ) async {
    late Duration duration;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Builder(
          builder: (context) {
            duration = AppMotion.of(context, AppMotion.base);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(duration, Duration.zero);
  });

  testWidgets('text field limits its length without a counter', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await pumpDs(
      tester,
      AppTextField(controller: controller, label: 'Nomi', maxLength: 5),
    );
    await tester.enterText(find.byType(TextField), 'abcdefgh');
    expect(controller.text, 'abcde');
    expect(find.text('5/5'), findsNothing);
  });

  testWidgets('search field clears with its button', (tester) async {
    final controller = TextEditingController(text: 'abc');
    addTearDown(controller.dispose);
    await pumpDs(tester, AppSearchField(controller: controller));
    await tester.tap(find.byTooltip('Tozalash'));
    expect(controller.text, isEmpty);
  });

  test('haptics helper uses a light impact', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          calls.add(call);
          return null;
        });
    await AppHaptics.success();
    expect(calls.single.arguments, 'HapticFeedbackType.lightImpact');
  });
}
