import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/validators.dart';
import '../../core/router/app_router.dart';
import '../../services/auth_service.dart';
import '../components/custom_button.dart';
import '../components/custom_input_field.dart';
import '../components/google_logo.dart';

/// Pantalla de inicio de sesión
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      try {
        final authService = AuthService.instance;
        final result = await authService.loginWithEmail(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

        if (!mounted) return;
        setState(() => _isLoading = false);

        if (result.success) {
          // Mostrar mensaje de éxito
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('¡Bienvenido ${result.user?.fullName}!'),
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

  Future<void> _handleGoogleSignIn() async {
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
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                // Logo
                Container(
                  width: 70,
                  height: 70,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.movie,
                    size: 36,
                    color: AppColors.background,
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Título
                const Text(
                  'Bienvenido de Nuevo',
                  style: AppTypography.h2,
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 6),
                
                // Subtítulo
                Text(
                  'Tu próxima película favorita te espera.',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 32),
              
              // Campo de usuario
              CustomInputField(
                label: 'Usuario',
                hint: 'Ingresa tu email o usuario',
                controller: _emailController,
                prefixIcon: Icons.person_outline,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
              ),
              
              const SizedBox(height: 16),
              
              // Campo de contraseña
              CustomInputField(
                label: 'Contraseña',
                hint: 'Ingresa tu contraseña',
                controller: _passwordController,
                prefixIcon: Icons.lock_outline,
                obscureText: true,
                validator: Validators.password,
              ),
              
              const SizedBox(height: 8),
              
              // ¿Olvidaste tu contraseña?
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, AppRouter.forgotPassword);
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    minimumSize: const Size(0, 0),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    '¿Olvidaste tu contraseña?',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Botón de iniciar sesión
              CustomButton(
                text: 'Iniciar Sesión',
                isLoading: _isLoading,
                onPressed: _isLoading ? null : _handleLogin,
              ),
              
              const SizedBox(height: 24),
              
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
              
              const SizedBox(height: 24),
              
              // Botón de Google
              CustomButton(
                text: 'Continuar con Google',
                type: ButtonType.outlined,
                backgroundColor: AppColors.textPrimary,
                textColor: AppColors.textPrimary,
                iconWidget: const GoogleLogo(size: 20),
                onPressed: _handleGoogleSignIn,
              ),
              
              const SizedBox(height: 24),
              
              // Registro
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '¿No tienes una cuenta? ',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, AppRouter.register);
                    },
                    child: const Text(
                      'Regístrate',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

