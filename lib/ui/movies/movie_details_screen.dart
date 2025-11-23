import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/router/app_router.dart';
import '../components/custom_button.dart';
import '../components/rating_stars.dart';
import '../../services/movie_api_service.dart'; 
import '../../services/auth_service.dart';
import '../../core/constants/api_constants.dart';
import '../../../data/local/model/cast_model.dart';
import '../../../data/local/model/movie_details_model.dart';
import '../../data/local/model/user_movie_model.dart';
import '../../data/local/model/review_model.dart';
import '../../data/local/model/api_review_model.dart';
import '../../data/repository/movie_repository.dart';
import '../../data/repository/review_repository.dart';
import '../../data/repository/review_interaction_repository.dart';
import '../../data/repository/notification_repository.dart';
import '../../data/local/model/notification_model.dart';
import '../../data/local/dao/user_dao.dart';
import '../../data/local/app_database.dart';

/// Pantalla de detalles de película
class MovieDetailsScreen extends StatefulWidget {
  const MovieDetailsScreen({super.key});

  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends State<MovieDetailsScreen> {
  bool _isInList = false;
  bool _isLoading = false;

  late Future<MovieDetailModel> _movieDetailFuture;
  final MovieApiService _apiService = MovieApiService();
  final MovieRepository _movieRepository = MovieRepository();
  final ReviewRepository _reviewRepository = ReviewRepository();
  final ReviewInteractionRepository _interactionRepository = ReviewInteractionRepository();
  final NotificationRepository _notificationRepository = NotificationRepository();
  final UserDao _userDao = UserDao();
  final AuthService _authService = AuthService.instance;
  int? _movieId;
  List<ReviewModel> _localReviews = [];
  List<ApiReviewModel> _apiReviews = [];
  bool _isLoadingReviews = false; 
  // Cache de likes y comentarios por reseña
  final Map<int, bool> _reviewLikes = {}; // reviewId -> isLiked
  final Map<int, int> _reviewLikeCounts = {}; // reviewId -> count
  final Map<int, int> _reviewCommentCounts = {}; // reviewId -> count
  // Cache de nombres de usuario
  final Map<int, String> _userNames = {}; // userId -> fullName 
  
  @override
  void initState() {
    super.initState();
    // initState vacío. La carga se hará en didChangeDependencies.
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 1. Obtener el ID que se pasó desde HomeScreen (argumentos de ruta)
    final currentMovieId = ModalRoute.of(context)!.settings.arguments as int?;

    // 2. Si el ID es nuevo, recargar los detalles
    if (currentMovieId != null && currentMovieId != _movieId) {
      _movieId = currentMovieId;
      _movieDetailFuture = _apiService.fetchMovieDetail(_movieId!);
      _checkIfInList();
      _loadReviews();
    }
  }

  /// Cargar reseñas de la película (locales y de la API)
  Future<void> _loadReviews() async {
    if (_movieId == null) return;

    setState(() => _isLoadingReviews = true);

    try {
      // Cargar reseñas locales y de la API en paralelo
      final results = await Future.wait([
        _reviewRepository.getMovieReviews(_movieId!),
        _apiService.fetchMovieReviews(_movieId!),
      ]);

      setState(() {
        _localReviews = results[0] as List<ReviewModel>;
        _apiReviews = results[1] as List<ApiReviewModel>;
        _isLoadingReviews = false;
      });

      // Cargar likes, comentarios y nombres de usuario
      await Future.wait<void>([
        _loadReviewInteractions(),
        _loadUserNames(),
      ]);
    } catch (e) {
      setState(() => _isLoadingReviews = false);
    }
  }

  /// Cargar interacciones (likes y comentarios) de las reseñas
  Future<void> _loadReviewInteractions() async {
    final currentUser = _authService.currentUser;
    if (currentUser?.id == null) return;

    final userId = currentUser!.id!;

    for (final review in _localReviews) {
      if (review.id == null) continue;

      final likeCount = await _interactionRepository.getLikeCount(review.id!);
      final commentCount = await _interactionRepository.getCommentCount(review.id!);
      final isLiked = await _interactionRepository.userLikedReview(
        userId,
        review.id!,
      );

      setState(() {
        _reviewLikeCounts[review.id!] = likeCount;
        _reviewCommentCounts[review.id!] = commentCount;
        _reviewLikes[review.id!] = isLiked;
      });
    }
  }

  /// Cargar nombres de usuario para las reseñas
  Future<void> _loadUserNames() async {
    final db = await AppDatabase.instance.database;
    final userIds = _localReviews.map((r) => r.userId).toSet();

    for (final userId in userIds) {
      if (!_userNames.containsKey(userId)) {
        try {
          final user = await _userDao.findById(db, userId);
          if (user != null) {
            setState(() {
              _userNames[userId] = user.fullName;
            });
          }
        } catch (e) {
          // Error silencioso
        }
      }
    }
  }

  /// Obtener total de reseñas (locales + API)
  int get _totalReviews => _localReviews.length + _apiReviews.length;

  /// Verificar si la película ya está en la lista del usuario
  Future<void> _checkIfInList() async {
    final currentUser = _authService.currentUser;
    if (currentUser == null || _movieId == null) return;

    try {
      final movies = await _movieRepository.getUserMovies(currentUser.id!);
      setState(() {
        _isInList = movies.any((movie) => movie.tmdbId == _movieId);
      });
    } catch (e) {
      // Error silencioso
    }
  }

  /// Agregar o quitar película de Mi Lista
  Future<void> _toggleList() async {
    final currentUser = _authService.currentUser;
    
    if (currentUser == null) {
      _showError('Debes iniciar sesión para agregar películas a tu lista');
      return;
    }

    if (_movieId == null) return;

    setState(() => _isLoading = true);

    try {
      if (_isInList) {
        // Eliminar de la lista
        final movies = await _movieRepository.getUserMovies(currentUser.id!);
        final movie = movies.firstWhere((m) => m.tmdbId == _movieId);
        
        final result = await _movieRepository.removeMovie(movie.id!);
        
        if (result.success) {
          setState(() {
            _isInList = false;
            _isLoading = false;
          });
          _showSuccess('Película eliminada de Mi Lista');
        } else {
          setState(() => _isLoading = false);
          _showError(result.message);
        }
      } else {
        // Agregar a la lista
        final details = await _movieDetailFuture;
        
        final movie = UserMovieModel(
          userId: currentUser.id!,
          tmdbId: _movieId,
          title: details.title,
          synopsis: details.overview,
          year: int.tryParse(details.releaseYear) ?? DateTime.now().year,
          genres: details.genres.join(', '),
          posterUrl: details.posterPath.isNotEmpty 
              ? '$kTMDBImagesBaseUrl${details.posterPath}' 
              : null,
        );

        final result = await _movieRepository.addMovie(movie);
        
        if (result.success) {
          setState(() {
            _isInList = true;
            _isLoading = false;
          });
          _showSuccess('Película añadida a Mi Lista');
        } else {
          setState(() => _isLoading = false);
          _showError(result.message);
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Error: ${e.toString()}');
    }
  }

  void _showSuccess(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.success,
          duration: const Duration(seconds: 2),
        ),
      );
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
    if (_movieId == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: Text('Error: No se encontró ID de película.')),
      );
    }

