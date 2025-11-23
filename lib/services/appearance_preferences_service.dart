import 'package:shared_preferences/shared_preferences.dart';

/// Servicio para gestionar las preferencias de apariencia
/// Persiste las configuraciones de tema, tamaño de texto y color de acento
class AppearancePreferencesService {
  // Keys para SharedPreferences
  static const String _keyIsDarkTheme = 'is_dark_theme';
  static const String _keyTextScaleFactor = 'text_scale_factor';
  static const String _keyAccentColorIndex = 'accent_color_index';
  static const String _keyHasCustomPreferences = 'has_custom_appearance_preferences';

  // Valores por defecto
  static const bool _defaultIsDarkTheme = true;
  static const double _defaultTextScaleFactor = 1.0;
  static const int _defaultAccentColorIndex = 0; // Amarillo

  /// Verificar si hay preferencias personalizadas guardadas
  Future<bool> hasCustomPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyHasCustomPreferences) ?? false;
  }

  /// Obtener si el tema oscuro está activo
  Future<bool> getIsDarkTheme() async {
    final prefs = await SharedPreferences.getInstance();
    if (!(await hasCustomPreferences())) {
      return _defaultIsDarkTheme;
    }
    return prefs.getBool(_keyIsDarkTheme) ?? _defaultIsDarkTheme;
  }

  /// Guardar preferencia de tema
  Future<void> setIsDarkTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsDarkTheme, isDark);
    await prefs.setBool(_keyHasCustomPreferences, true);
  }

  /// Obtener el factor de escala del texto
  /// Rango: 0.85 (pequeño) a 1.15 (grande)
  Future<double> getTextScaleFactor() async {
    final prefs = await SharedPreferences.getInstance();
    if (!(await hasCustomPreferences())) {
      return _defaultTextScaleFactor;
    }
    return prefs.getDouble(_keyTextScaleFactor) ?? _defaultTextScaleFactor;
  }

  /// Guardar factor de escala del texto
  Future<void> setTextScaleFactor(double factor) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyTextScaleFactor, factor);
    await prefs.setBool(_keyHasCustomPreferences, true);
  }

  /// Obtener el índice del color de acento seleccionado
  Future<int> getAccentColorIndex() async {
    final prefs = await SharedPreferences.getInstance();
    if (!(await hasCustomPreferences())) {
      return _defaultAccentColorIndex;
    }
    return prefs.getInt(_keyAccentColorIndex) ?? _defaultAccentColorIndex;
  }

  /// Guardar índice del color de acento
  Future<void> setAccentColorIndex(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyAccentColorIndex, index);
    await prefs.setBool(_keyHasCustomPreferences, true);
  }

  /// Restaurar todos los ajustes a los valores por defecto
  Future<void> resetToDefaults() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyHasCustomPreferences, false);
    await prefs.remove(_keyIsDarkTheme);
    await prefs.remove(_keyTextScaleFactor);
    await prefs.remove(_keyAccentColorIndex);
  }

  /// Obtener todas las preferencias de una vez
  Future<AppearancePreferences> getPreferences() async {
    final isDark = await getIsDarkTheme();
    final textScale = await getTextScaleFactor();
    final accentIndex = await getAccentColorIndex();

    return AppearancePreferences(
      isDarkTheme: isDark,
      textScaleFactor: textScale,
      accentColorIndex: accentIndex,
    );
  }

  /// Guardar todas las preferencias de una vez
  Future<void> savePreferences(AppearancePreferences preferences) async {
    await setIsDarkTheme(preferences.isDarkTheme);
    await setTextScaleFactor(preferences.textScaleFactor);
    await setAccentColorIndex(preferences.accentColorIndex);
  }
}

/// Modelo para las preferencias de apariencia
class AppearancePreferences {
  final bool isDarkTheme;
  final double textScaleFactor;
  final int accentColorIndex;

  const AppearancePreferences({
    required this.isDarkTheme,
    required this.textScaleFactor,
    required this.accentColorIndex,
  });

  /// Crear preferencias por defecto
  factory AppearancePreferences.defaultValues() {
    return const AppearancePreferences(
      isDarkTheme: AppearancePreferencesService._defaultIsDarkTheme,
      textScaleFactor: AppearancePreferencesService._defaultTextScaleFactor,
      accentColorIndex: AppearancePreferencesService._defaultAccentColorIndex,
    );
  }

  /// Copiar con modificaciones
  AppearancePreferences copyWith({
    bool? isDarkTheme,
    double? textScaleFactor,
    int? accentColorIndex,
  }) {
    return AppearancePreferences(
      isDarkTheme: isDarkTheme ?? this.isDarkTheme,
      textScaleFactor: textScaleFactor ?? this.textScaleFactor,
      accentColorIndex: accentColorIndex ?? this.accentColorIndex,
    );
  }
}

