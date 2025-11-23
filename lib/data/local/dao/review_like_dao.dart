import 'package:sqflite/sqflite.dart';
import '../model/review_like_model.dart';

/// DAO (Data Access Object) para la tabla de likes en reseñas
class ReviewLikeDao {
  static const String tableName = 'review_likes';

  /// Crear tabla de likes en reseñas
  static Future<void> createTable(Database db) async {
    await db.execute('''
      CREATE TABLE $tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        review_id INTEGER NOT NULL,
        user_id INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (review_id) REFERENCES reviews(id) ON DELETE CASCADE,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        UNIQUE(review_id, user_id)
      )
    ''');

    // Índices para búsquedas rápidas
    await db.execute('''
      CREATE INDEX idx_review_likes_review_id ON $tableName(review_id)
    ''');

    await db.execute('''
      CREATE INDEX idx_review_likes_user_id ON $tableName(user_id)
    ''');
  }

  /// Insertar un like
  Future<int> insert(Database db, ReviewLikeModel like) async {
    return await db.insert(
      tableName,
      like.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Verificar si un usuario ya dio like a una reseña
  Future<bool> userLikedReview(
    Database db,
    int userId,
    int reviewId,
  ) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'user_id = ? AND review_id = ? AND is_deleted = 0',
      whereArgs: [userId, reviewId],
      limit: 1,
    );

    return maps.isNotEmpty;
  }

  /// Obtener todos los likes de una reseña
  Future<List<ReviewLikeModel>> findByReviewId(Database db, int reviewId) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'review_id = ? AND is_deleted = 0',
      whereArgs: [reviewId],
      orderBy: 'created_at DESC',
    );

    return maps.map((map) => ReviewLikeModel.fromMap(map)).toList();
  }

  /// Contar likes de una reseña
  Future<int> countByReviewId(Database db, int reviewId) async {
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $tableName WHERE review_id = ? AND is_deleted = 0',
      [reviewId],
    );

    return result.first['count'] as int;
  }

  /// Eliminar like (toggle)
  Future<int> delete(Database db, int userId, int reviewId) async {
    return await db.update(
      tableName,
      {
        'is_deleted': 1,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'user_id = ? AND review_id = ?',
      whereArgs: [userId, reviewId],
    );
  }

  /// Eliminar like permanentemente
  Future<int> hardDelete(Database db, int userId, int reviewId) async {
    return await db.delete(
      tableName,
      where: 'user_id = ? AND review_id = ?',
      whereArgs: [userId, reviewId],
    );
  }

  /// Toggle like (agregar si no existe, eliminar si existe)
  Future<bool> toggleLike(Database db, int userId, int reviewId) async {
    final exists = await userLikedReview(db, userId, reviewId);
    
    if (exists) {
      // Si existe, restaurar si estaba eliminado o eliminar si está activo
      final maps = await db.query(
        tableName,
        where: 'user_id = ? AND review_id = ?',
        whereArgs: [userId, reviewId],
        limit: 1,
      );
      
      if (maps.isNotEmpty) {
        final isDeleted = (maps.first['is_deleted'] as int) == 1;
        if (isDeleted) {
          // Restaurar
          await db.update(
            tableName,
            {
              'is_deleted': 0,
              'updated_at': DateTime.now().toIso8601String(),
            },
            where: 'user_id = ? AND review_id = ?',
            whereArgs: [userId, reviewId],
          );
          return true;
        } else {
          // Eliminar
          await delete(db, userId, reviewId);
          return false;
        }
      }
      return false;
    } else {
      // Crear nuevo like
      final like = ReviewLikeModel(
        reviewId: reviewId,
        userId: userId,
      );
      await insert(db, like);
      return true;
    }
  }
}