      return Scaffold(
        backgroundColor: AppColors.background,
        body: FutureBuilder<MovieDetailModel>(
        future: _movieDetailFuture,
        builder: (context, snapshot) {
          // 1. Manejo del estado de carga
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Manejo de errores
          if (snapshot.hasError) {
            return Center(
                child: Text('Error al cargar detalles: ${snapshot.error}'));
          }

          // 3. Manejo de datos listos
          if (snapshot.hasData) {
            final movie = snapshot.data!;
            
            // Calculamos la URL del fondo (backdrop)
            final backdropUrl = movie.backdropPath.isNotEmpty
                ? '$kTMDBImagesBaseUrl${movie.backdropPath}'
                : null; // Si no hay backdrop, es null

            return CustomScrollView(
              slivers: [
              // App Bar con imagen de fondo
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                backgroundColor: AppColors.background,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                  onPressed: () => Navigator.pop(context),
                ),
                  actions: [
                  IconButton(
                    icon: const Icon(Icons.share, color: AppColors.textPrimary),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Compartir película'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (backdropUrl != null)
                          Image.network(
                            backdropUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(color: AppColors.surfaceLight),
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(color: AppColors.surfaceLight);
                            },
                            )
                      else
                        Container(color: AppColors.surfaceLight),

                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 100,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                AppColors.background,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Contenido
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Título
                      Text(
                        '${movie.title} (${movie.releaseYear})',
                        style: AppTypography.h2,
                      ),
                      
                      const SizedBox(height: 8),
                      
                      // Metadatos
                      Text(
                        '${movie.runtimeString} · ${movie.genres.join(', ')}',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Botón de añadir a lista
                      CustomButton(
                        text: _isInList ? 'En Mi Lista' : '+ Añadir a Mi Lista',
                        icon: _isInList ? Icons.check : Icons.add,
                        onPressed: _isLoading ? null : _toggleList,
                        isLoading: _isLoading,
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Sinopsis
                      const Text(
                        'Sinopsis',
                        style: AppTypography.h5,
                      ),
                      
                      const SizedBox(height: 12),
                      
                      Text(
                        movie.overview,
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textPrimary,
                          height: 1.6,
                        ),
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // Reparto
                      const Text(
                        'Reparto',
                        style: AppTypography.h5,
                      ),
                      
                      const SizedBox(height: 16),
                      
                      SizedBox(
                        height: 120,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: movie.cast.length,
                          itemBuilder: (context, index) {
                            return _buildCastMember(movie.cast[index]);
                          },
                        ),
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // Reseñas
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Reseñas ($_totalReviews)',
                            style: AppTypography.h5,
                          ),
                          TextButton(
                            onPressed: () async {
                              final result = await Navigator.pushNamed(
                                context,
                                AppRouter.rateMovie,
                                arguments: {
                                  'tmdbId': movie.id,
                                  'title': movie.title,
                                  'posterPath': movie.posterPath,
                                },
                              );
                              // Si se agregó reseña, recargar lista
                              if (result == true) {
                                _loadReviews();
                              }
                            },
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.edit,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Escribir Reseña',
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Calificación promedio
                      Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Text(
                                movie.voteAverage.toStringAsFixed(1), 
                                style: const TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    RatingStars(rating: movie.voteAverage / 2), 
                                    const SizedBox(height: 8),
                                    Text(
                                      'Votos: N/A', 
                                      style: AppTypography.bodySmall.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      
                      const SizedBox(height: 16),
                      
                      // Lista de reseñas
                      if (_isLoadingReviews)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primary,
                              ),
                            ),
                          ),
                        )
                      else if (_totalReviews == 0)
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.rate_review_outlined,
                                size: 48,
                                color: AppColors.iconSecondary,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No hay reseñas aún',
                                style: AppTypography.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '¡Sé el primero en escribir una!',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ..._buildAllReviews(),
                      
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          );
          }
         
        return const Center(child: Text('No se pudo cargar la película.')); // Manejo de caso sin datos
        }
        ),
      );
    }

