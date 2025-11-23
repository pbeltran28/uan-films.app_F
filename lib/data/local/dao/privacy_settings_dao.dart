import 'package:sqflite/sqflite.dart';
import '../model/privacy_settings_model.dart';

/// DAO (Data Access Object) para la tabla de configuraciones de privacidad
class PrivacySettingsDao {
  static const String tableName = 'privacy_settings';

  /// Crear tabla de configuraciones de privacidad
  static Future<void> createTable(Database db) async {
    await db.execute('''
      CREATE TABLE $tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL UNIQUE,
        private_profile INTEGER NOT NULL DEFAULT 0,
        activity_visibility INTEGER NOT NULL DEFAULT 1,
        allow_recommendations INTEGER NOT NULL DEFAULT 1,
        allow_targeted_ads INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    // Índice para búsquedas rápidas por usuario
    await db.execute('''
      CREATE INDEX idx_privacy_settings_user_id ON $tableName(user_id)
    ''');
  }

  /// Insertar o actualizar configuraciones de privacidad
  Future<int> upsert(Database db, PrivacySettingsModel settings) async {
    final existing = await findByUserId(db, settings.userId);
    
    if (existing != null) {
      // Actualizar existente
      return await update(db, settings);
    } else {
      // Insertar nuevo
      return await insert(db, settings);
    }
  }

  /// Insertar nuevas configuraciones de privacidad
  Future<int> insert(Database db, PrivacySettingsModel settings) async {
    return await db.insert(
      tableName,
      settings.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  /// Actualizar configuraciones de privacidad
  Future<int> update(Database db, PrivacySettingsModel settings) async {
    return await db.update(
      tableName,
      settings.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'user_id = ?',
      whereArgs: [settings.userId],
    );
  }

  /// Buscar configuraciones por ID de usuario
  Future<PrivacySettingsModel?> findByUserId(Database db, int userId) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return PrivacySettingsModel.fromMap(maps.first);
  }

  /// Buscar configuraciones por ID
  Future<PrivacySettingsModel?> findById(Database db, int id) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return PrivacySettingsModel.fromMap(maps.first);
  }

  /// Eliminar configuraciones de privacidad
  Future<int> delete(Database db, int userId) async {
    return await db.delete(
      tableName,
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }
}

