import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/core/format/month_title.dart';
import 'package:sotuv_daftari/core/money/money.dart';
import 'package:sotuv_daftari/core/money/money_formatter.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

// DEBUG-ONLY component catalog (PLAN.md Phase 4.6). Section titles are
// developer labels; everything a user would read comes from the ARB files.
// Product names and amounts are sample data.

/// Component groups, shared by the catalog screen and the golden tests.
enum CatalogGroup { controls, fields, data, lists }

class CatalogGroupView extends StatelessWidget {
  const CatalogGroupView(this.group, {super.key});

  final CatalogGroup group;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: switch (group) {
      CatalogGroup.controls => _controls(context),
      CatalogGroup.fields => _fields(context),
      CatalogGroup.data => _data(context),
      CatalogGroup.lists => _lists(context),
    },
  );
}

/// Sample money formatting in the current language.
MoneyFormatter catalogMoney(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return MoneyFormatter(
    localeName: l10n.localeName,
    symbol: l10n.localeName == 'ru' ? 'сум' : 'soʻm',
  );
}

String _n(BuildContext context, int major) =>
    catalogMoney(context).formatNumber(Money(major * Money.minorPerMajor));

class CatalogTitle extends StatelessWidget {
  const CatalogTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.gutter,
      AppSpacing.s32,
      AppSpacing.gutter,
      AppSpacing.s12,
    ),
    child: Text(text, style: context.type.title1),
  );
}

class _Pad extends StatelessWidget {
  const _Pad(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.gutter,
      0,
      AppSpacing.gutter,
      AppSpacing.s12,
    ),
    child: child,
  );
}

List<Widget> _controls(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return [
    const CatalogTitle('Buttons'),
    _Pad(AppButton(label: l10n.actionSave, onPressed: () {})),
    _Pad(AppButton.secondary(label: l10n.actionCancel, onPressed: () {})),
    _Pad(
      AppButton.destructive(
        label: l10n.reopenMonthConfirm,
        icon: AppIcons.unlocked,
        onPressed: () {},
      ),
    ),
    _Pad(
      Row(
        children: [
          Expanded(child: AppButton(label: l10n.actionSave, onPressed: null)),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: AppButton(
              label: l10n.actionSave,
              onPressed: () {},
              loading: true,
            ),
          ),
        ],
      ),
    ),
    _Pad(
      Align(
        alignment: Alignment.centerLeft,
        child: AppButton.text(
          label: l10n.emptyProductsAction,
          icon: AppIcons.add,
          onPressed: () {},
        ),
      ),
    ),
    const CatalogTitle('Segmented control'),
    const _Pad(SegmentDemo()),
    const CatalogTitle('Chips'),
    _Pad(
      Wrap(
        spacing: AppSpacing.s8,
        children: [
          AppChip(label: 'Futbolka, qora, M', onTap: () {}),
          AppChip(label: 'Telefon gʻilofi', selected: true, onTap: () {}),
          AppChip(label: 'Instagram', icon: AppIcons.channel, onTap: () {}),
          const AppChip(label: 'Telegram', onTap: null),
        ],
      ),
    ),
    const CatalogTitle('Bottom bar'),
    AppBottomBar(current: AppTab.products, onSelect: (_) {}, onAdd: () {}),
  ];
}

List<Widget> _fields(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  final symbol = catalogMoney(context).symbol;
  return [
    const CatalogTitle('Money and quantity'),
    _Pad(
      FieldPair(
        leading: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FieldLabel(l10n.fieldQuantity),
            const StepperDemo(initial: 2),
          ],
        ),
        trailing: ControllerHost(
          text: _n(context, 85000),
          builder: (controller) => MoneyField(
            controller: controller,
            symbol: symbol,
            allowDecimals: false,
            label: l10n.fieldPrice,
          ),
        ),
      ),
    ),
    _Pad(
      ControllerHost(
        text: '1,234,5',
        builder: (controller) => MoneyField(
          controller: controller,
          symbol: symbol,
          label: l10n.fieldPrice,
          errorText: l10n.amountInvalid,
        ),
      ),
    ),
    const _Pad(StepperDemo(initial: 1)),
    _Pad(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AmountLine(label: l10n.fieldTotal, value: _n(context, 170000)),
          AmountLine(
            label: l10n.adjustmentChangeLabel,
            value: l10n.piecesCount('−2'),
            detail: l10n.adjustmentLossValue(_n(context, 22000)),
          ),
          FieldError(l10n.errorAmountMissing),
        ],
      ),
    ),
    const CatalogTitle('Text'),
    _Pad(
      ControllerHost(
        builder: (controller) => AppTextField(
          controller: controller,
          label: l10n.fieldProduct,
          hint: l10n.searchHint,
          maxLength: 100,
        ),
      ),
    ),
    _Pad(
      ControllerHost(
        builder: (controller) => AppSearchField(controller: controller),
      ),
    ),
    const CatalogTitle('Product picker'),
    const _Pad(PickerDemo(query: '')),
    const _Pad(PickerDemo(query: 'sum')),
    const _Pad(PickerDemo(query: 'Ruchka')),
  ];
}