    Widget _buildCastMember(CastModel cast) {
      // Construir URL de la foto del actor
      final profileUrl = cast.profilePath != null && cast.profilePath!.isNotEmpty
          ? '$kTMDBImagesBaseUrl${cast.profilePath}'
          : null;

      return Container(
        width: 80,
        margin: const EdgeInsets.only(right: 16),
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.border,
                  width: 2,
                ),
              ),
              child: ClipOval(
                child: profileUrl != null
                    ? Image.network(
                        profileUrl,
                        fit: BoxFit.cover,
                        width: 60,
                        height: 60,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                              Icons.person,
                              color: AppColors.iconSecondary,
                            ),
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          );
                        },
                      )
                    : const Icon(
                        Icons.person,
                        color: AppColors.iconSecondary,
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              cast.name,
              style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              cast.character,
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      );
    }

    Widget _buildRatingBar(int stars, double percentage) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(
              width: 20,
              child: Text(
                '$stars',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.star,
              size: 14,
              color: AppColors.starFilled,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: percentage,
                  minHeight: 8,
                  backgroundColor: AppColors.surface,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 40,
              child: Text(
                '${(percentage * 100).toInt()}%',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
      );
    }

    /// Construir lista completa de reseñas (primero la del usuario, luego otras locales, luego API)
    List<Widget> _buildAllReviews() {
      final List<Widget> reviewWidgets = [];
      final currentUser = _authService.currentUser;

      // 1. Primero: Tu reseña (si existe)
      if (currentUser != null) {
        final userReviews = _localReviews.where((r) => r.userId == currentUser.id);
        if (userReviews.isNotEmpty) {
          final userReview = userReviews.first;
          reviewWidgets.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildLocalReview(userReview, true),
            ),
          );
        }
      }

      // 2. Segundo: Otras reseñas locales
      final otherLocalReviews = currentUser != null 
          ? _localReviews.where((r) => r.userId != currentUser.id).toList()
          : _localReviews;

      for (final review in otherLocalReviews) {
        reviewWidgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildLocalReview(review, false),
          ),
        );
      }

      // 3. Tercero: Reseñas de la API
      for (final review in _apiReviews) {
        reviewWidgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildApiReview(review),
          ),
        );
      }

      return reviewWidgets;
    }

    /// Construir widget de reseña local
    Widget _buildLocalReview(ReviewModel review, bool isOwn) {
      String authorName = isOwn ? 'Tú' : _userNames[review.userId] ?? 'Usuario';

      return _buildReview(
        authorName,
        review.rating.toDouble(),
        review.review,
        isOwn,
        false, // No es de API
        review.id, // ID de la reseña para interacciones
      );
    }

    /// Construir widget de reseña de la API
    Widget _buildApiReview(ApiReviewModel review) {
      return _buildReview(
        review.author,
        review.ratingAsInt.toDouble(),
        review.content,
        false,
        true, // Es de API
        null, // No hay ID para reseñas de API
      );
    }

    Widget _buildReview(
      String author, 
      double rating, 
      String review, 
      bool isOwn,
      bool isFromApi,
      int? reviewId,
    ) {
      return Container(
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
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isOwn 
                        ? AppColors.primary.withOpacity(0.2)
                        : AppColors.surfaceLight,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isOwn ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Icon(
                    Icons.person,
                    color: isOwn ? AppColors.primary : AppColors.iconSecondary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              author,
                              style: AppTypography.bodyMedium.copyWith(
                                fontWeight: FontWeight.w600,
                                color: isOwn ? AppColors.primary : AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isOwn) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'Tu reseña',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.primary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                          if (isFromApi) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.iconSecondary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'TMDb',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.iconSecondary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            size: 14,
                            color: AppColors.starFilled,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${rating.toInt()} / 10',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              review,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textPrimary,
                height: 1.5,
              ),
            ),
            // Botones de interacción (solo para reseñas locales)
            if (!isFromApi && reviewId != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  // Botón de me gusta
                  InkWell(
                    onTap: () => _handleLike(reviewId),
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _reviewLikes[reviewId] == true
                                ? Icons.favorite
                                : Icons.favorite_border,
                            size: 18,
                            color: _reviewLikes[reviewId] == true
                                ? AppColors.accentRed
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${_reviewLikeCounts[reviewId] ?? 0}',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Botón de comentarios
                  InkWell(
                    onTap: () => _showCommentsDialog(reviewId),
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.chat_bubble_outline,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${_reviewCommentCounts[reviewId] ?? 0}',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      );
    }

    /// Manejar like en una reseña
    Future<void> _handleLike(int reviewId) async {
      final currentUser = _authService.currentUser;
      if (currentUser?.id == null) return;

      try {
        final result = await _interactionRepository.toggleLike(
          currentUser!.id!,
          reviewId,
        );

        if (result.success) {
          // Recargar interacciones
          await _loadReviewInteractions();

          // Crear notificación si se dio like (no si se quitó)
          if (result.data == true) {
            // Obtener información de la reseña
            final review = _localReviews.firstWhere(
              (r) => r.id == reviewId,
              orElse: () => _localReviews.first,
            );

            // Solo crear notificación si no es la propia reseña
            final userId = currentUser!.id!;
            if (review.userId != userId) {
              await _createLikeNotification(review, userId);
            }
          }
        }
      } catch (e) {
        // Error silencioso
      }
    }

    /// Mostrar diálogo de comentarios
    Future<void> _showCommentsDialog(int reviewId) async {
      final currentUser = _authService.currentUser;
      if (currentUser?.id == null) return;

      final comments = await _interactionRepository.getCommentsWithUsers(reviewId);
      final TextEditingController commentController = TextEditingController();

      await showDialog(
        context: context,
        builder: (context) => Dialog(
          backgroundColor: AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            constraints: const BoxConstraints(maxHeight: 600),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: AppColors.divider),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Text(
                        'Comentarios',
                        style: AppTypography.h5,
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(
                          Icons.close,
                          color: AppColors.textPrimary,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                // Lista de comentarios
                Expanded(
                  child: comments.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.chat_bubble_outline,
                                  size: 48,
                                  color: AppColors.iconSecondary,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'No hay comentarios aún',
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: comments.length,
                          itemBuilder: (context, index) {
                            final item = comments[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceLight,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.person,
                                      size: 18,
                                      color: AppColors.iconSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.user?.fullName ?? 'Usuario',
                                          style: AppTypography.bodySmall.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          item.comment.comment,
                                          style: AppTypography.bodySmall.copyWith(
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          item.comment.getRelativeTime(),
                                          style: AppTypography.caption.copyWith(
                                            color: AppColors.textTertiary,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
                // Input para nuevo comentario
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: AppColors.divider),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: commentController,
                          style: AppTypography.bodyMedium,
                          decoration: InputDecoration(
                            hintText: 'Escribe un comentario...',
                            hintStyle: AppTypography.bodyMedium.copyWith(
                              color: AppColors.textTertiary,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(
                                color: AppColors.primary,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          maxLines: null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(
                          Icons.send,
                          color: AppColors.primary,
                        ),
                        onPressed: () async {
                          if (commentController.text.trim().isEmpty) return;

                          final result = await _interactionRepository.addComment(
                            currentUser!.id!,
                            reviewId,
                            commentController.text,
                          );

                          if (result.success && mounted) {
                            final commentText = commentController.text;
                            commentController.clear();
                            Navigator.pop(context);
                            await _loadReviewInteractions();
                            
                            // Crear notificación
                            final review = _localReviews.firstWhere(
                              (r) => r.id == reviewId,
                              orElse: () => _localReviews.first,
                            );
                            final userId = currentUser!.id!;
                            if (review.userId != userId) {
                              await _createCommentNotification(
                                review,
                                userId,
                                commentText,
                              );
                            }
                          }
                        },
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

    /// Crear notificación cuando alguien da like a una reseña
    Future<void> _createLikeNotification(
      ReviewModel review,
      int likerUserId,
    ) async {
      try {
        // Verificar que la reseña tenga un ID y un userId válido
        if (review.id == null || review.userId == null) {
          print('⚠️ Error: Reseña sin ID o userId válido');
          return;
        }

        // No crear notificación si es la propia reseña
        if (review.userId == likerUserId) {
          print('ℹ️ No se crea notificación: el usuario le dio like a su propia reseña');
          return;
        }

        final db = await AppDatabase.instance.database;
        final likerUser = await _userDao.findById(db, likerUserId);

        if (likerUser == null) {
          print('⚠️ Error: No se encontró el usuario que dio like');
          return;
        }

        final notification = NotificationModel(
          userId: review.userId!,
          type: NotificationType.like,
          title: 'Le gustó tu reseña',
          message: 'A ${likerUser.fullName} le gustó tu reseña de "${review.movieTitle}"',
        );

        final result = await _notificationRepository.createNotification(notification);
        
        if (result.success) {
          print('✅ Notificación de like creada exitosamente');
        } else {
          print('⚠️ No se pudo crear notificación de like: ${result.message}');
        }
      } catch (e) {
        print('❌ Error al crear notificación de like: $e');
      }
    }

    /// Crear notificación cuando alguien comenta en una reseña
    Future<void> _createCommentNotification(
      ReviewModel review,
      int commenterUserId,
      String commentText,
    ) async {
      try {
        // Verificar que la reseña tenga un ID y un userId válido
        if (review.id == null || review.userId == null) {
          print('⚠️ Error: Reseña sin ID o userId válido');
          return;
        }

        // No crear notificación si es la propia reseña
        if (review.userId == commenterUserId) {
          print('ℹ️ No se crea notificación: el usuario comentó en su propia reseña');
          return;
        }

        final db = await AppDatabase.instance.database;
        final commenterUser = await _userDao.findById(db, commenterUserId);

        if (commenterUser == null) {
          print('⚠️ Error: No se encontró el usuario que comentó');
          return;
        }

        final trimmedComment = commentText.trim();
        final shortComment = trimmedComment.length > 50 
            ? '${trimmedComment.substring(0, 50)}...' 
            : trimmedComment;

        final notification = NotificationModel(
          userId: review.userId!,
          type: NotificationType.comment,
          title: 'Nuevo comentario',
          message: '${commenterUser.fullName} comentó en tu reseña de "${review.movieTitle}": $shortComment',
        );

        final result = await _notificationRepository.createNotification(notification);
        
        if (result.success) {
          print('✅ Notificación de comentario creada exitosamente');
        } else {
          print('⚠️ No se pudo crear notificación de comentario: ${result.message}');
        }
      } catch (e) {
        print('❌ Error al crear notificación de comentario: $e');
      }
    }
}