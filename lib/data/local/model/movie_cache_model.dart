import 'dart:convert';
import 'movie_list_item_model.dart';

/// Modelo para películas en caché de TMDb
class MovieCacheModel {
  final int? id;
  final int tmdbId;
  final String cacheType; // 'popular', 'trending', 'now_playing', 'search', 'genre'
  final String? genreId; // Para tipo 'genre' o 'trending'
  final String? searchQuery; // Para tipo 'search'
  final String movieData; // JSON serializado de MovieListItemModel
  final DateTime cachedAt;
  final DateTime expiresAt; // Fecha de expiración del caché (24 horas por defecto)

  MovieCacheModel({
    this.id,
    required this.tmdbId,
    required this.cacheType,
    this.genreId,
    this.searchQuery,
    required this.movieData,
    DateTime? cachedAt,
    DateTime? expiresAt,
  })  : cachedAt = cachedAt ?? DateTime.now(),
        expiresAt = expiresAt ?? DateTime.now().add(const Duration(hours: 24));

  /// Factory para crear desde Map de base de datos
  factory MovieCacheModel.fromMap(Map<String, dynamic> map) {
    return MovieCacheModel(
      id: map['id'] as int?,
      tmdbId: map['tmdb_id'] as int,
      cacheType: map['cache_type'] as String,
      genreId: map['genre_id'] as String?,
      searchQuery: map['search_query'] as String?,
      movieData: map['movie_data'] as String,
      cachedAt: DateTime.parse(map['cached_at'] as String),
      expiresAt: DateTime.parse(map['expires_at'] as String),
    );
  }

  /// Convertir a Map para base de datos
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'tmdb_id': tmdbId,
      'cache_type': cacheType,
      'genre_id': genreId,
      'search_query': searchQuery,
      'movie_data': movieData,
      'cached_at': cachedAt.toIso8601String(),
      'expires_at': expiresAt.toIso8601String(),
    };
  }

  /// Verificar si el caché está expirado
  bool get isExpired => DateTime.now().isAfter(expiresAt);

  /// Convertir movieData JSON a MovieListItemModel
  MovieListItemModel toMovie() {
    return MovieListItemModel.fromJson(
      Map<String, dynamic>.from(
        json.decode(movieData) as Map,
      ),
    );
  }

  /// Crear desde MovieListItemModel
  factory MovieCacheModel.fromMovie(
    MovieListItemModel movie,
    String cacheType, {
    String? genreId,
    String? searchQuery,
  }) {
    return MovieCacheModel(
      tmdbId: movie.id,
      cacheType: cacheType,
      genreId: genreId,
      searchQuery: searchQuery,
      movieData: json.encode(movie.toJson()),
    );
  }
}

