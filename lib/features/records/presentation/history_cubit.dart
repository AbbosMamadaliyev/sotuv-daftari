import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';
import 'package:sotuv_daftari/domain/records/record_feed.dart';

/// History's filter and search text (spec §5.4).
class HistoryCubit extends Cubit<RecordFilter> {
  HistoryCubit([super.initial = const RecordFilter()]);

  void search(String query) => emit(state.copyWith(query: query));

  void setKind(RecordKind? kind) => emit(state.copyWith(kind: () => kind));

  void setProduct(int? productId) =>
      emit(state.copyWith(productId: () => productId));

  void setMonth(YearMonth? month) => emit(state.copyWith(month: () => month));

  void toggleNeedsReview() =>
      emit(state.copyWith(needsReviewOnly: !state.needsReviewOnly));

  /// Clears the filters, keeps the search text.
  void clearFilters() => emit(state.cleared());
}
