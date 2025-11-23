import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/router/app_router.dart';
import '../../data/local/model/review_model.dart';
import '../components/custom_app_bar.dart';
import 'user_stats_view_model.dart';

/// Pantalla de resumen de actividad del usuario (Mis Reseñas y Calificaciones)
class UserStatsScreen extends StatefulWidget {
  const UserStatsScreen({super.key});

  @override
  State<UserStatsScreen> createState() => _UserStatsScreenState();
}

class _UserStatsScreenState extends State<UserStatsScreen> {
  late UserStatsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = UserStatsViewModel();
    _viewModel.loadUserStats();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: CustomAppBar(
          title: 'Mis Reseñas y Calificaciones',
          showBackButton: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.settings, color: AppColors.textPrimary),
              onPressed: () {
                Navigator.pushNamed(context, AppRouter.editProfile);
              },
            ),
          ],
        ),
        body: Consumer<UserStatsViewModel>(
          builder: (context, viewModel, child) {
            if (viewModel.isLoading && viewModel.currentUser == null) {
              return const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              );
            }

            if (viewModel.errorMessage != null && viewModel.currentUser == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 64,
                        color: AppColors.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        viewModel.errorMessage!,
                        style: AppTypography.bodyLarge.copyWith(
                          color: AppColors.error,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () {
                          viewModel.loadUserStats();
                        },
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                ),
              );
            }

            return SingleChildScrollView(
                padding: const EdgeInsets.only(
                  left: 24,
                  right: 24,
                  top: 24,
                  bottom: 120, // Espacio extra ampliado para botones de navegación
                ),
                child: Column(
                  children: [
                    // Foto de perfil
                    _buildProfilePhoto(viewModel),
                    
                    const SizedBox(height: 16),
                    
                    // Nombre
                    Text(
                      viewModel.currentUser?.fullName ?? 'Usuario',
                      style: AppTypography.h3,
                    ),
                    
                    const SizedBox(height: 4),
                    
                    // Fecha de miembro
                    Text(
                      viewModel.getMemberSince(),
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Estadísticas
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            'Reseñas Totales',
                            viewModel.totalReviews.toString(),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildStatCard(
                            'Películas Vistas',
                            viewModel.moviesWatched.toString(),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    _buildStatCard(
                      'Calificación Promedio',
                      viewModel.getFormattedRating(),
                      icon: Icons.star,
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Actividad Reciente
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Actividad Reciente',
                        style: AppTypography.h5,
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Lista de actividad reciente
                    if (viewModel.recentActivity.isEmpty)
                      _buildEmptyState()
                    else
                      ...viewModel.recentActivity.map((review) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _buildActivityItem(context, review),
                        );
                      }),
                  ],
                ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildProfilePhoto(UserStatsViewModel viewModel) {
    final photoUrl = viewModel.currentUser?.photoUrl;

    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.primary,
          width: 3,
        ),
      ),
      child: ClipOval(
        child: Container(
          color: AppColors.surfaceLight,
          child: _buildPhotoContent(photoUrl),
        ),
      ),
    );
  }

  Widget _buildPhotoContent(String? photoUrl) {
    if (photoUrl != null && photoUrl.isNotEmpty) {
      // Si es una URL de Google (comienza con http)
      if (photoUrl.startsWith('http')) {
        return Image.network(
          photoUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return const Icon(
              Icons.person,
              size: 50,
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
              size: 50,
              color: AppColors.textSecondary,
            );
          },
        );
      }
    }
    
    // Icono por defecto
    return const Icon(
      Icons.person,
      size: 50,
      color: AppColors.textSecondary,
    );
  }

  Widget _buildStatCard(String label, String value, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  color: AppColors.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
              ],
              Text(
                value,
                style: AppTypography.h2.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem(BuildContext context, ReviewModel review) {
    return GestureDetector(
      onTap: () {
        // Navegar a detalles de la película si tiene tmdb_id
        if (review.tmdbId != null) {
          Navigator.pushNamed(
            context,
            AppRouter.movieDetails,
            arguments: review.tmdbId,
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail de película
            _buildMovieThumbnail(review),
            
            const SizedBox(width: 12),
            
            // Información
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    review.movieTitle,
                    style: AppTypography.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        size: 16,
                        color: AppColors.starFilled,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Calificación: ${(review.rating / 2).toStringAsFixed(1)}/5',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    review.review,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMovieThumbnail(ReviewModel review) {
    // Si tiene posterPath, cargar imagen de TMDb
    if (review.posterPath != null && review.posterPath!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: CachedNetworkImage(
          imageUrl: 'https://image.tmdb.org/t/p/w200${review.posterPath}',
          width: 70,
          height: 105,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
            width: 70,
            height: 105,
            color: AppColors.surfaceLight,
            child: const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
                strokeWidth: 2,
              ),
            ),
          ),
          errorWidget: (context, url, error) => Container(
            width: 70,
            height: 105,
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.movie,
              color: AppColors.iconSecondary,
              size: 30,
            ),
          ),
        ),
      );
    }

    // Icono por defecto
    return Container(
      width: 70,
      height: 105,
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(
        Icons.movie,
        color: AppColors.iconSecondary,
        size: 30,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            const Icon(
              Icons.rate_review_outlined,
              size: 64,
              color: AppColors.iconSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'No has escrito reseñas aún',
              style: AppTypography.bodyLarge.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Comienza a calificar películas para ver tu actividad aquí',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
