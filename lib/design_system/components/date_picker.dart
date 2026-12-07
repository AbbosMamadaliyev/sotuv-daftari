import 'package:flutter/material.dart';

/// The app's date picker: a calendar on both platforms, because it can
/// disable single days (closed months, future dates — spec §4.7.7) while a
/// wheel can only limit a range. [hint] explains in plain words why some
/// days can't be chosen. [initial] must be selectable.
Future<DateTime?> showAppDatePicker(
  BuildContext context, {
  required DateTime initial,
  required DateTime first,
  required DateTime last,
  bool Function(DateTime day)? selectable,
  String? hint,
}) => showDatePicker(
  context: context,
  initialDate: initial,
  firstDate: first,
  lastDate: last,
  selectableDayPredicate: selectable,
  helpText: hint,
  initialEntryMode: DatePickerEntryMode.calendarOnly,
);
