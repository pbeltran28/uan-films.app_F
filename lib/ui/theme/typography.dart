import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Extensiones de tipografía personalizadas
class AppTextStyles {
  AppTextStyles._();

  /// Estilo para logos y branding
  static const TextStyle logo = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.primary,
    letterSpacing: 1.2,
  );

  /// Estilo para secciones de encabezado
  static const TextStyle sectionTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    letterSpacing: 0.15,
  );

  /// Estilo para subtítulos de películas
  static const TextStyle movieTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: 0.15,
  );

  /// Estilo para metadatos (año, duración, género)
  static const TextStyle metadata = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
    letterSpacing: 0.4,
  );

  /// Estilo para calificaciones
  static const TextStyle rating = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: AppColors.primary,
    letterSpacing: 0.15,
  );

  /// Estilo para enlaces
  static const TextStyle link = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.primary,
    decoration: TextDecoration.underline,
    letterSpacing: 0.25,
  );

  /// Estilo para mensajes de error
  static const TextStyle error = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: AppColors.error,
    letterSpacing: 0.4,
  );

  /// Estilo para placeholders
  static const TextStyle placeholder = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AppColors.textTertiary,
    letterSpacing: 0.25,
  );
}

