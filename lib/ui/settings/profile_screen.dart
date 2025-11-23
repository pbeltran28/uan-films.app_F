import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/router/app_router.dart';
import 'profile_view_model.dart';

/// Pantalla de perfil de usuario
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late ProfileViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ProfileViewModel();
    _viewModel.loadCurrentUser();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Consumer<ProfileViewModel>(
            builder: (context, viewModel, child) {
              if (viewModel.isLoading && viewModel.currentUser == null) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                  ),
                );
              }

              if (viewModel.errorMessage != null && viewModel.currentUser == null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 64,
                          color: AppColors.error,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          viewModel.errorMessage!,
                          style: AppTypography.bodyLarge.copyWith(
                            color: AppColors.error,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () {
                            viewModel.loadCurrentUser();
                          },
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 24),
                    
                    // Encabezado con foto de perfil
                    _buildProfileHeader(viewModel),
                    
                    const SizedBox(height: 32),
                    
                    // Opciones del menú
                    _buildMenuOption(
                      context,
                      icon: Icons.person_outline,
                      title: 'Editar Perfil',
                      onTap: () async {
                        final result = await Navigator.pushNamed(
                          context, 
                          AppRouter.editProfile,
                        );
                        // Recargar datos si se editó el perfil
                        if (result == true) {
                          viewModel.loadCurrentUser();
                        }
                      },
                    ),
                    
                    _buildMenuOption(
                      context,
                      icon: Icons.star_border,
                      title: 'Mis Reseñas y Calificaciones',
                      onTap: () {
                        Navigator.pushNamed(context, AppRouter.userStats);
                      },
                    ),
                    
                    _buildMenuOption(
                      context,
                      icon: Icons.notifications_outlined,
                      title: 'Notificaciones',
                      onTap: () {
                        Navigator.pushNamed(context, AppRouter.notifications);
                      },
                    ),
                    
                    _buildMenuOption(
                      context,
                      icon: Icons.lock_outline,
                      title: 'Privacidad',
                      onTap: () {
                        Navigator.pushNamed(context, AppRouter.privacy);
                      },
                    ),
                    
                    const SizedBox(height: 24),
                    
                    _buildMenuOption(
                      context,
                      icon: Icons.palette_outlined,
                      title: 'Apariencia',
                      onTap: () {
                        Navigator.pushNamed(context, AppRouter.appearance);
                      },
                    ),
                    
                    _buildMenuOption(
                      context,
                      icon: Icons.help_outline,
                      title: 'Ayuda y Soporte',
                      onTap: () {
                        Navigator.pushNamed(context, AppRouter.helpSupport);
                      },
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Cerrar sesión
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ListTile(
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.logout,
                            color: AppColors.error,
                            size: 20,
                          ),
                        ),
                        title: const Text(
                          'Cerrar Sesión',
                          style: TextStyle(
                            color: AppColors.error,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        onTap: () {
                          _showLogoutDialog(context, viewModel);
                        },
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, ProfileViewModel viewModel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Cerrar Sesión',
          style: AppTypography.h4,
        ),
        content: const Text(
          '¿Estás seguro que deseas cerrar sesión?',
          style: AppTypography.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancelar',
              style: AppTypography.button.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // Cerrar dialog
              await viewModel.signOut();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRouter.login,
                  (route) => false,
                );
              }
            },
            child: Text(
              'Cerrar Sesión',
              style: AppTypography.button.copyWith(
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(ProfileViewModel viewModel) {
    final user = viewModel.currentUser;
    
    return Column(
      children: [
        // Foto de perfil
        GestureDetector(
          onTap: () => _showPhotoOptions(context, viewModel),
          child: Stack(
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surface,
                  border: Border.all(
                    color: AppColors.primary,
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: _buildProfilePhoto(user?.photoUrl),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.edit,
                    size: 16,
                    color: AppColors.background,
                  ),
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Nombre
        Text(
          user?.fullName ?? 'Usuario',
          style: AppTypography.h3,
        ),
        
        const SizedBox(height: 4),
        
        // Email
        Text(
          user?.email ?? '',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildProfilePhoto(String? photoUrl) {
    if (photoUrl != null && photoUrl.isNotEmpty) {
      // Si es una URL de Google (comienza con http)
      if (photoUrl.startsWith('http')) {
        return Image.network(
          photoUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return const Icon(
              Icons.person,
              size: 50,
              color: AppColors.textSecondary,
            );
          },
        );
      }
      
      // Si es una ruta local
      final file = File(photoUrl);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return const Icon(
              Icons.person,
              size: 50,
              color: AppColors.textSecondary,
            );
          },
        );
      }
    }
    
    // Icono por defecto
    return const Icon(
      Icons.person,
      size: 50,
      color: AppColors.textSecondary,
    );
  }

  void _showPhotoOptions(BuildContext context, ProfileViewModel viewModel) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Cambiar foto de perfil',
                style: AppTypography.h4,
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.photo_library,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                title: const Text(
                  'Seleccionar de Galería',
                  style: AppTypography.bodyLarge,
                ),
                onTap: () async {
                  Navigator.pop(context);
                  final result = await viewModel.updatePhotoFromGallery();
                  if (context.mounted) {
                    _showResultMessage(context, result.success, result.message);
                  }
                },
              ),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                title: const Text(
                  'Tomar Foto',
                  style: AppTypography.bodyLarge,
                ),
                onTap: () async {
                  Navigator.pop(context);
                  final result = await viewModel.updatePhotoFromCamera();
                  if (context.mounted) {
                    _showResultMessage(context, result.success, result.message);
                  }
                },
              ),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.close,
                    color: AppColors.error,
                    size: 20,
                  ),
                ),
                title: const Text(
                  'Cancelar',
                  style: TextStyle(
                    color: AppColors.error,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showResultMessage(BuildContext context, bool success, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? AppColors.success : AppColors.error,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Widget _buildMenuOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Container(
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
        title: Text(
          title,
          style: AppTypography.bodyLarge,
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: AppColors.iconSecondary,
        ),
        onTap: onTap,
      ),
    );
  }
}
