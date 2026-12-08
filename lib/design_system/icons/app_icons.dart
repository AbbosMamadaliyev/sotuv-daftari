import 'package:flutter/widgets.dart';

/// The one icon family: Phosphor 2.1 (MIT), bundled in assets/fonts/phosphor.
/// Regular weight everywhere; the fill weight only marks the selected bottom
/// bar item. Code points come from the package's `style.css`.
///
/// Every icon is a `const` so release builds tree-shake the font to the glyphs
/// actually used.
abstract final class AppIcons {
  static const String _regular = 'Phosphor';
  static const String _fill = 'PhosphorFill';

  // Bottom bar.
  static const IconData home = IconData(0xe2c2, fontFamily: _regular);
  static const IconData homeSelected = IconData(0xe2c2, fontFamily: _fill);
  static const IconData products = IconData(0xe390, fontFamily: _regular);
  static const IconData productsSelected = IconData(0xe390, fontFamily: _fill);
  static const IconData archive = IconData(0xe00c, fontFamily: _regular);
  static const IconData archiveSelected = IconData(0xe00c, fontFamily: _fill);
  static const IconData more = IconData(0xe204, fontFamily: _regular);
  static const IconData moreSelected = IconData(0xe204, fontFamily: _fill);
  static const IconData add = IconData(0xe3d4, fontFamily: _regular);

  // Record types.
  static const IconData sold = IconData(0xe092, fontFamily: _regular);
  static const IconData bought = IconData(0xe040, fontFamily: _regular);
  static const IconData expense = IconData(0xe3ec, fontFamily: _regular);
  static const IconData payment = IconData(0xea8c, fontFamily: _regular);
  static const IconData saleReturn = IconData(0xe08a, fontFamily: _regular);
  static const IconData adjustment = IconData(0xe434, fontFamily: _regular);

  // Actions.
  static const IconData back = IconData(0xe138, fontFamily: _regular);
  static const IconData forward = IconData(0xe13a, fontFamily: _regular);
  static const IconData expand = IconData(0xe136, fontFamily: _regular);
  static const IconData collapse = IconData(0xe13c, fontFamily: _regular);
  static const IconData close = IconData(0xe4f6, fontFamily: _regular);
  static const IconData check = IconData(0xe182, fontFamily: _regular);
  static const IconData search = IconData(0xe30c, fontFamily: _regular);
  static const IconData minus = IconData(0xe32a, fontFamily: _regular);
  static const IconData edit = IconData(0xe3b4, fontFamily: _regular);
  static const IconData delete = IconData(0xe4a6, fontFamily: _regular);
  static const IconData undo = IconData(0xe038, fontFamily: _regular);
  static const IconData filter = IconData(0xe266, fontFamily: _regular);

  // Status.
  static const IconData warning = IconData(0xe4e0, fontFamily: _regular);
  static const IconData error = IconData(0xe4e2, fontFamily: _regular);
  static const IconData info = IconData(0xe2ce, fontFamily: _regular);
  static const IconData locked = IconData(0xe308, fontFamily: _regular);
  static const IconData unlocked = IconData(0xe30a, fontFamily: _regular);
  static const IconData trendUp = IconData(0xe4ae, fontFamily: _regular);
  static const IconData trendDown = IconData(0xe4ac, fontFamily: _regular);
  static const IconData paid = IconData(0xe184, fontFamily: _regular);
  static const IconData overdue = IconData(0xe19a, fontFamily: _regular);

  // Fields.
  static const IconData date = IconData(0xe10a, fontFamily: _regular);
  static const IconData note = IconData(0xe348, fontFamily: _regular);
  static const IconData customer = IconData(0xe4c2, fontFamily: _regular);
  static const IconData channel = IconData(0xe470, fontFamily: _regular);
  static const IconData supplier = IconData(0xe4b4, fontFamily: _regular);
  static const IconData history = IconData(0xe1a0, fontFamily: _regular);

  // Settings and data.
  static const IconData settings = IconData(0xe270, fontFamily: _regular);
  static const IconData backup = IconData(0xe1ae, fontFamily: _regular);
  static const IconData restore = IconData(0xe1ac, fontFamily: _regular);
  static const IconData share = IconData(0xeaf0, fontFamily: _regular);
  static const IconData csv = IconData(0xeb1c, fontFamily: _regular);
  static const IconData reminders = IconData(0xe0ce, fontFamily: _regular);
  static const IconData language = IconData(0xe288, fontFamily: _regular);
  static const IconData currency = IconData(0xe78e, fontFamily: _regular);
  static const IconData privacy = IconData(0xe40c, fontFamily: _regular);
  static const IconData empty = IconData(0xe4aa, fontFamily: _regular);
}
