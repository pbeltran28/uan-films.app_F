import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/router/app_router.dart';
import '../../services/help_support_service.dart';
import '../components/custom_app_bar.dart';
import '../components/custom_button.dart';
import '../components/custom_input_field.dart';

/// Pantalla de ayuda y soporte
class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final TextEditingController _searchController = TextEditingController();
  final HelpSupportService _helpService = HelpSupportService.instance;
  List<Map<String, String>> _searchResults = [];
  bool _isSearching = false;
  String _appVersion = '1.0.0';

  @override
  void initState() {
    super.initState();
    _loadAppVersion();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _loadAppVersion() {
    // Obtener versión desde pubspec.yaml
    // En producción, usar package_info_plus
    setState(() {
      _appVersion = '1.0.0';
    });
  }

  void _onSearchChanged() {
    final query = _searchController.text;
    if (query.isEmpty) {
      setState(() {
        _isSearching = false;
        _searchResults = [];
      });
      return;
    }

    _performSearch(query);
  }

  Future<void> _performSearch(String query) async {
    setState(() => _isSearching = true);

    final results = await _helpService.searchHelp(query);
    
    setState(() {
      _searchResults = results;
      _isSearching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(
        title: 'Ayuda y Soporte',
        showBackButton: true,
      ),
      body: SafeArea(
        child: _searchController.text.isNotEmpty && _searchResults.isNotEmpty
            ? _buildSearchResults()
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Campo de búsqueda
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _searchController,
                      builder: (context, value, child) {
                        return CustomInputField(
                          controller: _searchController,
                          hint: 'Busca ayuda aquí...',
                          prefixIcon: Icons.search,
                          suffixIcon: value.text.isNotEmpty
                              ? Icons.clear
                              : null,
                          onSuffixIconPressed: value.text.isNotEmpty
                              ? () {
                                  _searchController.clear();
                                }
                              : null,
                        );
                      },
                    ),
                    
                    if (_isSearching) ...[
                      const SizedBox(height: 24),
                      const CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ],
                    
                    const SizedBox(height: 32),
                    
                    // Secciones de ayuda
                    const Text(
                      'SECCIONES DE AYUDA',
                      style: AppTypography.overline,
                    ),
                    
                    const SizedBox(height: 16),
                    
                    _buildHelpOption(
                      context,
                      icon: Icons.question_answer_outlined,
                      title: 'Preguntas Frecuentes',
                      onTap: () {
                        Navigator.pushNamed(context, AppRouter.faq);
                      },
                    ),
                    
                    _buildHelpOption(
                      context,
                      icon: Icons.menu_book_outlined,
                      title: 'Tutoriales / Guía Rápida',
                      onTap: () {
                        Navigator.pushNamed(context, AppRouter.tutorials);
                      },
                    ),
                    
                    _buildHelpOption(
                      context,
                      icon: Icons.contact_support_outlined,
                      title: 'Contáctanos',
                      onTap: () {
                        Navigator.pushNamed(context, AppRouter.contact);
                      },
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Botón de reportar un problema
                    CustomButton(
                      text: 'Reportar un Problema',
                      icon: Icons.flag_outlined,
                      onPressed: () {
                        _showReportDialog(context);
                      },
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Información de la app
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          // Botones con Expanded para evitar overflow
                          Row(
                            children: [
                              Expanded(
                                child: TextButton(
                                  onPressed: () {
                                    // Navegar a términos de servicio (si existe)
                                  },
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 8,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    'Términos de Servicio',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: TextButton(
                                  onPressed: () {
                                    Navigator.pushNamed(
                                      context,
                                      AppRouter.privacyPolicy,
                                    );
                                  },
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 8,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    'Política de Privacidad',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.primary,
                                    ),
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Versión de la app $_appVersion',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textTertiary,
                            ),
                            textAlign: TextAlign.center,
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

  Widget _buildSearchResults() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(24),
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _searchController,
            builder: (context, value, child) {
              return CustomInputField(
                controller: _searchController,
                hint: 'Busca ayuda aquí...',
                prefixIcon: Icons.search,
                suffixIcon: value.text.isNotEmpty
                    ? Icons.clear
                    : null,
                onSuffixIconPressed: value.text.isNotEmpty
                    ? () {
                        _searchController.clear();
                      }
                    : null,
              );
            },
          ),
        ),
        Expanded(
          child: _isSearching
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                  ),
                )
              : _searchResults.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 64,
                            color: AppColors.textTertiary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No se encontraron resultados',
                            style: AppTypography.bodyLarge.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: _searchResults.length,
                      itemBuilder: (context, index) {
                        final item = _searchResults[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    item['type'] == 'faq'
                                        ? Icons.question_answer_outlined
                                        : Icons.menu_book_outlined,
                                    color: AppColors.primary,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      item['title']!,
                                      style: AppTypography.bodyLarge,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                item['content']!,
                                style: AppTypography.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildHelpOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        tileColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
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

  void _showReportDialog(BuildContext context) {
    final TextEditingController descriptionController =
        TextEditingController();
    bool isSubmitting = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text(
            'Reportar un Problema',
            style: AppTypography.h4,
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomInputField(
                  controller: descriptionController,
                  hint: 'Describe el problema...',
                  maxLines: 5,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSubmitting
                  ? null
                  : () => Navigator.pop(context),
              child: Text(
                'Cancelar',
                style: AppTypography.button.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            TextButton(
              onPressed: isSubmitting
                  ? null
                  : () async {
                      if (descriptionController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Por favor describe el problema'),
                            backgroundColor: AppColors.error,
                          ),
                        );
                        return;
                      }

                      setDialogState(() => isSubmitting = true);

                      final success = await _helpService.submitProblemReport(
                        description: descriptionController.text.trim(),
                      );

                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              success
                                  ? 'Reporte enviado exitosamente'
                                  : 'Error al enviar el reporte',
                            ),
                            backgroundColor: success
                                ? AppColors.success
                                : AppColors.error,
                          ),
                        );
                      }
                    },
              child: isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primary,
                      ),
                    )
                  : Text(
                      'Enviar',
                      style: AppTypography.button.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

