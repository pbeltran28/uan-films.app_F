import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/providers/theme_provider.dart';
import '../components/custom_app_bar.dart';
import '../components/custom_button.dart';

/// Pantalla de configuración de apariencia
class AppearanceScreen extends StatefulWidget {
  const AppearanceScreen({super.key});

  @override
  State<AppearanceScreen> createState() => _AppearanceScreenState();
}

class _AppearanceScreenState extends State<AppearanceScreen> {
  bool _isDarkTheme = true;
  double _textSizeSlider = 0.5; // Slider value (0.0 - 1.0)
  int _selectedAccentColor = 0; // Amarillo por defecto
  bool _isLoading = false;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    // Cargar valores actuales del provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
      setState(() {
        _isDarkTheme = themeProvider.isDarkTheme;
        _selectedAccentColor = themeProvider.accentColorIndex;
        
        // Convertir textScaleFactor (0.85-1.15) a slider (0.0-1.0)
        final factor = themeProvider.textScaleFactor;
        _textSizeSlider = (factor - 0.85) / (1.15 - 0.85);
      });
    });
  }

  // Convertir slider (0.0-1.0) a textScaleFactor (0.85-1.15)
  double _sliderToTextScale(double sliderValue) {
    return 0.85 + (sliderValue * (1.15 - 0.85));
  }

  void _handleThemeChange(bool isDark) {
    setState(() {
      _isDarkTheme = isDark;
      _hasChanges = true;
    });
  }

  void _handleTextSizeChange(double value) {
    setState(() {
      _textSizeSlider = value;
      _hasChanges = true;
    });
  }

  void _handleAccentColorChange(int index) {
    setState(() {
      _selectedAccentColor = index;
      _hasChanges = true;
    });
  }

  Future<void> _handleSave() async {
    setState(() => _isLoading = true);

    try {
      final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
      
      // Guardar todas las preferencias
      await themeProvider.updatePreferences(
        isDarkTheme: _isDarkTheme,
        textScaleFactor: _sliderToTextScale(_textSizeSlider),
        accentColorIndex: _selectedAccentColor,
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _hasChanges = false;
      });

      // Mostrar mensaje de éxito
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Configuración de apariencia guardada!'),
          backgroundColor: AppColors.success,
          duration: Duration(seconds: 2),
        ),
      );

      // Volver a la pantalla anterior después de un breve delay
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar: $e'),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _handleResetToDefaults() async {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    
    setState(() {
      _isDarkTheme = true;
      _textSizeSlider = 0.5; // 1.0 scale factor
      _selectedAccentColor = 0; // Amarillo
      _hasChanges = true;
    });

    // Aplicar inmediatamente para vista previa
    await themeProvider.resetToDefaults();
    
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ajustes restaurados por defecto'),
        backgroundColor: AppColors.info,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkTheme;
    
    // Colores dinámicos según el tema actual
    final bgColor = isDarkMode ? AppColors.background : AppColors.background_Light;
    final surfaceColor = isDarkMode ? AppColors.surface : AppColors.surface_Light;
    final textPrimaryColor = isDarkMode ? AppColors.textPrimary : AppColors.textPrimary_Light;
    final textSecondaryColor = isDarkMode ? AppColors.textSecondary : AppColors.textSecondary_Light;
    final borderColor = isDarkMode ? AppColors.border : AppColors.border_Light;
    
    return Scaffold(
      backgroundColor: bgColor,
      appBar: const CustomAppBar(
        title: 'Apariencia',
        showBackButton: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tema
              Text(
                'Tema',
                style: AppTypography.h5.copyWith(color: textPrimaryColor),
              ),
              
              const SizedBox(height: 16),
              
              // Selector de tema
              Row(
                children: [
                  Expanded(
                    child: _buildThemeOption(
                      'Claro',
                      !_isDarkTheme,
                      () => _handleThemeChange(false),
                      surfaceColor,
                      borderColor,
                      textPrimaryColor,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildThemeOption(
                      'Oscuro',
                      _isDarkTheme,
                      () => _handleThemeChange(true),
                      surfaceColor,
                      borderColor,
                      textPrimaryColor,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 32),
              
              // Tamaño del texto
              Text(
                'Tamaño del Texto',
                style: AppTypography.h5.copyWith(color: textPrimaryColor),
              ),
              
              const SizedBox(height: 8),
              
              Text(
                'Así se verá el texto en las reseñas y descripciones de las películas.',
                style: AppTypography.bodySmall.copyWith(
                  color: textSecondaryColor,
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Slider de tamaño de texto
              Row(
                children: [
                  Text(
                    'A',
                    style: TextStyle(
                      fontSize: 14,
                      color: textSecondaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Expanded(
                    child: Slider(
                      value: _textSizeSlider,
                      onChanged: _handleTextSizeChange,
                      activeColor: AppColors.accentColorsList[_selectedAccentColor],
                      inactiveColor: surfaceColor,
                    ),
                  ),
                  Text(
                    'A',
                    style: TextStyle(
                      fontSize: 20,
                      color: textSecondaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 32),
              
              // Color de acento
              Text(
                'Color de Acento',
                style: AppTypography.h5.copyWith(color: textPrimaryColor),
              ),
              
              const SizedBox(height: 8),
              
              Text(
                'Elige el color principal para botones y elementos destacados.',
                style: AppTypography.bodySmall.copyWith(
                  color: textSecondaryColor,
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Selector de colores
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(AppColors.accentColorsList.length, (index) {
                  return GestureDetector(
                    onTap: () => _handleAccentColorChange(index),
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppColors.accentColorsList[index],
                        shape: BoxShape.circle,
                        border: _selectedAccentColor == index
                            ? Border.all(
                                color: textPrimaryColor,
                                width: 3,
                              )
                            : null,
                      ),
                      child: _selectedAccentColor == index
                          ? Icon(
                              Icons.check,
                              color: _getContrastColor(AppColors.accentColorsList[index]),
                              size: 30,
                            )
                          : null,
                    ),
                  );
                }),
              ),
              
              const SizedBox(height: 48),
              
              // Botón de restaurar ajustes
              Center(
                child: TextButton(
                  onPressed: _isLoading ? null : _handleResetToDefaults,
                  child: Text(
                    'Restaurar ajustes por defecto',
                    style: TextStyle(
                      color: AppColors.accentColorsList[_selectedAccentColor],
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Botón de guardar cambios
              CustomButton(
                text: 'Guardar Cambios',
                isLoading: _isLoading,
                onPressed: (_isLoading || !_hasChanges) ? null : _handleSave,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThemeOption(
    String label, 
    bool isSelected, 
    VoidCallback onTap,
    Color surfaceColor,
    Color borderColor,
    Color textColor,
  ) {
    final accentColor = AppColors.accentColorsList[_selectedAccentColor];
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? accentColor : surfaceColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? accentColor : borderColor,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: AppTypography.bodyLarge.copyWith(
              color: isSelected ? _getContrastColor(accentColor) : textColor,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  /// Obtener color de contraste para texto sobre el color de acento
  Color _getContrastColor(Color backgroundColor) {
    // Calcular luminancia del color de fondo
    final luminance = backgroundColor.computeLuminance();
    
    // Si el color es claro (luminancia > 0.5), usar texto oscuro
    // Si el color es oscuro, usar texto claro
    return luminance > 0.5 ? Colors.black : Colors.white;
  }
}
