import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_typography.dart';

/// Configuración del tema de la aplicación UanFilms
class AppTheme {
  AppTheme._();

  /// Crear tema oscuro con color de acento personalizado
  static ThemeData darkTheme({Color? accentColor}) {
    final primaryColor = accentColor ?? AppColors.primary;
    
    return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    
    // Colores principales
    primaryColor: primaryColor,
    scaffoldBackgroundColor: AppColors.background,
    
    // Color Scheme - Usar todos los colores predefinidos de AppColors
    colorScheme: ColorScheme.dark(
      primary: primaryColor,
      onPrimary: AppColors.background,
      primaryContainer: AppColors.primaryDark,
      onPrimaryContainer: AppColors.background,
      secondary: primaryColor.withValues(alpha: 0.8),
      onSecondary: AppColors.background,
      secondaryContainer: AppColors.surfaceLight,
      onSecondaryContainer: AppColors.textPrimary,
      tertiary: AppColors.primaryLight,
      onTertiary: AppColors.background,
      tertiaryContainer: AppColors.surface,
      onTertiaryContainer: AppColors.textPrimary,
      error: AppColors.error,
      onError: AppColors.textPrimary,
      errorContainer: AppColors.error.withValues(alpha: 0.2),
      onErrorContainer: AppColors.error,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      surfaceContainerHighest: AppColors.surfaceLight,
      surfaceContainerHigh: AppColors.surface,
      surfaceContainer: AppColors.surface,
      surfaceContainerLow: AppColors.backgroundLight,
      surfaceContainerLowest: AppColors.background,
      outline: AppColors.border,
      outlineVariant: AppColors.divider,
      shadow: AppColors.shadow,
      scrim: AppColors.overlay,
      inverseSurface: AppColors.textPrimary,
      onInverseSurface: AppColors.background,
      inversePrimary: AppColors.background,
      surfaceTint: primaryColor,
    ),

    // Tipografía
    textTheme: const TextTheme(
      displayLarge: AppTypography.h1,
      displayMedium: AppTypography.h2,
      displaySmall: AppTypography.h3,
      headlineMedium: AppTypography.h4,
      headlineSmall: AppTypography.h5,
      bodyLarge: AppTypography.bodyLarge,
      bodyMedium: AppTypography.bodyMedium,
      bodySmall: AppTypography.bodySmall,
      titleLarge: AppTypography.subtitle1,
      titleMedium: AppTypography.subtitle2,
      labelLarge: AppTypography.button,
    ),

    // AppBar
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      elevation: 0,
      centerTitle: true,
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
      titleTextStyle: AppTypography.h4.copyWith(color: AppColors.textPrimary),
    ),