List<Widget> _data(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  final money = catalogMoney(context);
  final december = formatMonthTitle(YearMonth(2026, 12), l10n.localeName);
  final november = formatMonthTitle(YearMonth(2026, 11), l10n.localeName);
  return [
    const CatalogTitle('Month switcher'),
    _Pad(MonthSwitcher(title: december, onPrevious: () {}, onNext: null)),
    _Pad(
      MonthSwitcher(
        title: november,
        onPrevious: () {},
        onNext: () {},
        closed: true,
      ),
    ),
    _Pad(
      MonthSwitcher(
        title: november,
        onPrevious: () {},
        onNext: () {},
        status: l10n.monthOpenUntil(
          DateFormat('d MMMM', l10n.localeName).format(DateTime(2026, 12, 5)),
        ),
        statusIcon: AppIcons.date,
      ),
    ),
    const CatalogTitle('Month card'),
    _Pad(
      MonthCard(
        title: november,
        status: l10n.monthClosed,
        statusIcon: AppIcons.locked,
        onTap: () {},
        rows: [
          [
            StatTile(label: l10n.statProfit, value: _n(context, 12450000)),
            StatTile(
              label: l10n.statNetProfit,
              value: _n(context, -320000),
              tone: AmountTone.negative,
            ),
          ],
          [
            StatTile(label: l10n.statSales, value: _n(context, 38200000)),
            StatTile(
              label: l10n.statStockLeft,
              value: _n(context, 19800000),
              detail: l10n.piecesCount('214'),
            ),
          ],
        ],
      ),
    ),
    const CatalogTitle('Hero number'),
    _Pad(
      HeroNumber(
        label: l10n.statProfit,
        value: _n(context, 12450000),
        unit: money.symbol,
        tone: AmountTone.positive,
        caption:
            '${l10n.statSales} ${_n(context, 38200000)} − '
            '${_n(context, 25750000)}',
      ),
    ),
    _Pad(
      HeroNumber(
        label: l10n.statProfit,
        value: _n(context, -320000),
        unit: money.symbol,
        tone: AmountTone.negative,
      ),
    ),
    const CatalogTitle('Stat panel'),
    _Pad(
      StatPanel(
        rows: [
          [
            StatTile(label: l10n.statBought, value: _n(context, 30000000)),
            StatTile(
              label: l10n.statStockLeft,
              value: _n(context, 19800000),
              detail: l10n.piecesCount('214'),
            ),
          ],
          [
            StatTile(label: l10n.statExpenses, value: _n(context, 1300000)),
            StatTile(
              label: l10n.statNetProfit,
              value: '+${_n(context, 11150000)}',
              tone: AmountTone.positive,
            ),
          ],
          [
            StatTile(
              label: l10n.statOwedToMe,
              value: _n(context, 2400000),
              onTap: () {},
            ),
          ],
        ],
      ),
    ),
    const CatalogTitle('Banners'),
    _Pad(
      AppBanner(
        tone: BannerTone.warning,
        message: l10n.needsReviewBanner(2),
        onTap: () {},
      ),
    ),
    _Pad(
      AppBanner(
        message: l10n.reopenMonthBody,
        actionLabel: l10n.reopenMonthConfirm,
        onTap: () {},
      ),
    ),
    _Pad(AppBanner(tone: BannerTone.negative, message: l10n.amountInvalid)),
  ];
}

