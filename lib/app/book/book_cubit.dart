import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/domain/catalog/catalog_index.dart';
import 'package:sotuv_daftari/domain/entities/app_settings.dart';
import 'package:sotuv_daftari/domain/entities/book.dart';
import 'package:sotuv_daftari/domain/entities/currency.dart';
import 'package:sotuv_daftari/domain/ledger/ledger.dart';
import 'package:sotuv_daftari/domain/records/record_feed.dart';
import 'package:sotuv_daftari/domain/repositories/book_repository.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';

/// The latest book snapshot with everything derived from it once (the
/// ledger and the catalog lookups), plus the settings. Screens derive their
/// numbers from this with the pure domain functions (PLAN.md §4.2).
final class BookData {
  BookData({required this.book, required this.settings})
    : ledger = Ledger.compute(
        purchases: book.purchases,
        sales: book.sales,
        returns: book.returns,
        adjustments: book.adjustments,
      ),
      catalog = CatalogIndex.build(book),
      _records = _Lazy();

  BookData._(
    this.book,
    this.settings,
    this.ledger,
    this.catalog,
    this._records,
  );

  final Book book;
  final AppSettings settings;
  final Ledger ledger;
  final CatalogIndex catalog;
  final _Lazy<RecordFeed> _records;

  /// Every dated record, newest first — built on first use (Home, History).
  RecordFeed get records => _records.value ??= RecordFeed.build(book, ledger);

  /// The app currency (falls back to UZS for an unknown stored code).
  AppCurrency get currency =>
      AppCurrency.fromCode(settings.currencyCode) ?? AppCurrency.fallback;

  /// Same book, new settings: the ledger is reused.
  BookData withSettings(AppSettings settings) =>
      BookData._(book, settings, ledger, catalog, _records);
}

/// A value computed once and shared by the [BookData] copies of one book.
final class _Lazy<T> {
  T? value;
}

/// `data` is `null` until the first book and settings have been read.
final class BookState extends Equatable {
  const BookState({this.data});

  final BookData? data;

  @override
  List<Object?> get props => [data];
}

/// App-scoped read model: listens to the live book and the settings row and
/// computes the ledger once per change, not per screen.
class BookCubit extends Cubit<BookState> {
  BookCubit({
    required BookRepository books,
    required SettingsRepository settings,
  }) : super(const BookState()) {
    _bookSubscription = books.watchBook().listen(_onBook, onError: _onError);
    _settingsSubscription = settings.watch().listen(
      _onSettings,
      onError: _onError,
    );
  }

  late final StreamSubscription<Book> _bookSubscription;
  late final StreamSubscription<AppSettings> _settingsSubscription;
  Book? _book;
  AppSettings? _settings;

  void _onBook(Book book) {
    _book = book;
    final settings = _settings;
    if (settings != null) {
      emit(
        BookState(
          data: BookData(book: book, settings: settings),
        ),
      );
    }
  }

  void _onSettings(AppSettings settings) {
    _settings = settings;
    final current = state.data;
    if (current != null) {
      emit(BookState(data: current.withSettings(settings)));
    } else if (_book != null) {
      emit(
        BookState(
          data: BookData(book: _book!, settings: settings),
        ),
      );
    }
  }

  void _onError(Object error, StackTrace stack) {
    // Keep showing the last good snapshot; the next commit re-reads.
    debugPrint('[book] read failed: $error\n$stack');
  }

  @override
  Future<void> close() async {
    await _bookSubscription.cancel();
    await _settingsSubscription.cancel();
    return super.close();
  }
}
