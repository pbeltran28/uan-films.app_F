import 'package:sqflite/sqflite.dart';
import '../model/review_model.dart';

/// DAO (Data Access Object) para la tabla de reseñas
class ReviewDao {
  static const String tableName = 'reviews';

  /// Crear tabla de reseñas
  static Future<void> createTable(Database db) async {
    await db.execute('''
      CREATE TABLE $tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        movie_id INTEGER,
        tmdb_id INTEGER,
        movie_title TEXT NOT NULL,
        poster_path TEXT,
        rating INTEGER NOT NULL CHECK(rating >= 1 AND rating <= 10),
        review TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (movie_id) REFERENCES user_movies(id) ON DELETE CASCADE
      )
    ''');

    // Índices para búsquedas rápidas
    await db.execute('''
      CREATE INDEX idx_reviews_user_id ON $tableName(user_id)
    ''');

    await db.execute('''
      CREATE INDEX idx_reviews_movie_id ON $tableName(movie_id)
    ''');

    await db.execute('''
      CREATE INDEX idx_reviews_tmdb_id ON $tableName(tmdb_id)
    ''');
  }

  /// Insertar una nueva reseña
  Future<int> insert(Database db, ReviewModel review) async {
    return await db.insert(
      tableName,
      review.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  /// Obtener todas las reseñas de un usuario
  Future<List<ReviewModel>> findByUserId(Database db, int userId) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'user_id = ? AND is_deleted = 0',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );

    return maps.map((map) => ReviewModel.fromMap(map)).toList();
  }

  /// Obtener reseñas de una película de TMDb
  Future<List<ReviewModel>> findByTmdbId(Database db, int tmdbId) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'tmdb_id = ? AND is_deleted = 0',
      whereArgs: [tmdbId],
      orderBy: 'created_at DESC',
    );

    return maps.map((map) => ReviewModel.fromMap(map)).toList();
  }

  /// Obtener reseña de un usuario para una película específica (TMDb)
  Future<ReviewModel?> findByUserAndTmdbId(
    Database db,
    int userId,
    int tmdbId,
  ) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'user_id = ? AND tmdb_id = ? AND is_deleted = 0',
      whereArgs: [userId, tmdbId],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return ReviewModel.fromMap(maps.first);
  }

  /// Buscar reseña por ID
  Future<ReviewModel?> findById(Database db, int id) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'id = ? AND is_deleted = 0',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return ReviewModel.fromMap(maps.first);
  }

  /// Actualizar reseña
  Future<int> update(Database db, ReviewModel review) async {
    return await db.update(
      tableName,
      review.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [review.id],
    );
  }

  /// Eliminar reseña (soft delete)
  Future<int> delete(Database db, int id) async {
    return await db.update(
      tableName,
      {
        'is_deleted': 1,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Eliminar reseña permanentemente
  Future<int> hardDelete(Database db, int id) async {
    return await db.delete(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Obtener conteo de reseñas de un usuario
  Future<int> countByUserId(Database db, int userId) async {
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $tableName WHERE user_id = ? AND is_deleted = 0',
      [userId],
    );

    return result.first['count'] as int;
  }

  /// Obtener calificación promedio de una película (TMDb)
  Future<double> getAverageRatingByTmdbId(Database db, int tmdbId) async {
    final result = await db.rawQuery(
      'SELECT AVG(rating) as average FROM $tableName WHERE tmdb_id = ? AND is_deleted = 0',
      [tmdbId],
    );

    final average = result.first['average'];
    return average != null ? (average as num).toDouble() : 0.0;
  }

  /// Obtener calificación promedio de un usuario
  Future<double> getAverageRatingByUserId(Database db, int userId) async {
    final result = await db.rawQuery(
      'SELECT AVG(rating) as average FROM $tableName WHERE user_id = ? AND is_deleted = 0',
      [userId],
    );

    final average = result.first['average'];
    return average != null ? (average as num).toDouble() : 0.0;
  }

  /// Obtener número de películas únicas vistas por un usuario
  Future<int> countUniqueMoviesByUserId(Database db, int userId) async {
    final result = await db.rawQuery(
      'SELECT COUNT(DISTINCT COALESCE(tmdb_id, movie_id)) as count FROM $tableName WHERE user_id = ? AND is_deleted = 0',
      [userId],
    );

    return result.first['count'] as int;
  }

  /// Obtener las reseñas más recientes de un usuario con límite
  Future<List<ReviewModel>> findRecentByUserId(
    Database db,
    int userId, {
    int limit = 10,
  }) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'user_id = ? AND is_deleted = 0',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
      limit: limit,
    );

    return maps.map((map) => ReviewModel.fromMap(map)).toList();
  }
}

