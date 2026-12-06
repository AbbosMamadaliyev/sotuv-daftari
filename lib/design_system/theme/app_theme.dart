import 'package:flutter/material.dart';

/// TEMPORARY neutral theme (Phase 1). Replaced by the real design system in
/// Phase 4 — screens must not depend on anything here beyond `Theme.of`.
abstract final class AppTheme {
  static const Color _seed = Color(0xFF2E5E4E);

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: brightness),
  );
}
