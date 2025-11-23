import 'package:http/http.dart' as http;
import 'dart:convert';
import '../core/constants/api_constants.dart';
import '../data/local/model/movie_list_item_model.dart';
import '../data/local/model/movie_details_model.dart';
import '../data/local/model/cast_model.dart';
import '../data/local/model/genre_model.dart';
import '../data/local/model/api_review_model.dart';
import '../data/local/app_database.dart';
import '../data/local/dao/movie_cache_dao.dart';

class MovieApiService {
  final MovieCacheDao _cacheDao = MovieCacheDao();

  /// Obtiene la lista de géneros disponibles desde TMDb API
  Future<List<GenreModel>> fetchGenres() async {
    try {
    final url = Uri.parse(
      '$kTMDBBaseUrl/genre/movie/list?api_key=$kTMDBApiKey&language=es-ES'
    );
    
      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Timeout al conectar con la API');
        },
      );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> genres = data['genres'] ?? [];

      return genres
          .map((json) => GenreModel.fromJson(json))
          .toList();
    } else {
      throw Exception(
          'Fallo al cargar géneros: ${response.statusCode}');
      }
    } catch (e) {
      // Si hay error de conexión, retornar lista vacía
      // Los géneros no se cachean porque son estáticos
      return [];
    }
  }

  Future<List<MovieListItemModel>> fetchPopularMovies() async { 
    try {
    final response = await http.get(
      Uri.parse('$kTMDBBaseUrl/movie/popular?api_key=$kTMDBApiKey&language=es-ES&page=1'),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Timeout al conectar con la API');
        },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List results = data['results']; 

      // Mapea usando el modelo LIGERO
      final movies = results.map((json) => MovieListItemModel.fromJson(json)).toList();
      
      // Ordenar por popularidad (voteAverage) de forma descendente
      movies.sort((a, b) => b.voteAverage.compareTo(a.voteAverage));
        
        // Guardar en caché
        final db = await AppDatabase.instance.database;
        await _cacheDao.saveMovies(db, movies, 'popular');
      
      return movies;
    } else {
      throw Exception('Fallo al cargar películas: ${response.statusCode}');
      }
    } catch (e) {
      // Si hay error, intentar cargar desde caché
      try {
        final db = await AppDatabase.instance.database;
        final cachedMovies = await _cacheDao.getCachedMovies(db, 'popular', limit: 20);
        if (cachedMovies.isNotEmpty) {
          return cachedMovies;
        }
      } catch (cacheError) {
        // Si también falla el caché, lanzar el error original
      }
      throw Exception('Error al cargar películas: $e');
    }
  }

  Future<MovieDetailModel> _fetchMovieBaseDetail(int movieId) async {
    final url = Uri.parse('$kTMDBBaseUrl/movie/$movieId?api_key=$kTMDBApiKey&language=es-ES');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      return MovieDetailModel.fromJson(data);
    } else {
      throw Exception('Fallo al cargar base detail: ${response.statusCode}');
    }
  }

  Future<List<CastModel>> _fetchMovieCredits(int movieId) async {
    final url = Uri.parse('$kTMDBBaseUrl/movie/$movieId/credits?api_key=$kTMDBApiKey&language=es-ES');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> castJson = data['cast'] ?? [];
      
      // Mapeamos solo los primeros 10 miembros del reparto para eficiencia
      return castJson
          .take(10) 
          .map((json) => CastModel.fromJson(json))
          .toList();
    } else {
      throw Exception('Fallo al cargar créditos: ${response.statusCode}');
    }
  }

  Future<MovieDetailModel> fetchMovieDetail(int movieId) async {
    try {
      // Ejecutar las dos llamadas en paralelo para optimizar el tiempo
      final results = await Future.wait([
        _fetchMovieBaseDetail(movieId),
        _fetchMovieCredits(movieId),
      ]);

      MovieDetailModel detail = results[0] as MovieDetailModel;
      List<CastModel> cast = results[1] as List<CastModel>;

      return MovieDetailModel(
        id: detail.id,
        title: detail.title,
        overview: detail.overview,
        releaseDate: detail.releaseDate,
        posterPath: detail.posterPath,
        backdropPath: detail.backdropPath,
        voteAverage: detail.voteAverage,
        runtime: detail.runtime,
        genres: detail.genres,
        cast: cast,
      );
    } catch (e) {
      throw Exception('Fallo al cargar todos los detalles de película: $e');
    }
  }

  Future<List<MovieListItemModel>> searchMovies(String query) async {
    if (query.isEmpty) {
      return []; // Devolver lista vacía si la consulta está vacía
    }

    try {
    // Construir la URL con el endpoint de búsqueda y codificar la consulta
    final url = Uri.parse(
      '$kTMDBBaseUrl/search/movie?api_key=$kTMDBApiKey&query=${Uri.encodeQueryComponent(query)}&language=es-ES'
    );
    
      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Timeout al conectar con la API');
        },
      );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> results = data['results'] ?? []; 

      // Mapear usando el modelo LIGERO (MovieListItemModel)
      final movies = results
          .map((json) => MovieListItemModel.fromJson(json))
          .toList();

      // Ordenar primero por año (descendente) y luego por popularidad (descendente)
      movies.sort((a, b) {
        // Si alguna película no tiene fecha, ponerla al final
        if (a.releaseDate.isEmpty) return 1;
        if (b.releaseDate.isEmpty) return -1;
        
        // Extraer el año de la fecha (formato: YYYY-MM-DD)
        final yearA = a.releaseDate.split('-')[0];
        final yearB = b.releaseDate.split('-')[0];
        
        // Primero comparar por año (descendente - más reciente primero)
        final yearComparison = yearB.compareTo(yearA);
        
        // Si son del mismo año, ordenar por popularidad (voteAverage descendente)
        if (yearComparison == 0) {
          return b.voteAverage.compareTo(a.voteAverage);
        }
        
        return yearComparison;
      });

        // Guardar en caché (solo si hay resultados)
        if (movies.isNotEmpty) {
          final db = await AppDatabase.instance.database;
          await _cacheDao.saveMovies(db, movies, 'search', searchQuery: query);
        }

      return movies;
    } else {
      throw Exception(
          'Fallo al buscar películas: ${response.statusCode}');
      }
    } catch (e) {
      // Si hay error, intentar cargar desde caché
      try {
        final db = await AppDatabase.instance.database;
        final cachedMovies = await _cacheDao.getCachedMovies(
          db,
          'search',
          searchQuery: query,
          limit: 20,
        );
        if (cachedMovies.isNotEmpty) {
          return cachedMovies;
        }
      } catch (cacheError) {
        // Si también falla el caché, retornar lista vacía para búsquedas
      }
      return []; // Retornar lista vacía en lugar de lanzar error
    }
  }

  /// Obtiene películas en tendencia (trending) filtradas por género
  /// 
  /// [genreId] - ID del género según TMDb API (ver GenreConstants)
  /// Retorna películas populares del género especificado ordenadas por popularidad
  Future<List<MovieListItemModel>> fetchTrendingMoviesByGenre(int genreId) async {
    try {
    // Obtener fecha actual y hace 3 años para contenido reciente
    final now = DateTime.now();
    final threeYearsAgo = DateTime(now.year - 3, now.month, now.day);
    
    // Usar discover/movie con filtros para películas con imagen y contenido reciente
    final url = Uri.parse(
      '$kTMDBBaseUrl/discover/movie?api_key=$kTMDBApiKey'
      '&with_genres=$genreId'
      '&language=es-ES'
      '&sort_by=popularity.desc'
      '&include_adult=false'
      '&vote_count.gte=10'
      '&primary_release_date.gte=${threeYearsAgo.toString().split(' ')[0]}'
      '&primary_release_date.lte=${now.toString().split(' ')[0]}'
      '&page=1'
    );
    
      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Timeout al conectar con la API');
        },
      );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> results = data['results'] ?? [];

      // Filtrar películas que tienen póster
      final filteredResults = results.where((movie) {
        return movie['poster_path'] != null && movie['poster_path'] != '';
      }).toList();

      // Mapear usando el modelo LIGERO (MovieListItemModel)
        final movies = filteredResults
          .map((json) => MovieListItemModel.fromJson(json))
          .toList();

        // Guardar en caché
        final db = await AppDatabase.instance.database;
        await _cacheDao.saveMovies(db, movies, 'trending', genreId: genreId.toString());

        return movies;
    } else {
      throw Exception(
          'Fallo al cargar películas en tendencia: ${response.statusCode}');
      }
    } catch (e) {
      // Si hay error, intentar cargar desde caché
      try {
        final db = await AppDatabase.instance.database;
        final cachedMovies = await _cacheDao.getCachedMovies(
          db,
          'trending',
          genreId: genreId.toString(),
          limit: 20,
        );
        if (cachedMovies.isNotEmpty) {
          return cachedMovies;
        }
      } catch (cacheError) {
        // Si también falla el caché, lanzar el error original
      }
      throw Exception('Error al cargar películas en tendencia: $e');
    }
  }

  /// Obtiene películas que están actualmente en cines (now playing) filtradas por género
  /// 
  /// [genreId] - ID del género según TMDb API (ver GenreConstants)
  /// Retorna películas recientes del género especificado ordenadas por fecha de lanzamiento
  Future<List<MovieListItemModel>> fetchNowPlayingByGenre(int genreId) async {
    try {
    // Obtener fecha actual y hace 2 años para películas muy recientes
    final now = DateTime.now();
    final twoYearsAgo = DateTime(now.year - 2, now.month, now.day);
    
    // Usar discover/movie con filtros para películas recientes con imagen
    final url = Uri.parse(
      '$kTMDBBaseUrl/discover/movie?api_key=$kTMDBApiKey'
      '&with_genres=$genreId'
      '&language=es-ES'
      '&sort_by=release_date.desc'
      '&include_adult=false'
      '&vote_count.gte=5'
      '&primary_release_date.gte=${twoYearsAgo.toString().split(' ')[0]}'
      '&primary_release_date.lte=${now.toString().split(' ')[0]}'
      '&page=1'
    );
    
      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Timeout al conectar con la API');
        },
      );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> results = data['results'] ?? [];

      // Filtrar películas que tienen póster
      final filteredResults = results.where((movie) {
        return movie['poster_path'] != null && movie['poster_path'] != '';
      }).toList();

      // Mapear usando el modelo LIGERO (MovieListItemModel)
        final movies = filteredResults
          .map((json) => MovieListItemModel.fromJson(json))
          .toList();

        // Guardar en caché
        final db = await AppDatabase.instance.database;
        await _cacheDao.saveMovies(db, movies, 'now_playing', genreId: genreId.toString());

        return movies;
    } else {
      throw Exception(
          'Fallo al cargar películas en cines: ${response.statusCode}');
      }
    } catch (e) {
      // Si hay error, intentar cargar desde caché
      try {
        final db = await AppDatabase.instance.database;
        final cachedMovies = await _cacheDao.getCachedMovies(
          db,
          'now_playing',
          genreId: genreId.toString(),
          limit: 20,
        );
        if (cachedMovies.isNotEmpty) {
          return cachedMovies;
        }
      } catch (cacheError) {
        // Si también falla el caché, lanzar el error original
      }
      throw Exception('Error al cargar películas en cines: $e');
    }
  }

  /// Obtiene películas filtradas por género (ordenadas por popularidad)
  /// FALLBACK - usado cuando no hay suficientes resultados en trending/now_playing
  Future<List<MovieListItemModel>> fetchMoviesByGenre(int genreId) async {
    // Endpoint discover/movie permite filtrar por género
    final url = Uri.parse(
      '$kTMDBBaseUrl/discover/movie?api_key=$kTMDBApiKey&with_genres=$genreId&language=es-ES&sort_by=popularity.desc'
    );
    
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> results = data['results'] ?? []; 

      // Mapear usando el modelo LIGERO (MovieListItemModel)
      return results
          .map((json) => MovieListItemModel.fromJson(json))
          .toList();
    } else {
      throw Exception(
          'Fallo al cargar películas por género: ${response.statusCode}');
    }
  }

  /// Obtiene las reseñas de una película desde TMDb
  Future<List<ApiReviewModel>> fetchMovieReviews(int movieId) async {
    final url = Uri.parse(
      '$kTMDBBaseUrl/movie/$movieId/reviews?api_key=$kTMDBApiKey&language=es-ES&page=1'
    );
    
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> results = data['results'] ?? [];

      // Limitar a las primeras 5 reseñas de la API para no sobrecargar
      return results
          .take(5)
          .map((json) => ApiReviewModel.fromJson(json))
          .toList();
    } else {
      throw Exception(
          'Fallo al cargar reseñas: ${response.statusCode}');
    }
  }

}