import 'package:flutter/material.dart';

/// Paleta de colores de UanFilms
/// Validada con Adobe Color - https://color.adobe.com/es/create/color-contrast-analyzer
/// 
/// Soporta tema oscuro y claro con acentos vibrantes
class AppColors {
  AppColors._();

  // ============================================
  // TEMA OSCURO (Dark Theme)
  // ============================================
  
  // Colores principales (Dark)
  static const Color primary = Color(0xFFFFC107); // Amarillo/Dorado
  static const Color primaryDark = Color(0xFFFFA000);
  static const Color primaryLight = Color(0xFFFFD54F);

  // Colores de fondo (Dark Theme)
  static const Color background = Color(0xFF121212);
  static const Color backgroundLight = Color(0xFF1E1E1E);
  static const Color surface = Color(0xFF2C2C2C);
  static const Color surfaceLight = Color(0xFF3A3A3A);

  // Colores de texto (Dark)
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color textTertiary = Color(0xFF808080);
  static const Color textDisabled = Color(0xFF5A5A5A);

  // Colores de borde y divisores (Dark)
  static const Color border = Color(0xFF3A3A3A);
  static const Color divider = Color(0xFF2C2C2C);

  // Colores de iconos (Dark)
  static const Color iconPrimary = Color(0xFFFFC107);
  static const Color iconSecondary = Color(0xFFB0B0B0);
  static const Color iconDisabled = Color(0xFF5A5A5A);

  // ============================================
  // TEMA CLARO (Light Theme)
  // ============================================
  
  // Colores principales (Light)
  static const Color primaryLight_Light = Color(0xFFFFB300); // Amarillo más oscuro para contraste
  static const Color primaryDark_Light = Color(0xFFF57C00);
  
  // Colores de fondo (Light Theme)
  static const Color background_Light = Color(0xFFFAFAFA);
  static const Color backgroundLight_Light = Color(0xFFFFFFFF);
  static const Color surface_Light = Color(0xFFFFFFFF);
  static const Color surfaceLight_Light = Color(0xFFF5F5F5);

  // Colores de texto (Light)
  static const Color textPrimary_Light = Color(0xFF1A1A1A);
  static const Color textSecondary_Light = Color(0xFF5A5A5A);
  static const Color textTertiary_Light = Color(0xFF808080);
  static const Color textDisabled_Light = Color(0xFFB0B0B0);

  // Colores de borde y divisores (Light)
  static const Color border_Light = Color(0xFFE0E0E0);
  static const Color divider_Light = Color(0xFFE8E8E8);

  // Colores de iconos (Light)
  static const Color iconPrimary_Light = Color(0xFFFFB300);
  static const Color iconSecondary_Light = Color(0xFF757575);
  static const Color iconDisabled_Light = Color(0xFFBDBDBD);

  // ============================================
  // COLORES DE ACENTO (para ambos temas)
  // ============================================
  
  // Amarillo/Dorado - Por defecto
  static const Color accentYellow = Color(0xFFFFC107);
  static const Color accentYellowDark = Color(0xFFFFA000);
  static const Color accentYellowLight = Color(0xFFFFD54F);
  
  // Azul
  static const Color accentBlue = Color(0xFF2196F3);
  static const Color accentBlueDark = Color(0xFF1976D2);
  static const Color accentBlueLight = Color(0xFF64B5F6);
  
  // Rojo/Coral
  static const Color accentRed = Color(0xFFE53935);
  static const Color accentRedDark = Color(0xFFC62828);
  static const Color accentRedLight = Color(0xFFEF5350);
  
  // Verde
  static const Color accentGreen = Color(0xFF43A047);
  static const Color accentGreenDark = Color(0xFF2E7D32);
  static const Color accentGreenLight = Color(0xFF66BB6A);

  /// Lista de colores de acento disponibles
  static const List<Color> accentColorsList = [
    accentYellow,  // Índice 0 - Por defecto
    accentBlue,    // Índice 1
    accentRed,     // Índice 2
    accentGreen,   // Índice 3
  ];

  /// Lista de nombres de colores de acento (para UI)
  static const List<String> accentColorsNames = [
    'Amarillo',
    'Azul',
    'Rojo',
    'Verde',
  ];

  // ============================================
  // COLORES SEMÁNTICOS (universales)
  // ============================================
  
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFF44336);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);

  // ============================================
  // OVERLAY Y SOMBRAS
  // ============================================
  
  static const Color overlay = Color(0x80000000);
  static const Color shadow = Color(0x40000000);
  static const Color overlay_Light = Color(0x60000000);
  static const Color shadow_Light = Color(0x20000000);

  // ============================================
  // RATING STARS
  // ============================================
  
  static const Color starFilled = Color(0xFFFFC107);
  static const Color starEmpty = Color(0xFF5A5A5A);
  static const Color starEmpty_Light = Color(0xFFE0E0E0);

  // ============================================
  // GRADIENTES
  // ============================================
  
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryDark, primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [background, backgroundLight],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient backgroundGradient_Light = LinearGradient(
    colors: [backgroundLight_Light, background_Light],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}


