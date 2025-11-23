import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/router/app_router.dart';
import '../components/movie_card.dart';
import '../components/section_header.dart';
import '../../services/movie_api_service.dart'; 
import '../../data/local/model/movie_list_item_model.dart';
import '../../core/constants/api_constants.dart';
import '../../core/constants/genre_constants.dart';

// Crea la clase State
class _HomeScreenState extends State<HomeScreen> {
  late Future<List<MovieListItemModel>> _trendingMoviesFuture;
  late Future<List<MovieListItemModel>> _recentMoviesFuture;

  final MovieApiService _apiService = MovieApiService();
  
  // Estado para el género seleccionado
  String _selectedGenre = 'Acción';

  @override
  void initState() {
    super.initState();
    // Cargar películas del género por defecto (Acción)
    _loadMoviesByGenre(_selectedGenre);
  }

  /// Carga películas filtradas por género
  void _loadMoviesByGenre(String genreName) {
    final genreId = GenreConstants.getGenreId(genreName);
    
    if (genreId != null) {
      setState(() {
        // En Tendencia: películas trending de la semana del género
        _trendingMoviesFuture = _apiService.fetchTrendingMoviesByGenre(genreId);
        // Añadidas Recientemente: películas actualmente en cines del género
        _recentMoviesFuture = _apiService.fetchNowPlayingByGenre(genreId);
      });
    } else {
      // Fallback a películas populares si no se encuentra el género
      setState(() {
        _trendingMoviesFuture = _apiService.fetchPopularMovies();
        _recentMoviesFuture = _apiService.fetchPopularMovies();
      });
    }
  }

  /// Maneja el cambio de género
  void _onGenreSelected(String genreName) {
    if (_selectedGenre != genreName) {
      setState(() {
        _selectedGenre = genreName;
      });
      _loadMoviesByGenre(genreName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverAppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              floating: true,
              pinned: false,
              title: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.movie,
                      size: 18,
                      color: AppColors.background,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Descubre',
                    style: AppTypography.h4,
                  ),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(
                    Icons.notifications_outlined,
                    color: AppColors.textPrimary,
                  ),
                  onPressed: () {
                    Navigator.pushNamed(context, AppRouter.notificationList);
                  },
                ),
              ],
            ),
            
            // Filtros de género
            SliverToBoxAdapter(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: GenreConstants.mainGenres.map((genre) {
                    final isSelected = _selectedGenre == genre;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _buildGenreChip(
                        genre, 
                        isSelected,
                        () => _onGenreSelected(genre),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            
            // En Tendencia
            SliverToBoxAdapter(
              child: SectionHeader(
                title: 'En Tendencia',
                actionText: 'Ver todo',
                onActionPressed: () {
                  Navigator.pushNamed(context, AppRouter.search);
                },
              ),
            ),
            
            SliverToBoxAdapter(
              child: SizedBox(
                height: 280,
                child: FutureBuilder<List<MovieListItemModel>>(
                  future: _trendingMoviesFuture, 
                  builder: (context, snapshot) {
                    // Manejo del estado de carga
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    // Manejo de errores
                    if (snapshot.hasError) {
                      final errorMsg = snapshot.error.toString();
                      final isConnectionError = errorMsg.contains('SocketException') ||
                          errorMsg.contains('Failed host lookup') ||
                          errorMsg.contains('Timeout');
                      
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isConnectionError) ...[
                                const Icon(
                                  Icons.wifi_off,
                                  size: 48,
                                  color: AppColors.iconSecondary,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Sin conexión',
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Mostrando datos guardados',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textTertiary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ] else ...[
                                Text(
                                  'Error al cargar',
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: AppColors.error,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }
                    
                    // Manejo de datos listos
                    if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                      final movies = snapshot.data!;
                      return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: movies.length, 
                        itemBuilder: (context, index) {
                          final movie = movies[index];
                          // Solo construir URL si posterPath existe y no está vacío
                          final String? fullImageUrl = (movie.posterPath != null && movie.posterPath!.isNotEmpty)
                              ? '$kTMDBImagesBaseUrl${movie.posterPath}'
                              : null;
                          return Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: MovieCard(
                              // Usamos los datos reales del modelo
                              title: movie.title,
                              rating: movie.voteAverage,
                              imageUrl: fullImageUrl,
                              // Implementar la navegación
                              onTap: () {
                                Navigator.pushNamed(
                                  context, 
                                  AppRouter.movieDetails,
                                  arguments: movie.id, 
                                );
                              },
                            ),
                          );
                        },
                      );
                    }
                    
                    // Si no hay datos
                    return const Center(child: Text('No se encontraron películas.'));
                  },
                ),
              ),
            ),
            
            // Añadidas Recientemente
            SliverToBoxAdapter(
              child: SectionHeader(
                title: 'Añadidas Recientemente',
                actionText: 'Ver todo',
                onActionPressed: () {
                  Navigator.pushNamed(context, AppRouter.search);
                },
              ),
            ),
            
            SliverToBoxAdapter(
              child: SizedBox(
                height: 280,
                child: FutureBuilder<List<MovieListItemModel>>(
                  future: _recentMoviesFuture, 
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      final errorMsg = snapshot.error.toString();
                      final isConnectionError = errorMsg.contains('SocketException') ||
                          errorMsg.contains('Failed host lookup') ||
                          errorMsg.contains('Timeout');
                      
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isConnectionError) ...[
                                const Icon(
                                  Icons.wifi_off,
                                  size: 48,
                                  color: AppColors.iconSecondary,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Sin conexión',
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Mostrando datos guardados',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textTertiary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ] else ...[
                                Text(
                                  'Error al cargar',
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: AppColors.error,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }
                    
                    if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                      final movies = snapshot.data!;
                      return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: movies.length,
                        itemBuilder: (context, index) {
                          final movie = movies[index];
                          // Solo construir URL si posterPath existe y no está vacío
                          final String? fullImageUrl = (movie.posterPath != null && movie.posterPath!.isNotEmpty)
                              ? '$kTMDBImagesBaseUrl${movie.posterPath}'
                              : null;
                          return Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: MovieCard(
                              title: movie.title,
                              rating: movie.voteAverage,
                              imageUrl: fullImageUrl,
                              
                              onTap: () {
                                Navigator.pushNamed(
                                  context, 
                                  AppRouter.movieDetails,
                                  arguments: movie.id, 
                                );
                              },
                            ),
                          );
                        },
                      );
                    }
                    return const Center(child: Text('No se encontraron películas recientes.'));
                  },
                ),
              ),
            ),
            
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }

  Widget _buildGenreChip(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: isSelected ? AppColors.background : AppColors.textPrimary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

/// Pantalla principal de películas (Descubre)
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();

}
