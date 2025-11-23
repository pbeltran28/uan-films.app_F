import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/router/app_router.dart';
import '../../services/privacy_service.dart';
import '../../data/local/model/privacy_settings_model.dart';
import '../components/custom_app_bar.dart';
import '../components/custom_button.dart';

/// Pantalla de privacidad y seguridad
class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  bool _privateProfile = false;
  int _activityVisibility = 1; // 0: Todos, 1: Seguidores, 2: Solo yo
  bool _allowRecommendations = true;
  bool _allowTargetedAds = false;
  bool _isLoading = false;
  bool _isInitializing = true;
  final PrivacyService _privacyService = PrivacyService.instance;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  /// Cargar configuraciones desde la base de datos
  Future<void> _loadSettings() async {
    setState(() => _isInitializing = true);

    try {
      final settings = await _privacyService.getCurrentUserSettings();
      
      if (settings != null) {
        setState(() {
          _privateProfile = settings.privateProfile;
          _activityVisibility = settings.activityVisibility;
          _allowRecommendations = settings.allowRecommendations;
          _allowTargetedAds = settings.allowTargetedAds;
        });
      }
    } catch (e) {
      print('Error al cargar configuraciones: $e');
    } finally {
      setState(() => _isInitializing = false);
    }
  }

  /// Guardar configuraciones en la base de datos
  Future<void> _handleSave() async {
    setState(() => _isLoading = true);

    try {
      final success = await _privacyService.saveSettings(
        privateProfile: _privateProfile,
        activityVisibility: _activityVisibility,
        allowRecommendations: _allowRecommendations,
        allowTargetedAds: _allowTargetedAds,
      );

      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('¡Configuración guardada exitosamente!'),
              backgroundColor: AppColors.success,
              duration: Duration(seconds: 3),
            ),
          );
          Navigator.pop(context);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error al guardar la configuración'),
              backgroundColor: AppColors.error,
              duration: Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(
        title: 'Privacidad y Seguridad',
        showBackButton: true,
      ),
      body: SafeArea(
        child: _isInitializing
            ? const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Visibilidad de tu perfil
                    const Text(
                      'Visibilidad de tu Perfil',
                      style: AppTypography.h5,
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Perfil privado
                    _buildSwitchOption(
                      title: 'Perfil Privado',
                      subtitle: 'Tu perfil y actividad solo serán visibles para los seguidores que...',
                      value: _privateProfile,
                      onChanged: (value) {
                        setState(() {
                          _privateProfile = value;
                        });
                      },
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Visibilidad de tu actividad
                    const Text(
                      'Visibilidad de tu Actividad',
                      style: AppTypography.h5,
                    ),
                    
                    const SizedBox(height: 8),
                    
                    Text(
                      '¿Quién puede ver tus reseñas y calificaciones?',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Opciones de visibilidad
                    _buildRadioOption(
                      title: 'Todos',
                      subtitle: 'Cualquier usuario puede ver tu actividad.',
                      value: 0,
                      groupValue: _activityVisibility,
                      onChanged: (value) {
                        setState(() {
                          _activityVisibility = value!;
                        });
                      },
                    ),
                    
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primary,
                          width: 2,
                        ),
                      ),
                      child: _buildRadioOption(
                        title: 'Seguidores',
                        subtitle: 'Solo tus seguidores aprobados pueden verla.',
                        value: 1,
                        groupValue: _activityVisibility,
                        onChanged: (value) {
                          setState(() {
                            _activityVisibility = value!;
                          });
                        },
                        showIndicator: true,
                      ),
                    ),
                    
                    _buildRadioOption(
                      title: 'Solo yo',
                      subtitle: 'Tu actividad es completamente privada.',
                      value: 2,
                      groupValue: _activityVisibility,
                      onChanged: (value) {
                        setState(() {
                          _activityVisibility = value!;
                        });
                      },
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Datos y personalización
                    const Text(
                      'Datos y Personalización',
                      style: AppTypography.h5,
                    ),
                    
                    const SizedBox(height: 16),
                    
                    _buildSwitchOption(
                      title: 'Recomendaciones...',
                      subtitle: 'Permitir el uso de tus datos para mejorar las recomendaciones de...',
                      value: _allowRecommendations,
                      onChanged: (value) {
                        setState(() {
                          _allowRecommendations = value;
                        });
                      },
                    ),
                    
                    const SizedBox(height: 16),
                    
                    _buildSwitchOption(
                      title: 'Publicidad dirigida',
                      subtitle: 'Permitir anuncios basados en tu actividad dentro de la aplicación.',
                      value: _allowTargetedAds,
                      onChanged: (value) {
                        setState(() {
                          _allowTargetedAds = value;
                        });
                      },
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Política de privacidad
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.shield_outlined,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                      title: const Text(
                        'Política de Privacidad',
                        style: AppTypography.bodyLarge,
                      ),
                      subtitle: Text(
                        'Consulta cómo manejamos tus datos.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: AppColors.iconSecondary,
                      ),
                      onTap: () {
                        Navigator.pushNamed(context, AppRouter.privacyPolicy);
                      },
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Botón de guardar cambios
                    CustomButton(
                      text: 'Guardar Cambios',
                      isLoading: _isLoading,
                      onPressed: _isLoading ? null : _handleSave,
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildSwitchOption({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.bodyLarge,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: AppColors.primary,
        ),
      ],
    );
  }

  Widget _buildRadioOption({
    required String title,
    required String subtitle,
    required int value,
    required int groupValue,
    required ValueChanged<int?> onChanged,
    bool showIndicator = false,
  }) {
    return Row(
      children: [
        Radio<int>(
          value: value,
          groupValue: groupValue,
          onChanged: onChanged,
          activeColor: AppColors.primary,
          toggleable: false,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    title,
                    style: AppTypography.bodyLarge,
                  ),
                  if (showIndicator) ...[
                    const SizedBox(width: 8),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

