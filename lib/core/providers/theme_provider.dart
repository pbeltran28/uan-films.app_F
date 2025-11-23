import 'package:flutter/material.dart';
import '../../services/appearance_preferences_service.dart';
import '../constants/app_colors.dart';

/// Provider para gestionar el tema de la aplicación
/// Notifica a los widgets cuando cambian las preferencias de apariencia
class ThemeProvider extends ChangeNotifier {
  final AppearancePreferencesService _preferencesService;
  
  AppearancePreferences _preferences = AppearancePreferences.defaultValues();
  bool _isInitialized = false;

  ThemeProvider(this._preferencesService);

  // Getters
  bool get isDarkTheme => _preferences.isDarkTheme;
  double get textScaleFactor => _preferences.textScaleFactor;
  int get accentColorIndex => _preferences.accentColorIndex;
  bool get isInitialized => _isInitialized;
  
  Color get accentColor => AppColors.accentColorsList[_preferences.accentColorIndex];

  /// Inicializar preferencias desde el almacenamiento
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      _preferences = await _preferencesService.getPreferences();
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error al cargar preferencias de apariencia: $e');
      _preferences = AppearancePreferences.defaultValues();
      _isInitialized = true;
      notifyListeners();
    }
  }

  /// Cambiar tema (claro/oscuro)
  Future<void> setTheme(bool isDark) async {
    if (_preferences.isDarkTheme == isDark) return;
    
    _preferences = _preferences.copyWith(isDarkTheme: isDark);
    notifyListeners();
    
    await _preferencesService.setIsDarkTheme(isDark);
  }

  /// Cambiar factor de escala del texto
  Future<void> setTextScaleFactor(double factor) async {
    // Limitar el rango entre 0.85 y 1.15
    final clampedFactor = factor.clamp(0.85, 1.15);
    
    if (_preferences.textScaleFactor == clampedFactor) return;
    
    _preferences = _preferences.copyWith(textScaleFactor: clampedFactor);
    notifyListeners();
    
    await _preferencesService.setTextScaleFactor(clampedFactor);
  }

  /// Cambiar color de acento
  Future<void> setAccentColor(int colorIndex) async {
    if (_preferences.accentColorIndex == colorIndex) return;
    
    if (colorIndex < 0 || colorIndex >= AppColors.accentColorsList.length) {
      debugPrint('Índice de color de acento inválido: $colorIndex');
      return;
    }
    
    _preferences = _preferences.copyWith(accentColorIndex: colorIndex);
    notifyListeners();
    
    await _preferencesService.setAccentColorIndex(colorIndex);
  }

  /// Restaurar ajustes por defecto
  Future<void> resetToDefaults() async {
    _preferences = AppearancePreferences.defaultValues();
    notifyListeners();
    
    await _preferencesService.resetToDefaults();
  }

  /// Guardar todas las preferencias actuales
  Future<void> saveCurrentPreferences() async {
    await _preferencesService.savePreferences(_preferences);
  }

  /// Actualizar múltiples preferencias a la vez
  Future<void> updatePreferences({
    bool? isDarkTheme,
    double? textScaleFactor,
    int? accentColorIndex,
  }) async {
    bool hasChanges = false;

    if (isDarkTheme != null && isDarkTheme != _preferences.isDarkTheme) {
      hasChanges = true;
    }
    
    if (textScaleFactor != null && textScaleFactor != _preferences.textScaleFactor) {
      hasChanges = true;
    }
    
    if (accentColorIndex != null && accentColorIndex != _preferences.accentColorIndex) {
      hasChanges = true;
    }

    if (!hasChanges) return;

    _preferences = _preferences.copyWith(
      isDarkTheme: isDarkTheme,
      textScaleFactor: textScaleFactor,
      accentColorIndex: accentColorIndex,
    );
    
    notifyListeners();
    await _preferencesService.savePreferences(_preferences);
  }
}







