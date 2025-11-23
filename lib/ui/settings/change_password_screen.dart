import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/validators.dart';
import '../../data/local/model/user_model.dart';
import '../../services/auth_service.dart';
import '../components/custom_app_bar.dart';
import '../components/custom_button.dart';
import '../components/custom_input_field.dart';

/// Pantalla para cambiar contraseña
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  final AuthService _authService = AuthService.instance;
  
  bool _isLoading = false;
  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor confirma tu contraseña';
    }
    
    if (value != _newPasswordController.text) {
      return 'Las contraseñas no coinciden';
    }
    
    return null;
  }

  Future<void> _handleChangePassword() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      // Verificar que el usuario esté autenticado
      if (_authService.currentUser == null) {
        setState(() => _isLoading = false);
        _showErrorDialog('No hay usuario autenticado');
        return;
      }

      // Verificar que el usuario se registró con email/password
      if (_authService.currentUser!.authProvider != AuthProvider.email) {
        setState(() => _isLoading = false);
        _showErrorDialog(
          'Solo los usuarios registrados con email pueden cambiar su contraseña. '
          'Tu cuenta fue creada con Google.',
        );
        return;
      }

      // Verificar que la nueva contraseña sea diferente
      if (_currentPasswordController.text == _newPasswordController.text) {
        setState(() => _isLoading = false);
        _showErrorDialog('La nueva contraseña debe ser diferente a la actual');
        return;
      }

      final result = await _authService.changePassword(
        currentPassword: _currentPasswordController.text,
        newPassword: _newPasswordController.text,
      );

      setState(() => _isLoading = false);

      if (!mounted) return;

      if (result.success) {
        // Mostrar mensaje de éxito y regresar
        Navigator.pop(context, true);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        _showErrorDialog(result.message);
      }
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Error',
          style: AppTypography.h4,
        ),
        content: Text(
          message,
          style: AppTypography.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Entendido',
              style: AppTypography.button.copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(
        title: 'Cambiar Contraseña',
        showBackButton: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icono ilustrativo
                Center(
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.lock_reset,
                      size: 50,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Instrucciones
                Text(
                  'Por seguridad, ingresa tu contraseña actual y luego la nueva contraseña que deseas usar.',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 32),
                
                // Campo de contraseña actual
                CustomInputField(
                  label: 'Contraseña Actual',
                  controller: _currentPasswordController,
                  obscureText: _obscureCurrentPassword,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingresa tu contraseña actual';
                    }
                    return null;
                  },
                  suffixIcon: _obscureCurrentPassword 
                      ? Icons.visibility_off 
                      : Icons.visibility,
                  onSuffixIconPressed: () {
                    setState(() {
                      _obscureCurrentPassword = !_obscureCurrentPassword;
                    });
                  },
                ),
                
                const SizedBox(height: 24),
                
                // Campo de nueva contraseña
                CustomInputField(
                  label: 'Nueva Contraseña',
                  controller: _newPasswordController,
                  obscureText: _obscureNewPassword,
                  validator: Validators.password,
                  suffixIcon: _obscureNewPassword 
                      ? Icons.visibility_off 
                      : Icons.visibility,
                  onSuffixIconPressed: () {
                    setState(() {
                      _obscureNewPassword = !_obscureNewPassword;
                    });
                  },
                ),
                
                const SizedBox(height: 8),
                
                // Indicaciones de la contraseña
                _buildPasswordRequirements(),
                
                const SizedBox(height: 24),
                
                // Campo de confirmar contraseña
                CustomInputField(
                  label: 'Confirmar Nueva Contraseña',
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirmPassword,
                  validator: _validateConfirmPassword,
                  suffixIcon: _obscureConfirmPassword 
                      ? Icons.visibility_off 
                      : Icons.visibility,
                  onSuffixIconPressed: () {
                    setState(() {
                      _obscureConfirmPassword = !_obscureConfirmPassword;
                    });
                  },
                ),
                
                const SizedBox(height: 32),
                
                // Botón de cambiar contraseña
                CustomButton(
                  text: 'Cambiar Contraseña',
                  isLoading: _isLoading,
                  onPressed: _isLoading ? null : _handleChangePassword,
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
        ),
      ),
    );
  }

  Widget _buildPasswordRequirements() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'La contraseña debe tener:',
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          _buildRequirementItem('Al menos 8 caracteres'),
          _buildRequirementItem('Una letra mayúscula'),
          _buildRequirementItem('Una letra minúscula'),
          _buildRequirementItem('Un número'),
          _buildRequirementItem('Un carácter especial (!@#\$%^&*)'),
        ],
      ),
    );
  }

  Widget _buildRequirementItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: 16,
            color: AppColors.primary,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

