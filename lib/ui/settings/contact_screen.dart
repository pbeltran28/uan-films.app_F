import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../services/help_support_service.dart';
import '../components/custom_app_bar.dart';
import '../components/custom_button.dart';

/// Pantalla de Contacto
class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  Future<void> _launchEmail(BuildContext context, String email) async {
    // Crear URI de correo con asunto predefinido
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {
        'subject': 'Soporte UanFilms',
      },
    );
    
    try {
      // Intentar abrir directamente la aplicación de correo
      // Similar a como funciona con el teléfono
      await launchUrl(
        emailUri,
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      // Si falla, intentar con platformDefault
      try {
        await launchUrl(
          emailUri,
          mode: LaunchMode.platformDefault,
        );
      } catch (e2) {
        // Si ambos fallan, mostrar mensaje al usuario con opción de copiar
        debugPrint('Error al abrir email: $e2');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'No se pudo abrir el cliente de correo. '
                'Email: $email',
              ),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 4),
              action: SnackBarAction(
                label: 'Copiar',
                textColor: Colors.white,
                onPressed: () {
                  // Copiar email al portapapeles
                  Clipboard.setData(ClipboardData(text: email));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Email copiado al portapapeles'),
                        backgroundColor: AppColors.success,
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                },
              ),
            ),
          );
        }
      }
    }
  }

  Future<void> _launchPhone(BuildContext context, String phone) async {
    // Limpiar el número de teléfono (remover espacios y caracteres especiales)
    final cleanPhone = phone.replaceAll(RegExp(r'[^\d+]'), '');
    final Uri phoneUri = Uri(scheme: 'tel', path: cleanPhone);
    
    try {
      // Intentar abrir directamente la aplicación de teléfono
      await launchUrl(
        phoneUri,
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      // Si falla, intentar con platformDefault
      try {
        await launchUrl(
          phoneUri,
          mode: LaunchMode.platformDefault,
        );
      } catch (e2) {
        // Si ambos fallan, mostrar mensaje al usuario
        debugPrint('Error al abrir teléfono: $e2');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'No se pudo abrir la aplicación de teléfono. '
                'Teléfono: $phone',
              ),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final helpService = HelpSupportService.instance;
    final contactInfo = helpService.getContactInfo();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(
        title: 'Contáctanos',
        showBackButton: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Información de contacto
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Información de Contacto',
                      style: AppTypography.h5,
                    ),
                    const SizedBox(height: 24),
                    
                    // Email
                    _buildContactItem(
                      icon: Icons.email_outlined,
                      title: 'Correo Electrónico',
                      value: contactInfo['email']!,
                      onTap: () => _launchEmail(context, contactInfo['email']!),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Teléfono
                    _buildContactItem(
                      icon: Icons.phone_outlined,
                      title: 'Teléfono',
                      value: contactInfo['phone']!,
                      onTap: () => _launchPhone(context, contactInfo['phone']!),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Horarios
                    _buildContactItem(
                      icon: Icons.access_time_outlined,
                      title: 'Horarios de Atención',
                      value: contactInfo['hours']!,
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Dirección
                    _buildContactItem(
                      icon: Icons.location_on_outlined,
                      title: 'Dirección',
                      value: contactInfo['address']!,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Mensaje de ayuda
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: AppColors.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '¿Necesitas ayuda?',
                          style: AppTypography.bodyLarge.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Nuestro equipo de soporte está disponible para ayudarte. '
                      'Puedes contactarnos por correo electrónico o teléfono durante '
                      'nuestros horarios de atención.',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactItem({
    required IconData icon,
    required String title,
    required String value,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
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
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: AppTypography.bodyLarge,
                  ),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(
                Icons.chevron_right,
                color: AppColors.iconSecondary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}

