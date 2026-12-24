import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static ThemeData get light {
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.accent,
        primary: AppColors.ink,
        surface: Colors.white,
        onSurface: AppColors.ink,
        error: AppColors.danger,
      ),
      scaffoldBackgroundColor: Colors.transparent,
    );

    return base.copyWith(
      chipTheme: base.chipTheme.copyWith(
        showCheckmark: false,
        backgroundColor: AppColors.fieldFill,
        selectedColor: AppColors.ink,
        side: const BorderSide(color: Colors.white),
        shape: const StadiumBorder(),
        labelStyle: base.textTheme.labelLarge?.copyWith(
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? Colors.white
                : AppColors.ink,
          ),
        ),
      ),
      textTheme: _textTheme(
        base.textTheme.apply(
          bodyColor: AppColors.ink,
          displayColor: AppColors.ink,
        ),
      ),
    );
  }

  /// Adjusts the base styles instead of replacing them, so they keep the
  /// theme's font family.
  static TextTheme _textTheme(TextTheme base) => base.copyWith(
    displaySmall: base.displaySmall?.copyWith(
      fontSize: 34,
      letterSpacing: -0.8,
    ),
    headlineSmall: base.headlineSmall?.copyWith(
      fontSize: 26,
      fontWeight: FontWeight.w500,
      letterSpacing: -0.5,
    ),
    titleMedium: base.titleMedium?.copyWith(fontSize: 17, letterSpacing: -0.2),
    bodyMedium: base.bodyMedium?.copyWith(fontSize: 15, letterSpacing: 0),
    bodySmall: base.bodySmall?.copyWith(
      fontSize: 13,
      letterSpacing: 0,
      color: AppColors.muted,
    ),
  );
}
