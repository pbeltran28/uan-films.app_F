import 'package:sqflite/sqflite.dart';
import '../model/notification_model.dart';

/// DAO (Data Access Object) para la tabla de notificaciones
class NotificationDao {
  static const String tableName = 'notifications';

  /// Crear tabla de notificaciones
  static Future<void> createTable(Database db) async {
    await db.execute('''
      CREATE TABLE $tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        title TEXT NOT NULL,
        message TEXT NOT NULL,
        is_read INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    // Índices para búsquedas rápidas
    await db.execute('''
      CREATE INDEX idx_notifications_user_id ON $tableName(user_id)
    ''');

    await db.execute('''
      CREATE INDEX idx_notifications_is_read ON $tableName(is_read)
    ''');

    await db.execute('''
      CREATE INDEX idx_notifications_created_at ON $tableName(created_at DESC)
    ''');
  }

  /// Insertar una nueva notificación
  Future<int> insert(Database db, NotificationModel notification) async {
    return await db.insert(
      tableName,
      notification.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  /// Obtener todas las notificaciones de un usuario
  Future<List<NotificationModel>> findByUserId(
    Database db,
    int userId, {
    bool? isRead,
    int? limit,
  }) async {
    String whereClause = 'user_id = ? AND is_deleted = 0';
    List<dynamic> whereArgs = [userId];

    if (isRead != null) {
      whereClause += ' AND is_read = ?';
      whereArgs.add(isRead ? 1 : 0);
    }

    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'created_at DESC',
      limit: limit,
    );

    return maps.map((map) => NotificationModel.fromMap(map)).toList();
  }

  /// Obtener notificación por ID
  Future<NotificationModel?> findById(Database db, int id) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'id = ? AND is_deleted = 0',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return NotificationModel.fromMap(maps.first);
  }

  /// Marcar notificación como leída
  Future<int> markAsRead(Database db, int id) async {
    return await db.update(
      tableName,
      {
        'is_read': 1,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Marcar todas las notificaciones de un usuario como leídas
  Future<int> markAllAsRead(Database db, int userId) async {
    return await db.update(
      tableName,
      {
        'is_read': 1,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'user_id = ? AND is_read = 0 AND is_deleted = 0',
      whereArgs: [userId],
    );
  }

  /// Contar notificaciones no leídas de un usuario
  Future<int> countUnread(Database db, int userId) async {
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $tableName WHERE user_id = ? AND is_read = 0 AND is_deleted = 0',
      [userId],
    );

    return maps.first['count'] as int;
  }

  /// Eliminar notificación (soft delete)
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

  /// Eliminar todas las notificaciones leídas de un usuario (soft delete)
  Future<int> deleteAllRead(Database db, int userId) async {
    return await db.update(
      tableName,
      {
        'is_deleted': 1,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'user_id = ? AND is_read = 1 AND is_deleted = 0',
      whereArgs: [userId],
    );
  }

  /// Eliminar notificación permanentemente
  Future<int> hardDelete(Database db, int id) async {
    return await db.delete(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