List<Widget> _lists(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return [
    ListHeader(l10n.dateToday),
    RecordRow(
      icon: AppIcons.sold,
      title: 'Futbolka, qora, M',
      subtitle: '${l10n.recordSold} · 2\u00A0×\u00A0${_n(context, 85000)}',
      amount: _n(context, 170000),
      onTap: () {},
    ),
    RecordRow(
      icon: AppIcons.bought,
      title: 'Telefon gʻilofi',
      subtitle: '${l10n.recordBought} · 20\u00A0×\u00A0${_n(context, 26000)}',
      amount: _n(context, 520000),
      onTap: () {},
    ),
    RecordRow(
      icon: AppIcons.sold,
      title: 'Ruchka, koʻk',
      subtitle: '${l10n.recordSold} · 10\u00A0×\u00A0${_n(context, 3000)}',
      amount: _n(context, 30000),
      needsReview: true,
      onTap: () {},
    ),
    RecordRow(
      icon: AppIcons.customer,
      title: 'Ali aka',
      subtitle: l10n.owedSince('1 dekabr'),
      amount: _n(context, 120000),
      amountTone: AmountTone.warning,
      amountDetail: l10n.owedOfTotal(_n(context, 200000)),
      warning: l10n.owedOverdueSince('5 dekabr'),
      onTap: () {},
    ),
    RecordRow(
      icon: AppIcons.sold,
      title:
          'Bolalar uchun qishki kurtka, koʻk, 7–8 yosh, kapyushonli, '
          'ichi moʻynali',
      subtitle: '${l10n.recordSold} · 1\u00A0×\u00A0${_n(context, 1250000)}',
      amount: _n(context, 1250000),
      onTap: () {},
    ),
    RecordRow(
      icon: AppIcons.expense,
      title: l10n.recordExpense,
      subtitle: 'Yetkazib berish',
      amount: _n(context, 45000),
      divider: false,
      onTap: () {},
    ),
    const CatalogTitle('List rows'),
    AppListRow(
      icon: AppIcons.date,
      label: l10n.fieldDate,
      value: l10n.dateToday,
      onTap: () {},
    ),
    AppListRow(
      icon: AppIcons.note,
      label: l10n.fieldMore,
      trailingIcon: AppIcons.expand,
      onTap: () {},
      divider: false,
    ),
    const CatalogTitle('Empty state'),
    EmptyState(
      icon: AppIcons.products,
      title: l10n.emptyProductsTitle,
      message: l10n.emptyProductsBody,
      actionLabel: l10n.emptyProductsAction,
      onAction: () {},
    ),
  ];
}

class SegmentDemo extends StatefulWidget {
  const SegmentDemo({super.key});

  @override
  State<SegmentDemo> createState() => _SegmentDemoState();
}

class _SegmentDemoState extends State<SegmentDemo> {
  bool _sold = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppSegmentedControl<bool>(
      segments: [
        AppSegment(value: true, label: l10n.recordSold, icon: AppIcons.sold),
        AppSegment(
          value: false,
          label: l10n.recordBought,
          icon: AppIcons.bought,
        ),
      ],
      selected: _sold,
      onChanged: (value) => setState(() => _sold = value),
    );
  }
}

class StepperDemo extends StatefulWidget {
  const StepperDemo({required this.initial, super.key});

  final int initial;

  @override
  State<StepperDemo> createState() => _StepperDemoState();
}

class _StepperDemoState extends State<StepperDemo> {
  late int _value = widget.initial;

  @override
  Widget build(BuildContext context) => QuantityStepper(
    value: _value,
    onChanged: (value) => setState(() => _value = value),
  );
}

class PickerDemo extends StatefulWidget {
  const PickerDemo({required this.query, this.autofocus = false, super.key});

  final String query;
  final bool autofocus;

  @override
  State<PickerDemo> createState() => _PickerDemoState();
}

class _PickerDemoState extends State<PickerDemo> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.query,
  );
  static const _products = [
    'Futbolka, qora, M',
    'Sumka, charm',
    'Sumka, mato',
    'Telefon gʻilofi',
    'Daftar A5, 96 varaq',
  ];
  static const _archived = ['Ruchka, koʻk'];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final query = _controller.text.trim().toLowerCase();
    final matches = _products
        .where((name) => query.isNotEmpty && name.toLowerCase().contains(query))
        .toList();
    final archived = _archived
        .where((name) => name.toLowerCase().startsWith(query))
        .firstOrNull;
    final exact = _products.any((name) => name.toLowerCase() == query);
    return ProductPicker(
      controller: _controller,
      autofocus: widget.autofocus,
      onQueryChanged: (_) => setState(() {}),
      recent: [
        for (final name in _products.take(4))
          PickerItem(title: name, onTap: () {}),
      ],
      results: [
        for (final name in matches)
          PickerItem(
            title: name,
            subtitle: l10n.inStockCount(l10n.piecesCount('12')),
            onTap: () {},
          ),
      ],
      createOption: query.isEmpty || exact
          ? null
          : PickerCreateOption(
              kind: archived != null
                  ? PickerCreateKind.restore
                  : PickerCreateKind.add,
              name: archived ?? _controller.text.trim(),
              onTap: () {},
            ),
    );
  }
}

/// Owns a [TextEditingController] for a demo field.
class ControllerHost extends StatefulWidget {
  const ControllerHost({required this.builder, this.text = '', super.key});

  final String text;
  final Widget Function(TextEditingController controller) builder;

  @override
  State<ControllerHost> createState() => _ControllerHostState();
}

class _ControllerHostState extends State<ControllerHost> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.text,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_controller);
}
