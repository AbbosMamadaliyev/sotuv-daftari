import 'package:flutter/material.dart';
import 'package:sotuv_daftari/design_system/tokens/colors.dart';
import 'package:sotuv_daftari/design_system/tokens/typography.dart';

/// Short access to the design tokens: `context.colors.accent`,
/// `context.type.headline`.
extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;

  AppTypography get type => Theme.of(this).extension<AppTypography>()!;
}
