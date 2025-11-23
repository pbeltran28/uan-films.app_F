import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/validators.dart';
import '../../core/router/app_router.dart';
import '../../services/auth_service.dart';
import '../components/custom_button.dart';
import '../components/custom_input_field.dart';
import '../components/google_logo.dart';

/// Pantalla de registro de usuario
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      try {
        final authService = AuthService.instance;
        final result = await authService.registerWithEmail(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          fullName: _nameController.text.trim(),
        );

        if (!mounted) return;
        setState(() => _isLoading = false);

        if (result.success) {
          // Mostrar mensaje de éxito
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result.message),
              backgroundColor: AppColors.accentGreen,
            ),
          );
          
          // Navegar a Home
          Navigator.pushReplacementNamed(context, AppRouter.home);
        } else {
          // Mostrar error
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result.message),
              backgroundColor: AppColors.accentRed,
            ),
          );
        }
      } catch (e) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppColors.accentRed,
          ),
        );
      }
    }
  }

  Future<void> _handleGoogleSignUp() async {
    // Mostrar mensaje informativo de que el servicio está deshabilitado
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.info_outline,
              color: AppColors.textPrimary,
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Por el momento, el servicio de Google se encuentra inhabilitado',
                style: TextStyle(color: AppColors.textPrimary),
              ),
            ),
            IconButton(
              icon: const Icon(
                Icons.close,
                color: AppColors.textPrimary,
                size: 20,
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
              },
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        backgroundColor: AppColors.surface,
        duration: const Duration(seconds: 8),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                // Logo
                Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.movie,
                    size: 32,
                    color: AppColors.background,
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Título
                const Text(
                  'Crea tu cuenta',
                  style: AppTypography.h2,
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 4),
                
                // Subtítulo
                Text(
                  'Únete a la comunidad de cinéfilos.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 28),
              
              // Campo de nombre completo
              CustomInputField(
                label: 'Nombre completo',
                hint: 'Ingresa tu nombre completo',
                controller: _nameController,
                keyboardType: TextInputType.name,
                validator: Validators.fullName,
              ),
              
              const SizedBox(height: 14),
              
              // Campo de correo electrónico
              CustomInputField(
                label: 'Correo electrónico',
                hint: 'tucorreo@ejemplo.com',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
              ),
              
              const SizedBox(height: 14),
              
              // Campo de contraseña
              CustomInputField(
                label: 'Contraseña',
                hint: 'Ingresa tu contraseña',
                controller: _passwordController,
                obscureText: true,
                validator: Validators.password,
              ),
              
              const SizedBox(height: 14),
              
              // Campo de confirmar contraseña
              CustomInputField(
                label: 'Confirmar contraseña',
                hint: 'Confirma tu contraseña',
                controller: _confirmPasswordController,
                obscureText: true,
                validator: (value) => Validators.confirmPassword(
                  value,
                  _passwordController.text,
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Botón de crear cuenta
              CustomButton(
                text: 'Crear Cuenta',
                isLoading: _isLoading,
                onPressed: _isLoading ? null : _handleRegister,
              ),
              
              const SizedBox(height: 20),
              
              // Divider con "O"
              Row(
                children: [
                  const Expanded(child: Divider(color: AppColors.divider)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'O',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const Expanded(child: Divider(color: AppColors.divider)),
                ],
              ),
              
              const SizedBox(height: 20),
              
              // Botón de Google
              CustomButton(
                text: 'Registrarse con Google',
                type: ButtonType.outlined,
                backgroundColor: AppColors.textPrimary,
                textColor: AppColors.textPrimary,
                iconWidget: const GoogleLogo(size: 20),
                onPressed: _handleGoogleSignUp,
              ),
              
              const SizedBox(height: 16),
              
              // Inicio de sesión
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '¿Ya tienes una cuenta? ',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Inicia sesión',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

