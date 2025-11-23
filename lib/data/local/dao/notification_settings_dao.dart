import 'package:sqflite/sqflite.dart';
import '../model/notification_settings_model.dart';

/// DAO (Data Access Object) para la tabla de configuración de notificaciones
class NotificationSettingsDao {
  static const String tableName = 'notification_settings';

  /// Crear tabla de configuración de notificaciones
  static Future<void> createTable(Database db) async {
    await db.execute('''
      CREATE TABLE $tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL UNIQUE,
        silence_all INTEGER NOT NULL DEFAULT 0,
        new_reviews INTEGER NOT NULL DEFAULT 1,
        replies_and_reactions INTEGER NOT NULL DEFAULT 1,
        new_followers INTEGER NOT NULL DEFAULT 1,
        recommended_movies INTEGER NOT NULL DEFAULT 1,
        news_and_popular INTEGER NOT NULL DEFAULT 1,
        news_and_updates INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    // Índice para búsqueda rápida
    await db.execute('''
      CREATE INDEX idx_notification_settings_user_id ON $tableName(user_id)
    ''');
  }

  /// Insertar o actualizar configuración de notificaciones
  Future<int> upsert(Database db, NotificationSettingsModel settings) async {
    final existing = await findByUserId(db, settings.userId);
    
    if (existing != null) {
      // Actualizar
      return await db.update(
        tableName,
        settings.copyWith(updatedAt: DateTime.now()).toMap(),
        where: 'user_id = ?',
        whereArgs: [settings.userId],
      );
    } else {
      // Insertar
      return await db.insert(
        tableName,
        settings.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  /// Buscar configuración por user_id
  Future<NotificationSettingsModel?> findByUserId(
    Database db,
    int userId,
  ) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return NotificationSettingsModel.fromMap(maps.first);
  }

  /// Obtener o crear configuración por defecto
  Future<NotificationSettingsModel> getOrCreate(
    Database db,
    int userId,
  ) async {
    final existing = await findByUserId(db, userId);
    
    if (existing != null) {
      return existing;
    }

    // Crear configuración por defecto
    final defaultSettings = NotificationSettingsModel.defaultSettings(userId);
    await insert(db, defaultSettings);
    return defaultSettings;
  }

  /// Insertar configuración
  Future<int> insert(Database db, NotificationSettingsModel settings) async {
    return await db.insert(
      tableName,
      settings.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  /// Actualizar configuración
  Future<int> update(Database db, NotificationSettingsModel settings) async {
    return await db.update(
      tableName,
      settings.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'user_id = ?',
      whereArgs: [settings.userId],
    );
  }

  /// Eliminar configuración
  Future<int> delete(Database db, int userId) async {
    return await db.delete(
      tableName,
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }
}

