import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/validators.dart';
import '../../services/auth_service.dart';
import '../components/custom_button.dart';
import '../components/custom_input_field.dart';
import '../components/custom_app_bar.dart';

/// Pantalla de recuperación de contraseña
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;
  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      try {
        final authService = AuthService.instance;
        final result = await authService.sendPasswordResetEmail(
          _emailController.text.trim(),
        );

        if (!mounted) return;
        setState(() {
          _isLoading = false;
          if (result.success) {
            _emailSent = true;
          }
        });

        // Mostrar mensaje
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            backgroundColor: result.success 
                ? AppColors.accentGreen 
                : AppColors.accentRed,
            duration: const Duration(seconds: 4),
          ),
        );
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(
        title: '¿Problemas para iniciar sesión?',
        showBackButton: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
              const SizedBox(height: 40),
              
              // Título
              const Text(
                '¿Problemas para\niniciar sesión?',
                style: AppTypography.h2,
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 16),
              
              // Descripción
              Text(
                'Ingresa tu correo o nombre de usuario para recibir las instrucciones y recuperar el acceso a tu cuenta.',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 48),
              
              // Campo de correo o usuario
              CustomInputField(
                label: 'Correo electrónico o nombre de usuario',
                hint: 'ej: tuemail@ejemplo.com',
                controller: _emailController,
                prefixIcon: Icons.person_outline,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
                enabled: !_emailSent,
              ),
              
              const SizedBox(height: 32),
              
              // Botón de enviar
              CustomButton(
                text: _emailSent ? 'Correo enviado' : 'Enviar enlace de recuperación',
                isLoading: _isLoading,
                onPressed: _emailSent ? null : (_isLoading ? null : _handleSubmit),
              ),
              
              const SizedBox(height: 24),
              
              // Ya tienes el código
              if (_emailSent) ...[
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(
                      context, 
                      '/reset-password',
                      arguments: {
                        'email': _emailController.text.trim(),
                      },
                    );
                  },
                  child: const Text(
                    '¿Ya tienes el código? Restablecer contraseña',
                    style: TextStyle(
                      color: AppColors.accentGreen,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              
              // Volver a iniciar sesión
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '¿Recuerdas tu contraseña? ',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Volver a Iniciar Sesión',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

