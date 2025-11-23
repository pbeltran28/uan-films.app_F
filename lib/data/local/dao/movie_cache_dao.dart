import 'package:sqflite/sqflite.dart';
import 'dart:convert';
import '../model/movie_cache_model.dart';
import '../model/movie_list_item_model.dart';

/// DAO para el caché de películas de TMDb
class MovieCacheDao {
  static const String tableName = 'movie_cache';

  /// Crear tabla de caché
  static Future<void> createTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tmdb_id INTEGER NOT NULL,
        cache_type TEXT NOT NULL,
        genre_id TEXT,
        search_query TEXT,
        movie_data TEXT NOT NULL,
        cached_at TEXT NOT NULL,
        expires_at TEXT NOT NULL,
        UNIQUE(tmdb_id, cache_type, genre_id, search_query)
      )
    ''');

    // Índices para búsquedas rápidas
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_movie_cache_type ON $tableName(cache_type)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_movie_cache_expires ON $tableName(expires_at)
    ''');
  }

  /// Guardar películas en caché
  Future<void> saveMovies(
    Database db,
    List<MovieListItemModel> movies,
    String cacheType, {
    String? genreId,
    String? searchQuery,
  }) async {
    final batch = db.batch();

    for (final movie in movies) {
      final cacheModel = MovieCacheModel.fromMovie(
        movie,
        cacheType,
        genreId: genreId,
        searchQuery: searchQuery,
      );

      batch.insert(
        tableName,
        cacheModel.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  /// Obtener películas del caché
  Future<List<MovieListItemModel>> getCachedMovies(
    Database db,
    String cacheType, {
    String? genreId,
    String? searchQuery,
    int? limit,
  }) async {
    String whereClause = 'cache_type = ? AND expires_at > ?';
    List<dynamic> whereArgs = [
      cacheType,
      DateTime.now().toIso8601String(),
    ];

    if (genreId != null) {
      whereClause += ' AND genre_id = ?';
      whereArgs.add(genreId);
    } else {
      whereClause += ' AND genre_id IS NULL';
    }

    if (searchQuery != null) {
      whereClause += ' AND search_query = ?';
      whereArgs.add(searchQuery);
    } else {
      whereClause += ' AND search_query IS NULL';
    }

    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'cached_at DESC',
      limit: limit,
    );

    final List<MovieListItemModel> movies = [];

    for (final map in maps) {
      try {
        final cacheModel = MovieCacheModel.fromMap(map);
        final movieJson = json.decode(cacheModel.movieData) as Map<String, dynamic>;
        movies.add(MovieListItemModel.fromJson(movieJson));
      } catch (e) {
        // Si hay error al parsear, continuar con la siguiente
        continue;
      }
    }

    return movies;
  }

  /// Limpiar caché expirado
  Future<int> clearExpired(Database db) async {
    return await db.delete(
      tableName,
      where: 'expires_at <= ?',
      whereArgs: [DateTime.now().toIso8601String()],
    );
  }

  /// Limpiar todo el caché de un tipo específico
  Future<int> clearByType(Database db, String cacheType) async {
    return await db.delete(
      tableName,
      where: 'cache_type = ?',
      whereArgs: [cacheType],
    );
  }

  /// Limpiar todo el caché
  Future<int> clearAll(Database db) async {
    return await db.delete(tableName);
  }
}

