import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/router/app_router.dart';
import '../../services/movie_api_service.dart'; 
import '../../data/local/model/movie_list_item_model.dart';
import '../../data/local/model/genre_model.dart';
import '../../core/constants/api_constants.dart';

/// Pantalla de búsqueda de películas
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();

  final MovieApiService _apiService = MovieApiService();
  Future<List<MovieListItemModel>>? _searchFuture;

  late Future<List<MovieListItemModel>> _popularMoviesFuture;
  late Future<List<GenreModel>> _genresFuture; 

  @override
  void initState() {
    super.initState();
    // Inicializar la llamada para películas populares y géneros
    _popularMoviesFuture = _apiService.fetchPopularMovies();
    _genresFuture = _apiService.fetchGenres();
    _searchController.addListener(_onSearchQueryChanged);
  }

  String _currentQuery = ''; // Para evitar llamadas repetidas

  @override
  void dispose() {
    _searchController.removeListener(_onSearchQueryChanged); 
    _searchController.dispose();
    super.dispose();
  }
  
  // Llama a la API de búsqueda
  void _onSearchQueryChanged() {
    final newQuery = _searchController.text.trim();
    
    if (newQuery.isNotEmpty && newQuery != _currentQuery) {
      setState(() {
        _currentQuery = newQuery;
        //  Llamar al nuevo método del servicio
        _searchFuture = _apiService.searchMovies(newQuery);
      });
    } else if (newQuery.isEmpty && _currentQuery.isNotEmpty) {
      // Limpiar resultados si el campo está vacío
      setState(() {
        _currentQuery = '';
        _searchFuture = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Barra de búsqueda
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                style: AppTypography.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'Busca por título, actor o director...',
                  hintStyle: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textTertiary,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.iconSecondary,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.close,
                            color: AppColors.iconSecondary,
                          ),
                          onPressed: () {
                            _searchController.clear();
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primary, width: 2),
                  ),
                ),
              ),
            ),
            
              Expanded(
                child: _searchFuture == null 
                    ? _buildPopularSearches() // Si no hay búsqueda activa, muestra populares
                    : _buildSearchResults(), // Si hay búsqueda, usa FutureBuilder
              ),
              
            ],
          ),
        ),
      );
    }

            // Búsquedas Populares
              Widget _buildPopularSearches() {
                return SingleChildScrollView( 
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Dropdown de Géneros
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Buscar por Género',
                              style: AppTypography.h5,
                            ),
                            const SizedBox(height: 12),
                            FutureBuilder<List<GenreModel>>(
                              future: _genresFuture,
                              builder: (context, snapshot) {
                                if (snapshot.connectionState == ConnectionState.waiting) {
                                  return const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(16.0),
                                      child: CircularProgressIndicator(),
                                    ),
                                  );
                                }

                                if (snapshot.hasError) {
                                  return Text(
                                    'Error al cargar géneros',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.error,
                                    ),
                                  );
                                }

                                if (snapshot.hasData) {
                                  final genres = snapshot.data!;
                                  return Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: AppColors.border),
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        isExpanded: true,
                                        hint: Text(
                                          'Selecciona un género...',
                                          style: AppTypography.bodyMedium.copyWith(
                                            color: AppColors.textTertiary,
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.arrow_drop_down,
                                          color: AppColors.iconSecondary,
                                        ),
                                        dropdownColor: AppColors.surface,
                                        style: AppTypography.bodyMedium,
                                        items: genres.map((genre) {
                                          return DropdownMenuItem<String>(
                                            value: genre.name,
                                            child: Text(
                                              genre.name,
                                              style: AppTypography.bodyMedium.copyWith(
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                        onChanged: (value) {
                                          if (value != null) {
                                            _searchController.text = value;
                                          }
                                        },
                                      ),
                                    ),
                                  );
                                }

                                return const SizedBox.shrink();
                              },
                            ),
                            const SizedBox(height: 24),
                            const Text(
                              'Películas Populares',
                              style: AppTypography.h5,
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                      
                      // FutureBuilder para la lista de Películas Populares
                      FutureBuilder<List<MovieListItemModel>>(
                        future: _popularMoviesFuture, 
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
                                padding: const EdgeInsets.symmetric(horizontal: 16.0),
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
                                        'Sin conexión a internet',
                                        style: AppTypography.h5.copyWith(
                                          color: AppColors.textPrimary,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Mostrando datos guardados anteriormente',
                                        style: AppTypography.bodyMedium.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ] else ...[
                                      Text(
                                        'Error al cargar: ${snapshot.error}',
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

                          if (snapshot.hasData) {
                            final movies = snapshot.data!;
                            
                            if (movies.isEmpty) {
                              return const Center(child: Text('No hay películas populares disponibles.'));
                            }

                            // Usar GridView.builder dentro de un SizedBox para limitar la altura y permitir el desplazamiento general
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: GridView.builder(
                                shrinkWrap: true, 
                                physics: const NeverScrollableScrollPhysics(), 
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 0.65,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                ),
                                itemCount: movies.length,
                                itemBuilder: (context, index) {
                                  return _buildMovieCard(movies[index]);
                                },
                              ),
                            );
                          }

                          return const SizedBox.shrink();
                        },
                      ),
                    ],
                  ),
                );
              }

              Widget _buildSearchResults() {
                return FutureBuilder<List<MovieListItemModel>>(
                  future: _searchFuture,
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
                                  'No se puede buscar sin internet',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textTertiary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ] else ...[
                                Text(
                                  'Error al buscar: ${snapshot.error}',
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

                    if (snapshot.hasData) {
                      final movies = snapshot.data!;
                      
                      if (movies.isEmpty) {
                        return Center(child: Text('No se encontraron resultados para "$_currentQuery"'));
                      }

                      // Retornar el GridView de resultados
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              // Usar _currentQuery en el título
                              'Resultados para "$_currentQuery"', 
                              style: AppTypography.h5,
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          Expanded(
                            child: GridView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.65,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                              itemCount: movies.length,
                              itemBuilder: (context, index) {
                                return _buildMovieCard(movies[index]); // Pasar MovieListItemModel
                              },
                            ),
                          ),
                        ],
                      );
                    }
                    
                    return const SizedBox.shrink(); // No debería suceder si _searchFuture != null
                  },
                );
              }

            Widget _buildMovieCard(MovieListItemModel movie) {
            
            final posterUrl = movie.posterPath != null && movie.posterPath!.isNotEmpty
                ? '$kTMDBImagesBaseUrl${movie.posterPath}' // Usar API_CONSTANTS para la base URL
                : null;

            return GestureDetector(
              onTap: () {
                // Asegúrate de pasar el ID de la película
                Navigator.pushNamed(context, AppRouter.movieDetails, arguments: movie.id);
              },
              child: Container(
                // ... (Estilos de Contenedor)
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Imagen (Actualizar para usar Image.network)
                    Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                        child: posterUrl != null
                            ? Image.network(
                                posterUrl,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(color: AppColors.surfaceLight),
                                loadingBuilder: (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return Container(color: AppColors.surfaceLight);
                                },
                              )
                            : Container(
                                color: AppColors.surfaceLight,
                                child: const Center(
                                  child: Icon(
                                    Icons.movie,
                                    size: 48,
                                    color: AppColors.iconSecondary,
                                  ),
                                ),
                              ),
                      ),
                    ),
                    // Información
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            movie.title, 
                            style: AppTypography.bodySmall.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                movie.releaseDate,
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),

                              const SizedBox(width: 8),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.star_rate_rounded,
                                    color: AppColors.primary,
                                    size: 16,
                                  ),
                                const SizedBox(width: 4,),
                                  Text(
                                    movie.voteAverage.toStringAsFixed(1),
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ]
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
}

