import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../data/repository/notification_repository.dart';
import '../../data/local/model/notification_settings_model.dart';
import '../../services/auth_service.dart';
import '../components/custom_app_bar.dart';

/// Pantalla de configuración de notificaciones
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationRepository _repository = NotificationRepository();
  bool _isLoading = true;
  bool _isSaving = false;

  bool _silenceAll = false;
  bool _newReviews = true;
  bool _repliesAndReactions = true;
  bool _newFollowers = true;
  bool _recommendedMovies = true;
  bool _newsAndPopular = true;
  bool _newsAndUpdates = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  /// Cargar configuración de notificaciones
  Future<void> _loadSettings() async {
    try {
      final user = AuthService.instance.currentUser;
      if (user?.id == null) {
        // Si no hay usuario, cargar usuario desde sesión
        final loadedUser = await AuthService.instance.loadCurrentUser();
        if (loadedUser?.id == null) {
          setState(() => _isLoading = false);
          return;
        }
      }

      final userId = AuthService.instance.currentUser!.id!;
      final settings = await _repository.getSettings(userId);

      setState(() {
        _silenceAll = settings.silenceAll;
        _newReviews = settings.newReviews;
        _repliesAndReactions = settings.repliesAndReactions;
        _newFollowers = settings.newFollowers;
        _recommendedMovies = settings.recommendedMovies;
        _newsAndPopular = settings.newsAndPopular;
        _newsAndUpdates = settings.newsAndUpdates;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar configuración: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  /// Guardar configuración de notificaciones
  Future<void> _saveSettings() async {
    try {
      final user = AuthService.instance.currentUser;
      if (user?.id == null) return;

      setState(() => _isSaving = true);

      final settings = NotificationSettingsModel(
        id: null, // Se actualizará automáticamente
        userId: user!.id!,
        silenceAll: _silenceAll,
        newReviews: _newReviews,
        repliesAndReactions: _repliesAndReactions,
        newFollowers: _newFollowers,
        recommendedMovies: _recommendedMovies,
        newsAndPopular: _newsAndPopular,
        newsAndUpdates: _newsAndUpdates,
      );

      final result = await _repository.updateSettings(settings);

      setState(() => _isSaving = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            backgroundColor: result.success
                ? AppColors.success
                : AppColors.error,
          ),
        );
      }
    } catch (e) {
      setState(() => _isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(
        title: 'Notificaciones',
        showBackButton: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
              // Silenciar todas las notificaciones
              _buildNotificationToggle(
                icon: Icons.notifications_off_outlined,
                title: 'Silenciar Todas las Notificaciones',
                value: _silenceAll,
                onChanged: (value) {
                  setState(() {
                    _silenceAll = value;
                  });
                  _saveSettings();
                },
              ),
              
              const SizedBox(height: 32),
              
              // Actividad Social
              const Text(
                'Actividad Social',
                style: AppTypography.h5,
              ),
              
              const SizedBox(height: 16),
              
              _buildNotificationToggle(
                icon: Icons.rate_review_outlined,
                title: 'Nuevas reseñas en películas...',
                subtitle: 'Recibe alertas cuando se publiquen nuevas reseñas.',
                value: _newReviews,
                enabled: !_silenceAll,
                onChanged: (value) {
                  setState(() {
                    _newReviews = value;
                  });
                  _saveSettings();
                },
              ),
              
              const SizedBox(height: 16),
              
              _buildNotificationToggle(
                icon: Icons.chat_bubble_outline,
                title: 'Respuestas y reacciones a tu...',
                subtitle: 'Entérate cuando otros interactúen con tus reseñas.',
                value: _repliesAndReactions,
                enabled: !_silenceAll,
                onChanged: (value) {
                  setState(() {
                    _repliesAndReactions = value;
                  });
                  _saveSettings();
                },
              ),
              
              const SizedBox(height: 16),
              
              _buildNotificationToggle(
                icon: Icons.person_add_outlined,
                title: 'Cuando alguien comienza a...',
                subtitle: 'Recibe una notificación de nuevos seguidores.',
                value: _newFollowers,
                enabled: !_silenceAll,
                onChanged: (value) {
                  setState(() {
                    _newFollowers = value;
                  });
                  _saveSettings();
                },
              ),
              
              const SizedBox(height: 32),
              
              // Recomendaciones
              const Text(
                'Recomendaciones',
                style: AppTypography.h5,
              ),
              
              const SizedBox(height: 16),
              
              _buildNotificationToggle(
                icon: Icons.movie_outlined,
                title: 'Películas recomendadas para...',
                subtitle: 'Alertas sobre películas basadas en tus gustos.',
                value: _recommendedMovies,
                enabled: !_silenceAll,
                onChanged: (value) {
                  setState(() {
                    _recommendedMovies = value;
                  });
                  _saveSettings();
                },
              ),
              
              const SizedBox(height: 16),
              
              _buildNotificationToggle(
                icon: Icons.trending_up,
                title: 'Noticias y estrenos populares',
                subtitle: 'Mantente al día con lo último del cine.',
                value: _newsAndPopular,
                enabled: !_silenceAll,
                onChanged: (value) {
                  setState(() {
                    _newsAndPopular = value;
                  });
                  _saveSettings();
                },
              ),
              
              const SizedBox(height: 32),
              
              // General
              const Text(
                'General',
                style: AppTypography.h5,
              ),
              
              const SizedBox(height: 16),
              
              _buildNotificationToggle(
                icon: Icons.info_outline,
                title: 'Noticias y actualizaciones de...',
                subtitle: 'Infórmate sobre nuevas funciones y mejoras.',
                value: _newsAndUpdates,
                enabled: !_silenceAll,
                onChanged: (value) {
                  setState(() {
                    _newsAndUpdates = value;
                  });
                  _saveSettings();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationToggle({
    required IconData icon,
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool enabled = true,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: AppColors.primary,
            size: 20,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.bodyLarge,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (subtitle != null) ...[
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
            ],
          ),
        ),
        const SizedBox(width: 16),
        Switch(
          value: value,
          onChanged: enabled ? onChanged : null,
          activeThumbColor: AppColors.primary,
        ),
      ],
    );
  }
}

