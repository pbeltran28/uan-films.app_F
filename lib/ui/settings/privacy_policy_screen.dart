import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../components/custom_app_bar.dart';
import '../components/custom_button.dart';

/// Pantalla de políticas de privacidad
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(
        title: 'Políticas de Privacidad',
        showBackButton: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Fecha de actualización
              Text(
                'Última actualización: 24 de Julio de 2024',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Introducción
              Text(
                'Bienvenido a nuestra aplicación de reseñas de películas. Tu privacidad es de suma importancia para nosotros. Este documento describe qué información recopilamos, cómo la usamos y las medidas que tomamos para protegerla.',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Sección 1
              const Text(
                '1. Información que Recopilamos',
                style: AppTypography.h5,
              ),
              
              const SizedBox(height: 12),
              
              Text(
                'Para ofrecerte una experiencia personalizada y funcional, recopilamos diferentes tipos de información. Esto incluye datos que nos proporcionas directamente, así como datos que se recopilan automáticamente a través de tu uso del servicio.',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              
              const SizedBox(height: 16),
              
              _buildBulletPoint(
                'Datos proporcionados por el usuario:',
                'Nombre, dirección de correo electrónico y contraseña al registrarte.',
              ),
              
              _buildBulletPoint(
                'Datos generados por el uso:',
                'Reseñas que escribes, películas que calificas y listas personalizadas que creas.',
              ),
              
              _buildBulletPoint(
                'Datos técnicos y de uso:',
                'Información sobre tu dispositivo, dirección IP, sistema operativo y patrones de interacción con la aplicación para mejorar nuestro servicio.',
              ),
              
              const SizedBox(height: 32),
              
              // Sección 2
              const Text(
                '2. Cómo Usamos Tu Información',
                style: AppTypography.h5,
              ),
              
              const SizedBox(height: 12),
              
              Text(
                'Utilizamos tu información de diversas maneras para garantizar que puedas aprovechar al máximo nuestra aplicación:',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              
              const SizedBox(height: 16),
              
              _buildBulletPoint(
                'Personalización:',
                'Crear recomendaciones basadas en tus preferencias y actividad.',
              ),
              
              _buildBulletPoint(
                'Mejora del servicio:',
                'Analizar el uso de la aplicación para identificar áreas de mejora y desarrollar nuevas funcionalidades.',
              ),
              
              _buildBulletPoint(
                'Comunicación:',
                'Enviarte notificaciones relevantes, como actualizaciones de películas y respuestas a tus reseñas.',
              ),
              
              const SizedBox(height: 32),
              
              // Sección 3
              const Text(
                '3. Compartir Tu Información',
                style: AppTypography.h5,
              ),
              
              const SizedBox(height: 12),
              
              Text(
                'No vendemos ni alquilamos tu información personal. Solo la compartimos en casos limitados:',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              
              const SizedBox(height: 16),
              
              _buildBulletPoint(
                'Con tu consentimiento:',
                'Cuando explícitamente aceptas compartir información.',
              ),
              
              _buildBulletPoint(
                'Para cumplir con la ley:',
                'Si estamos legalmente obligados a hacerlo.',
              ),
              
              const SizedBox(height: 32),
              
              // Botón de entendido
              CustomButton(
                text: 'Entendido',
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBulletPoint(String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6),
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
                children: [
                  TextSpan(
                    text: '$title ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: description),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

