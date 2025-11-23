import 'package:sqflite/sqflite.dart';
import '../model/user_movie_model.dart';

/// DAO (Data Access Object) para la tabla de películas del usuario
class MovieDao {
  static const String tableName = 'user_movies';

  /// Crear tabla de películas del usuario
  static Future<void> createTable(Database db) async {
    await db.execute('''
      CREATE TABLE $tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        tmdb_id INTEGER,
        title TEXT NOT NULL,
        synopsis TEXT NOT NULL,
        year INTEGER NOT NULL,
        genres TEXT NOT NULL,
        poster_url TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    // Índices para búsquedas rápidas
    await db.execute('''
      CREATE INDEX idx_user_movies_user_id ON $tableName(user_id)
    ''');

    await db.execute('''
      CREATE INDEX idx_user_movies_tmdb_id ON $tableName(tmdb_id)
    ''');
  }

  /// Insertar una nueva película
  Future<int> insert(Database db, UserMovieModel movie) async {
    return await db.insert(
      tableName,
      movie.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  /// Obtener todas las películas de un usuario
  Future<List<UserMovieModel>> findByUserId(Database db, int userId) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'user_id = ? AND is_deleted = 0',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );

    return maps.map((map) => UserMovieModel.fromMap(map)).toList();
  }

  /// Buscar película por ID
  Future<UserMovieModel?> findById(Database db, int id) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'id = ? AND is_deleted = 0',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return UserMovieModel.fromMap(maps.first);
  }

  /// Verificar si el usuario ya tiene una película de TMDb en su lista
  Future<bool> userHasTmdbMovie(Database db, int userId, int tmdbId) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      columns: ['id'],
      where: 'user_id = ? AND tmdb_id = ? AND is_deleted = 0',
      whereArgs: [userId, tmdbId],
      limit: 1,
    );

    return maps.isNotEmpty;
  }

  /// Actualizar película
  Future<int> update(Database db, UserMovieModel movie) async {
    return await db.update(
      tableName,
      movie.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [movie.id],
    );
  }

  /// Eliminar película (soft delete)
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

  /// Eliminar película permanentemente
  Future<int> hardDelete(Database db, int id) async {
    return await db.delete(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Obtener conteo de películas de un usuario
  Future<int> countByUserId(Database db, int userId) async {
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $tableName WHERE user_id = ? AND is_deleted = 0',
      [userId],
    );

    return result.first['count'] as int;
  }

  /// Eliminar todas las películas de un usuario (soft delete)
  Future<int> deleteAllByUserId(Database db, int userId) async {
    return await db.update(
      tableName,
      {
        'is_deleted': 1,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }
}







