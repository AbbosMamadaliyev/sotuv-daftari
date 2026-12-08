import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sotuv_daftari/app/backup/backup_controller.dart';
import 'package:sotuv_daftari/app/book/book_cubit.dart';
import 'package:sotuv_daftari/app/dev/dev_appearance.dart';
import 'package:sotuv_daftari/app/di.dart';
import 'package:sotuv_daftari/app/locale_resolution.dart';
import 'package:sotuv_daftari/app/onboarding/set_up_gate.dart';
import 'package:sotuv_daftari/app/reminders/reminder_sync.dart';
import 'package:sotuv_daftari/app/reminders/reminder_sync_scope.dart';
import 'package:sotuv_daftari/app/router.dart';
import 'package:sotuv_daftari/app/routes.dart';
import 'package:sotuv_daftari/app/today/today_cubit.dart';
import 'package:sotuv_daftari/core/clock.dart';
import 'package:sotuv_daftari/data/backup/backup_format.dart';
import 'package:sotuv_daftari/data/platform/device_files.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/domain/repositories/expense_repository.dart';
import 'package:sotuv_daftari/domain/repositories/product_repository.dart';
import 'package:sotuv_daftari/domain/repositories/record_repositories.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';
import 'package:sotuv_daftari/features/quick_add/presentation/quick_add_cubit.dart';
import 'package:sotuv_daftari/features/records/presentation/record_actions.dart';
import 'package:sotuv_daftari/features/records/presentation/record_form.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// The app root: reads the registered dependencies once (`configureDependencies`
/// must have run) and hands them down through providers.
class App extends StatefulWidget {
  const App({
    required this.clock,
    required this.setUp,
    this.languageCode,
    super.key,
  });

  final Clock clock;

  /// Whether the first-launch screens are done (`resolveSetUp`); when not,
  /// the app opens on them.
  final bool setUp;

  /// The language stored in Settings, read before the first frame so a
  /// chosen Russian doesn't open in Uzbek for a moment; the live settings
  /// take over once the book has loaded.
  final String? languageCode;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  /// Opens when the first-launch screens finish, or when the settings say
  /// so (a restored backup counts as set up).
  late final SetUpGate _gate = SetUpGate(open: widget.setUp);

  /// Replaced after a restore: every screen starts over on Home.
  late GoRouter _router = createRouter(_gate);

  /// Bumped after a restore; the key rebuilds everything under the app's
  /// providers (screens, sheets, snackbars, form state).
  int _session = 0;

  /// An Undo of a restore is running: its own message offers no Undo (the
  /// book it replaced stays reachable from Backup).
  bool _undoingRestore = false;
  final GlobalKey<ScaffoldMessengerState> _messenger = GlobalKey();
  late final BookCubit _book = BookCubit(books: getIt(), settings: getIt());
  late final StreamSubscription<BookState> _setUpWatch;

  /// Today's date for screens; catches up when the app comes back.
  late final TodayCubit _today = TodayCubit(widget.clock);
  late final AppLifecycleListener _lifecycle;

  /// App-scoped so the quick-add draft survives dismissing the sheet.
  late final QuickAddCubit _quickAdd = QuickAddCubit(
    book: _book,
    products: getIt(),
    sales: getIt(),
    purchases: getIt(),
    clock: widget.clock,
  );

  /// Delete / undo of any record (History, Home, product history).
  late final RecordActions _recordActions = RecordActions(
    sales: getIt(),
    purchases: getIt(),
    returns: getIt(),
    adjustments: getIt(),
    payments: getIt(),
    expenses: getIt(),
  );

  /// Unsaved forms of expenses, payments, returns and corrections.
  final FormDrafts _drafts = FormDrafts();

  /// Debt reminders on the phone follow the book.
  late final ReminderSync _reminders = ReminderSync(
    scheduler: getIt(),
    clock: widget.clock,
  );

