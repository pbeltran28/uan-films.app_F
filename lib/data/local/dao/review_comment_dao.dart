import 'package:sqflite/sqflite.dart';
import '../model/review_comment_model.dart';

/// DAO (Data Access Object) para la tabla de comentarios en reseñas
class ReviewCommentDao {
  static const String tableName = 'review_comments';

  /// Crear tabla de comentarios en reseñas
  static Future<void> createTable(Database db) async {
    await db.execute('''
      CREATE TABLE $tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        review_id INTEGER NOT NULL,
        user_id INTEGER NOT NULL,
        comment TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (review_id) REFERENCES reviews(id) ON DELETE CASCADE,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    // Índices para búsquedas rápidas
    await db.execute('''
      CREATE INDEX idx_review_comments_review_id ON $tableName(review_id)
    ''');

    await db.execute('''
      CREATE INDEX idx_review_comments_user_id ON $tableName(user_id)
    ''');
  }

  /// Insertar un comentario
  Future<int> insert(Database db, ReviewCommentModel comment) async {
    return await db.insert(
      tableName,
      comment.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  /// Obtener todos los comentarios de una reseña
  Future<List<ReviewCommentModel>> findByReviewId(
    Database db,
    int reviewId,
  ) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'review_id = ? AND is_deleted = 0',
      whereArgs: [reviewId],
      orderBy: 'created_at ASC',
    );

    return maps.map((map) => ReviewCommentModel.fromMap(map)).toList();
  }

  /// Obtener comentario por ID
  Future<ReviewCommentModel?> findById(Database db, int id) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'id = ? AND is_deleted = 0',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return ReviewCommentModel.fromMap(maps.first);
  }

  /// Contar comentarios de una reseña
  Future<int> countByReviewId(Database db, int reviewId) async {
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $tableName WHERE review_id = ? AND is_deleted = 0',
      [reviewId],
    );

    return result.first['count'] as int;
  }

  /// Actualizar comentario
  Future<int> update(Database db, ReviewCommentModel comment) async {
    return await db.update(
      tableName,
      comment.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [comment.id],
    );
  }

  /// Eliminar comentario (soft delete)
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

  /// Eliminar comentario permanentemente
  Future<int> hardDelete(Database db, int id) async {
    return await db.delete(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

