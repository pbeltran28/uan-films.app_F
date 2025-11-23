import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/router/app_router.dart';
import '../../core/utils/validators.dart';
import '../components/custom_app_bar.dart';
import '../components/custom_button.dart';
import '../components/custom_input_field.dart';
import 'profile_view_model.dart';

/// Pantalla de editar perfil
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late ProfileViewModel _viewModel;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _viewModel = ProfileViewModel();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    await _viewModel.loadCurrentUser();
    if (_viewModel.currentUser != null) {
      setState(() {
        _nameController.text = _viewModel.currentUser!.fullName;
        _emailController.text = _viewModel.currentUser!.email;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final result = await _viewModel.updateFullName(_nameController.text.trim());

      setState(() => _isLoading = false);

      if (!mounted) return;

      if (result.success) {
        Navigator.pop(context, true); // true indica que se guardaron cambios
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: const CustomAppBar(
          title: 'Editar Perfil',
          showBackButton: true,
        ),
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

              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Foto de perfil con botón de cámara
                      GestureDetector(
                        onTap: () => _showPhotoOptions(context, viewModel),
                        child: Stack(
                          children: [
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.surface,
                                border: Border.all(
                                  color: AppColors.primary,
                                  width: 2,
                                ),
                              ),
                              child: ClipOval(
                                child: _buildProfilePhoto(viewModel.currentUser?.photoUrl),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.camera_alt,
                                  size: 20,
                                  color: AppColors.background,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 48),
                      
                      // Campo de nombre
                      CustomInputField(
                        label: 'Nombre',
                        controller: _nameController,
                        validator: Validators.fullName,
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Campo de correo electrónico
                      CustomInputField(
                        label: 'Correo Electrónico',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        enabled: false,
                        suffixIcon: Icons.lock,
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Campo de contraseña
                      CustomInputField(
                        label: 'Contraseña',
                        hint: '••••••••••',
                        obscureText: true,
                        enabled: false,
                        suffixIcon: Icons.lock,
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Botón de cambiar contraseña
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () async {
                            final result = await Navigator.pushNamed(
                              context,
                              AppRouter.changePassword,
                            );
                            // Si se cambió la contraseña, mostrar mensaje
                            if (result == true && mounted) {
                              // Ya se muestra el mensaje en la pantalla de cambio
                            }
                          },
                          child: const Text(
                            'Cambiar',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // Botón de guardar cambios
                      CustomButton(
                        text: 'Guardar Cambios',
                        isLoading: _isLoading,
                        onPressed: _isLoading ? null : _handleSave,
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Botón de cancelar
                      CustomButton(
                        text: 'Cancelar',
                        type: ButtonType.text,
                        textColor: AppColors.textSecondary,
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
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
              size: 60,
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
              size: 60,
              color: AppColors.textSecondary,
            );
          },
        );
      }
    }
    
    // Icono por defecto
    return const Icon(
      Icons.person,
      size: 60,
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
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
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
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                  ),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  final result = await viewModel.updatePhotoFromGallery();
                  if (mounted) {
                    _showResultMessage(result.success, result.message);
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
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                  ),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  final result = await viewModel.updatePhotoFromCamera();
                  if (mounted) {
                    _showResultMessage(result.success, result.message);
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


  void _showResultMessage(bool success, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? AppColors.success : AppColors.error,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
