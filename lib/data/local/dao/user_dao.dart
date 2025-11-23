import 'package:sqflite/sqflite.dart';
import '../model/user_model.dart';

/// DAO (Data Access Object) para la tabla de usuarios
class UserDao {
  static const String tableName = 'users';

  /// Crear tabla de usuarios
  static Future<void> createTable(Database db) async {
    await db.execute('''
      CREATE TABLE $tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT,
        full_name TEXT NOT NULL,
        photo_url TEXT,
        auth_provider TEXT NOT NULL,
        google_id TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Índices para búsquedas rápidas
    await db.execute('''
      CREATE INDEX idx_users_email ON $tableName(email)
    ''');

    await db.execute('''
      CREATE INDEX idx_users_google_id ON $tableName(google_id)
    ''');
  }

  /// Insertar un nuevo usuario
  Future<int> insert(Database db, UserModel user) async {
    return await db.insert(
      tableName,
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  /// Buscar usuario por email
  Future<UserModel?> findByEmail(Database db, String email) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'email = ? AND is_deleted = 0',
      whereArgs: [email],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  /// Buscar usuario por Google ID
  Future<UserModel?> findByGoogleId(Database db, String googleId) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'google_id = ? AND is_deleted = 0',
      whereArgs: [googleId],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  /// Buscar usuario por ID
  Future<UserModel?> findById(Database db, int id) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'id = ? AND is_deleted = 0',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  /// Actualizar usuario
  Future<int> update(Database db, UserModel user) async {
    return await db.update(
      tableName,
      user.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  /// Eliminar usuario (soft delete)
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

  /// Eliminar usuario permanentemente
  Future<int> hardDelete(Database db, int id) async {
    return await db.delete(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Verificar si existe un usuario con el email
  Future<bool> emailExists(Database db, String email) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      columns: ['id'],
      where: 'email = ? AND is_deleted = 0',
      whereArgs: [email],
      limit: 1,
    );

    return maps.isNotEmpty;
  }

  /// Obtener todos los usuarios
  Future<List<UserModel>> findAll(Database db) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'is_deleted = 0',
      orderBy: 'created_at DESC',
    );

    return maps.map((map) => UserModel.fromMap(map)).toList();
  }

  /// Actualizar contraseña
  Future<int> updatePassword(Database db, int userId, String passwordHash) async {
    return await db.update(
      tableName,
      {
        'password_hash': passwordHash,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }
}

