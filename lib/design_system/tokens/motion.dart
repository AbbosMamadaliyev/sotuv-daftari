import 'package:flutter/widgets.dart';

/// Motion: minimal, purposeful, ≤ 200 ms, and off when the system asks for
/// reduced motion (`MediaQuery.disableAnimations`).
abstract final class AppMotion {
  /// Press feedback, small state flips.
  static const Duration fast = Duration(milliseconds: 120);

  /// Expanding sections, switching segments, content fades.
  static const Duration base = Duration(milliseconds: 180);

  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;

  /// [duration], or zero when the user turned animations off.
  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false
      ? Duration.zero
      : duration;
}
