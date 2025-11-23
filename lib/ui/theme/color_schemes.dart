import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Esquemas de color para diferentes temas
class ColorSchemes {
  ColorSchemes._();

  /// Esquema de color oscuro
  static const ColorScheme darkColorScheme = ColorScheme.dark(
    primary: AppColors.primary,
    primaryContainer: AppColors.primaryDark,
    secondary: AppColors.primaryLight,
    secondaryContainer: AppColors.accentBlue,
    tertiary: AppColors.accentGreen,
    surface: AppColors.surface,
    surfaceContainerHighest: AppColors.surfaceLight,
    error: AppColors.error,
    onPrimary: AppColors.background,
    onSecondary: AppColors.background,
    onSurface: AppColors.textPrimary,
    onError: AppColors.textPrimary,
  );

  /// Esquema de color claro (opcional para futuro)
  static const ColorScheme lightColorScheme = ColorScheme.light(
    primary: Color(0xFFFFC107),
    primaryContainer: Color(0xFFFFD54F),
    secondary: Color(0xFFFFA000),
    surface: Color(0xFFFFFFFF),
    error: Color(0xFFF44336),
    onPrimary: Color(0xFF000000),
    onSecondary: Color(0xFF000000),
    onSurface: Color(0xFF000000),
    onError: Color(0xFFFFFFFF),
  );
}

