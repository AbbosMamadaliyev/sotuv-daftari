import 'package:flutter/widgets.dart';

/// Corner radii — one rule: controls and panels 12, overlays (sheets, dialogs)
/// 20, chips fully rounded, small marks 8. Nothing else.
abstract final class AppRadii {
  static const double small = 8;
  static const double control = 12;
  static const double overlay = 20;
  static const double pill = 999;

  static const BorderRadius smallBorder = BorderRadius.all(
    Radius.circular(small),
  );
  static const BorderRadius controlBorder = BorderRadius.all(
    Radius.circular(control),
  );
  static const BorderRadius overlayBorder = BorderRadius.all(
    Radius.circular(overlay),
  );
  static const BorderRadius overlayTop = BorderRadius.vertical(
    top: Radius.circular(overlay),
  );
  static const BorderRadius pillBorder = BorderRadius.all(
    Radius.circular(pill),
  );
}

/// Fixed sizes of controls and marks.
abstract final class AppSizes {
  /// Smallest touch target (spec §6.3: ≥ 48 dp).
  static const double minTouch = 48;

  /// Buttons and single-line inputs.
  static const double control = 52;

  /// Money/quantity inputs and the picked-product field.
  static const double controlLarge = 56;

  /// Search fields and chips (touch target still ≥ 48 with padding).
  static const double controlSmall = 44;

  static const double chip = 36;

  static const double icon = 24;
  static const double iconSmall = 20;
  static const double iconLarge = 28;

  /// Leading circle of a record row.
  static const double rowLeading = 40;

  /// Minimum height of list rows.
  static const double row = 64;

  /// Bottom bar content height (safe area added on top).
  static const double bottomBar = 64;

  /// Width of the centre "+" in the bottom bar.
  static const double addButtonWidth = 56;

  /// Sheet drag handle.
  static const double grabberWidth = 40;
  static const double grabberHeight = 5;

  static const double hairline = 1;
  static const double focusWidth = 2;

  /// Loading spinner inside buttons.
  static const double spinner = 20;
  static const double spinnerStroke = 2;
}