  /// Backup and restore (Settings → Backup, Home's nudge).
  late final BackupController _backup = BackupController(
    store: getIt(),
    settings: getIt(),
    files: getIt(),
    clock: widget.clock,
    work: getIt(),
    onRestored: _restored,
  );

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _resume);
    _setUpWatch = _book.stream.listen((state) {
      if (state.data?.settings.onboardingDone ?? false) _gate.open();
    });
    // A tapped reminder opens the customer's debts (Home tab).
    unawaited(
      _reminders.start(
        onOpen: (key) => _router.go(AppRoutes.owedCustomer(key)),
      ),
    );
  }

  void _resume() {
    _today.refresh();
    unawaited(_reminders.resume());
  }

  /// The book was replaced: drafts and screens hold ids of records that are
  /// gone (or now mean other records), so they all start over on Home.
  void _restored(RestoredBackup restored) {
    final offerUndo = restored.hasSafetyCopy && !_undoingRestore;
    _drafts.clear();
    _quickAdd.discardDraft();
    // A restored book is set up: the new router starts on Home, not on the
    // first-launch screens a restore may have been started from.
    _gate.open();
    final old = _router;
    setState(() {
      _router = createRouter(_gate);
      _session++;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      old.dispose();
      final messenger = _messenger.currentState;
      final context = _messenger.currentContext;
      if (messenger == null || context == null) return;
      final l10n = AppLocalizations.of(context);
      final message = restored.backup.kind == BackupKind.safetyCopy
          ? l10n.restoredPutBackMessage
          : l10n.restoredMessage;
      if (!offerUndo) {
        showMessageSnackBarOn(messenger, message);
        return;
      }
      showUndoSnackBarOn(
        messenger,
        message: message,
        undoLabel: l10n.actionUndo,
        onUndo: () => unawaited(_undoRestore(l10n)),
      );
    });
  }

  /// Puts back the data the last restore replaced (the safety copy).
  Future<void> _undoRestore(AppLocalizations l10n) async {
    final copy = await _backup.readSafetyCopy();
    final RestoreResult result;
    if (copy == null) {
      result = RestoreResult.failed;
    } else {
      _undoingRestore = true;
      try {
        result = await _backup.restore(copy);
      } finally {
        _undoingRestore = false;
      }
    }
    final messenger = _messenger.currentState;
    if (result == RestoreResult.restored || messenger == null) return;
    showMessageSnackBarOn(
      messenger,
      copy == null
          ? l10n.backupSafetyCopyUnreadable
          : result == RestoreResult.safetyCopyFailed
          ? l10n.backupSafetyCopyFailed
          : l10n.backupRestoreFailed,
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_setUpWatch.cancel());
    _reminders.dispose();
    _backup.dispose();
    _router.dispose();
    _gate.dispose();
    _quickAdd.close();
    _book.close();
    _today.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<Clock>.value(value: widget.clock),
        RepositoryProvider<ProductRepository>.value(value: getIt()),
        RepositoryProvider<SaleRepository>.value(value: getIt()),
        RepositoryProvider<PurchaseRepository>.value(value: getIt()),
        RepositoryProvider<SettingsRepository>.value(value: getIt()),
        RepositoryProvider<ExpenseRepository>.value(value: getIt()),
        RepositoryProvider<SaleReturnRepository>.value(value: getIt()),
        RepositoryProvider<StockAdjustmentRepository>.value(value: getIt()),
        RepositoryProvider<DebtPaymentRepository>.value(value: getIt()),
        RepositoryProvider<RecordActions>.value(value: _recordActions),
        RepositoryProvider<FormDrafts>.value(value: _drafts),
        RepositoryProvider<ReminderSync>.value(value: _reminders),
        RepositoryProvider<BackupController>.value(value: _backup),
        RepositoryProvider<DeviceFiles>.value(value: getIt()),
        RepositoryProvider<SetUpGate>.value(value: _gate),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: _book),
          BlocProvider.value(value: _today),
          BlocProvider.value(value: _quickAdd),
        ],
        child: BlocSelector<BookCubit, BookState, String?>(
          bloc: _book,
          selector: (state) => state.data == null
              ? widget.languageCode
              : state.data!.settings.languageCode,
          builder: (context, languageCode) => _materialApp(languageCode),
        ),
      ),
    );
  }

  Widget _materialApp(String? languageCode) {
    return ValueListenableBuilder<DevAppearance>(
      valueListenable: devAppearance,
      builder: (context, dev, _) => MaterialApp.router(
        key: ValueKey(_session),
        scaffoldMessengerKey: _messenger,
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: dev.themeMode,
        locale: dev.locale ?? resolveAppLocale(languageCode),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: supportedAppLocales,
        routerConfig: _router,
        builder: (context, child) {
          final app = ReminderSyncScope(sync: _reminders, child: child!);
          final scale = dev.textScale;
          if (scale == null) return app;
          return MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: app,
          );
        },
      ),
    );
  }
}
