import 'package:equatable/equatable.dart';
import 'package:sotuv_daftari/core/date/calendar_date.dart';
import 'package:sotuv_daftari/core/money/money.dart';

/// Built-in expense categories. Seeded once; their display name is localized
/// until the user renames them.
enum ExpenseCategoryKey {
  delivery,
  packaging,
  ads,
  marketplaceFee,
  rent,
  other,
}

/// A user-editable expense category (spec §3).
final class ExpenseCategory extends Equatable {
  const ExpenseCategory({
    required this.id,
    this.systemKey,
    this.customName,
    this.isArchived = false,
  }) : assert(
         systemKey != null || customName != null,
         'a category needs a system key or a name',
       );

  final int id;

  /// Set for seeded categories.
  final ExpenseCategoryKey? systemKey;

  /// The user's name; overrides the localized default of [systemKey].
  final String? customName;
  final bool isArchived;

  @override
  List<Object?> get props => [id, systemKey, customName, isArchived];
}

/// "Xarajat" (spec §3).
final class Expense extends Equatable {
  const Expense({
    required this.id,
    required this.amount,
    required this.categoryId,
    required this.date,
    required this.createdAt,
    required this.updatedAt,
    this.note,
  });

  final int id;

  /// > 0.
  final Money amount;
  final int categoryId;
  final CalendarDate date;
  final String? note;

  /// UTC.
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [
    id,
    amount,
    categoryId,
    date,
    note,
    createdAt,
    updatedAt,
  ];
}
