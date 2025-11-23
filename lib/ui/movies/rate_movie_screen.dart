import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/constants/api_constants.dart';
import '../../data/local/model/review_model.dart';
import '../../data/repository/review_repository.dart';
import '../../services/auth_service.dart';
import '../components/custom_app_bar.dart';
import '../components/custom_button.dart';
import '../components/custom_input_field.dart';

/// Pantalla para calificar y reseñar película
class RateMovieScreen extends StatefulWidget {
  const RateMovieScreen({super.key});

  @override
  State<RateMovieScreen> createState() => _RateMovieScreenState();
}

class _RateMovieScreenState extends State<RateMovieScreen> {
  int _selectedRating = 0;
  final _reviewController = TextEditingController();
  final _reviewRepository = ReviewRepository();
  final _authService = AuthService.instance;
  bool _isLoading = false;
  
  // Datos de la película
  int? _tmdbId;
  String? _movieTitle;
  String? _posterPath;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // Obtener argumentos (tmdbId, título, posterPath)
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && _tmdbId == null) {
      _tmdbId = args['tmdbId'] as int?;
      _movieTitle = args['title'] as String?;
      _posterPath = args['posterPath'] as String?;
    }
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _handlePublish() async {
    final currentUser = _authService.currentUser;
    
    if (currentUser == null) {
      _showError('Debes iniciar sesión para publicar una reseña');
      return;
    }

    if (_selectedRating == 0) {
      _showError('Por favor selecciona una calificación');
      return;
    }

    if (_reviewController.text.trim().isEmpty) {
      _showError('Por favor escribe tu reseña');
      return;
    }

    if (_reviewController.text.trim().length < 10) {
      _showError('La reseña debe tener al menos 10 caracteres');
      return;
    }

    if (_tmdbId == null || _movieTitle == null) {
      _showError('Error: Información de película incompleta');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final review = ReviewModel(
        userId: currentUser.id!,
        tmdbId: _tmdbId,
        movieTitle: _movieTitle!,
        posterPath: _posterPath,
        rating: _selectedRating,
        review: _reviewController.text.trim(),
      );

      final result = await _reviewRepository.addReview(review);

      setState(() => _isLoading = false);

      if (result.success) {
        if (mounted) {
          Navigator.pop(context, true); // Retornar true para indicar éxito
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result.message),
              backgroundColor: AppColors.success,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      } else {
        _showError(result.message);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Error al publicar reseña: ${e.toString()}');
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'Escribe tu reseña',
        showBackButton: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: AppColors.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Poster de la película
              Center(
                child: Container(
                  width: 200,
                  height: 280,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _posterPath != null && _posterPath!.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            '$kTMDBImagesBaseUrl$_posterPath',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return _buildPlaceholder();
                            },
                          ),
                        )
                      : _buildPlaceholder(),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Título de la película
              if (_movieTitle != null)
                Center(
                  child: Text(
                    _movieTitle!,
                    style: AppTypography.h5,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              
              const SizedBox(height: 32),
              
              // Tu calificación
              const Text(
                'Tu calificación',
                style: AppTypography.h5,
              ),
              
              const SizedBox(height: 16),
              
              // Estrellas de calificación (2 filas de 5)
              Column(
                children: [
                  // Primera fila: 1-5
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final starNumber = index + 1;
                      return _buildStar(starNumber);
                    }),
                  ),
                  const SizedBox(height: 8),
                  // Segunda fila: 6-10
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final starNumber = index + 6;
                      return _buildStar(starNumber);
                    }),
                  ),
                ],
              ),
              
              if (_selectedRating > 0) ...[
                const SizedBox(height: 16),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star,
                          color: AppColors.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$_selectedRating / 10',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              
              const SizedBox(height: 32),
              
              // Tu reseña
              const Text(
                'Tu reseña',
                style: AppTypography.h5,
              ),
              
              const SizedBox(height: 16),
              
              CustomInputField(
                hint: 'Comparte tu opinión sobre la película...',
                controller: _reviewController,
                maxLines: 8,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'La reseña es requerida';
                  }
                  if (value.trim().length < 10) {
                    return 'La reseña debe tener al menos 10 caracteres';
                  }
                  if (value.trim().length > 1000) {
                    return 'La reseña es demasiado larga';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 8),
              
              Text(
                'Mínimo 10 caracteres',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Botón de publicar
              CustomButton(
                text: 'Publicar Reseña',
                isLoading: _isLoading,
                onPressed: _isLoading ? null : _handlePublish,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStar(int starNumber) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedRating = starNumber;
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          children: [
            Icon(
              starNumber <= _selectedRating
                  ? Icons.star
                  : Icons.star_border,
              color: starNumber <= _selectedRating
                  ? AppColors.starFilled
                  : AppColors.starEmpty,
              size: 32,
            ),
            const SizedBox(height: 4),
            Text(
              '$starNumber',
              style: AppTypography.caption.copyWith(
                color: starNumber <= _selectedRating
                    ? AppColors.primary
                    : AppColors.textTertiary,
                fontWeight: starNumber <= _selectedRating
                    ? FontWeight.w600
                    : FontWeight.normal,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.movie,
          size: 80,
          color: AppColors.iconSecondary,
        ),
        if (_movieTitle != null) ...[
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              _movieTitle!,
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }
}
