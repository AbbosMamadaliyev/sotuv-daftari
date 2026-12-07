import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/core/date/year_month.dart';

/// The month Home shows. `null` = the current month, so Home moves on by
/// itself when a new month starts (the current month is never stored).
final class HomeState extends Equatable {
  const HomeState({this.month});

  final YearMonth? month;

  /// The month to show today: the picked one, or [current]. A picked month
  /// after [current] (the clock went back) shows [current].
  YearMonth shown(YearMonth current) {
    final picked = month;
    return picked == null || picked.isAfter(current) ? current : picked;
  }

  @override
  List<Object?> get props => [month];
}

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(const HomeState());

  /// Shows [month]; the current month is stored as "current" (`null`).
  void show(YearMonth month, {required YearMonth current}) =>
      emit(HomeState(month: month == current ? null : month));
}
