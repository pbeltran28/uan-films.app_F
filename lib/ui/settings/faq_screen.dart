import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../services/help_support_service.dart';
import '../components/custom_app_bar.dart';

/// Pantalla de Preguntas Frecuentes
class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final HelpSupportService _helpService = HelpSupportService.instance;
  final List<Map<String, String>> _faqs = [];
  final Map<int, bool> _expandedItems = {};

  @override
  void initState() {
    super.initState();
    _loadFAQs();
  }

  void _loadFAQs() {
    final faqs = _helpService.getFrequentlyAskedQuestions();
    setState(() {
      _faqs.clear();
      _faqs.addAll(faqs.map((faq) => {
        'question': faq['question']!,
        'answer': faq['answer']!,
      }));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(
        title: 'Preguntas Frecuentes',
        showBackButton: true,
      ),
      body: SafeArea(
        child: _faqs.isEmpty
            ? const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(24),
                itemCount: _faqs.length,
                itemBuilder: (context, index) {
                  final faq = _faqs[index];
                  final isExpanded = _expandedItems[index] ?? false;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      title: Text(
                        faq['question']!,
                        style: AppTypography.bodyLarge,
                      ),
                      subtitle: isExpanded
                          ? null
                          : Text(
                              faq['answer']!.substring(
                                0,
                                faq['answer']!.length > 80
                                    ? 80
                                    : faq['answer']!.length,
                              ) + '...',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                      trailing: Icon(
                        isExpanded
                            ? Icons.expand_less
                            : Icons.expand_more,
                        color: AppColors.primary,
                      ),
                      onExpansionChanged: (expanded) {
                        setState(() {
                          _expandedItems[index] = expanded;
                        });
                      },
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            faq['answer']!,
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}