    // Bottom Navigation Bar
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: AppColors.background,
      selectedItemColor: primaryColor,
      unselectedItemColor: AppColors.iconSecondary,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),

    // Cards
    cardTheme: const CardThemeData(
      color: AppColors.surface,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),

    // Input Decoration
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: primaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
      labelStyle: AppTypography.label,
      hintStyle: AppTypography.bodyMedium.copyWith(
        color: AppColors.textTertiary,
      ),
      errorStyle: AppTypography.bodySmall.copyWith(
        color: AppColors.error,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    ),

    // Elevated Button
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: AppColors.background,
        elevation: 2,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: AppTypography.button,
      ),
    ),

    // Text Button
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primaryColor,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        textStyle: AppTypography.button,
      ),
    ),

    // Outlined Button
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primaryColor,
        side: BorderSide(color: primaryColor),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: AppTypography.button,
      ),
    ),

    // Icon Theme
    iconTheme: IconThemeData(
      color: primaryColor,
      size: 24,
    ),

    // Divider
    dividerTheme: const DividerThemeData(
      color: AppColors.divider,
      thickness: 1,
      space: 1,
    ),
    
    // Divider Color (para usar con Divider widget)
    dividerColor: AppColors.divider,

    // Chip
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surface,
      deleteIconColor: AppColors.textSecondary,
      labelStyle: AppTypography.bodySmall,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),

    // Dialog
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.surface,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      titleTextStyle: AppTypography.h4,
      contentTextStyle: AppTypography.bodyMedium,
    ),

    // Switch
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return primaryColor;
        }
        return AppColors.textSecondary;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return primaryColor.withValues(alpha: 0.5);
        }
        return AppColors.surface;
      }),
    ),

    // Slider
    sliderTheme: SliderThemeData(
      activeTrackColor: primaryColor,
      inactiveTrackColor: AppColors.surface,
      thumbColor: primaryColor,
      overlayColor: primaryColor.withValues(alpha: 0.12),
    ),
    );
  }

  /// Crear tema claro con color de acento personalizado
  static ThemeData lightTheme({Color? accentColor}) {
    final primaryColor = accentColor ?? AppColors.primaryLight_Light;
    
    return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    
    // Colores principales
    primaryColor: primaryColor,
    scaffoldBackgroundColor: AppColors.background_Light,
    
    // Color Scheme - Usar todos los colores predefinidos de AppColors para tema claro
    colorScheme: ColorScheme.light(
      primary: primaryColor,
      onPrimary: Colors.white,
      primaryContainer: AppColors.primaryDark_Light,
      onPrimaryContainer: AppColors.textPrimary_Light,
      secondary: primaryColor.withValues(alpha: 0.8),
      onSecondary: Colors.white,
      secondaryContainer: AppColors.surfaceLight_Light,
      onSecondaryContainer: AppColors.textPrimary_Light,
      tertiary: AppColors.primaryLight_Light,
      onTertiary: Colors.white,
      tertiaryContainer: AppColors.surface_Light,
      onTertiaryContainer: AppColors.textPrimary_Light,
      error: AppColors.error,
      onError: Colors.white,
      errorContainer: AppColors.error.withValues(alpha: 0.2),
      onErrorContainer: AppColors.error,
      surface: AppColors.surface_Light,
      onSurface: AppColors.textPrimary_Light,
      onSurfaceVariant: AppColors.textSecondary_Light,
      surfaceContainerHighest: AppColors.surfaceLight_Light,
      surfaceContainerHigh: AppColors.surface_Light,
      surfaceContainer: AppColors.surface_Light,
      surfaceContainerLow: AppColors.backgroundLight_Light,
      surfaceContainerLowest: AppColors.background_Light,
      outline: AppColors.border_Light,
      outlineVariant: AppColors.divider_Light,
      shadow: AppColors.shadow_Light,
      scrim: AppColors.overlay_Light,
      inverseSurface: AppColors.textPrimary_Light,
      onInverseSurface: AppColors.background_Light,
      inversePrimary: AppColors.background_Light,
      surfaceTint: primaryColor,
    ),

    // Tipografía
    textTheme: TextTheme(
      displayLarge: AppTypography.h1.copyWith(color: AppColors.textPrimary_Light),
      displayMedium: AppTypography.h2.copyWith(color: AppColors.textPrimary_Light),
      displaySmall: AppTypography.h3.copyWith(color: AppColors.textPrimary_Light),
      headlineMedium: AppTypography.h4.copyWith(color: AppColors.textPrimary_Light),
      headlineSmall: AppTypography.h5.copyWith(color: AppColors.textPrimary_Light),
      bodyLarge: AppTypography.bodyLarge.copyWith(color: AppColors.textPrimary_Light),
      bodyMedium: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary_Light),
      bodySmall: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary_Light),
      titleLarge: AppTypography.subtitle1.copyWith(color: AppColors.textPrimary_Light),
      titleMedium: AppTypography.subtitle2.copyWith(color: AppColors.textSecondary_Light),
      labelLarge: AppTypography.button,
    ),

    // AppBar
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.backgroundLight_Light,
      elevation: 0,
      centerTitle: true,
      iconTheme: const IconThemeData(color: AppColors.textPrimary_Light),
      titleTextStyle: AppTypography.h4.copyWith(color: AppColors.textPrimary_Light),
    ),

    // Bottom Navigation Bar
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: AppColors.backgroundLight_Light,
      selectedItemColor: primaryColor,
      unselectedItemColor: AppColors.iconSecondary_Light,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),

    // Cards
    cardTheme: const CardThemeData(
      color: AppColors.surface_Light,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),

    // Input Decoration
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface_Light,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border_Light),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border_Light),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: primaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
      labelStyle: AppTypography.label.copyWith(color: AppColors.textSecondary_Light),
      hintStyle: AppTypography.bodyMedium.copyWith(
        color: AppColors.textTertiary_Light,
      ),
      errorStyle: AppTypography.bodySmall.copyWith(
        color: AppColors.error,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    ),

    // Elevated Button
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: AppTypography.button,
      ),
    ),

    // Text Button
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primaryColor,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        textStyle: AppTypography.button,
      ),
    ),

    // Outlined Button
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primaryColor,
        side: BorderSide(color: primaryColor),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: AppTypography.button,
      ),
    ),

    // Icon Theme
    iconTheme: IconThemeData(
      color: primaryColor,
      size: 24,
    ),

    // Divider
    dividerTheme: const DividerThemeData(
      color: AppColors.divider_Light,
      thickness: 1,
      space: 1,
    ),
    
    // Divider Color (para usar con Divider widget)
    dividerColor: AppColors.divider_Light,

    // Chip
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surfaceLight_Light,
      deleteIconColor: AppColors.textSecondary_Light,
      labelStyle: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary_Light),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),

    // Dialog
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface_Light,
      elevation: 8,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      titleTextStyle: AppTypography.h4.copyWith(color: AppColors.textPrimary_Light),
      contentTextStyle: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary_Light),
    ),

    // Switch
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return primaryColor;
        }
        return AppColors.textSecondary_Light;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return primaryColor.withValues(alpha: 0.5);
        }
        return AppColors.surfaceLight_Light;
      }),
    ),

    // Slider
    sliderTheme: SliderThemeData(
      activeTrackColor: primaryColor,
      inactiveTrackColor: AppColors.surfaceLight_Light,
      thumbColor: primaryColor,
      overlayColor: primaryColor.withValues(alpha: 0.12),
    ),
    );
  }
}

