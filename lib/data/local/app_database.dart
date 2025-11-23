import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'dao/user_dao.dart';
import 'dao/movie_dao.dart';
import 'dao/review_dao.dart';
import 'dao/notification_dao.dart';
import 'dao/notification_settings_dao.dart';
import 'dao/review_like_dao.dart';
import 'dao/review_comment_dao.dart';
import 'dao/movie_cache_dao.dart';
import 'dao/privacy_settings_dao.dart';
import 'dao/problem_report_dao.dart';

/// Base de datos de la aplicación
class AppDatabase {
  static final AppDatabase instance = AppDatabase._internal();
  static Database? _database;

  AppDatabase._internal();

  /// Versión de la base de datos
  static const int _version = 9;

  /// Nombre de la base de datos
  static const String _databaseName = 'uanfilms.db';

  /// Obtener instancia de la base de datos
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Inicializar base de datos
  Future<Database> _initDatabase() async {
    final String databasePath = await getDatabasesPath();
    final String path = join(databasePath, _databaseName);

    return await openDatabase(
      path,
      version: _version,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: _onConfigure,
    );
  }

  /// Configurar base de datos
  Future<void> _onConfigure(Database db) async {
    // Habilitar foreign keys
    await db.execute('PRAGMA foreign_keys = ON');
    
    // Limpiar caché expirado al iniciar (si la tabla existe)
    try {
      final cacheDao = MovieCacheDao();
      await cacheDao.clearExpired(db);
    } catch (e) {
      // Si la tabla no existe aún, ignorar el error
    }
  }

  /// Crear tablas
  Future<void> _onCreate(Database db, int version) async {
    print('📦 Creando base de datos por primera vez...');
    
    // Crear tabla de usuarios
    await UserDao.createTable(db);
    print('✅ Tabla users creada');

    // Crear tabla de películas del usuario
    await MovieDao.createTable(db);
    print('✅ Tabla user_movies creada');

    // Crear tabla de reseñas
    await ReviewDao.createTable(db);
    print('✅ Tabla reviews creada');

    // Crear tabla de notificaciones
    await NotificationDao.createTable(db);
    print('✅ Tabla notifications creada');

    // Crear tabla de configuración de notificaciones
    await NotificationSettingsDao.createTable(db);
    print('✅ Tabla notification_settings creada');

    // Crear tabla de likes en reseñas
    await ReviewLikeDao.createTable(db);
    print('✅ Tabla review_likes creada');

    // Crear tabla de comentarios en reseñas
    await ReviewCommentDao.createTable(db);
    print('✅ Tabla review_comments creada');

    // Crear tabla de caché de películas
    await MovieCacheDao.createTable(db);
    print('✅ Tabla movie_cache creada');

    // Crear tabla de configuraciones de privacidad
    await PrivacySettingsDao.createTable(db);
    print('✅ Tabla privacy_settings creada');

    // Crear tabla de reportes de problemas
    await ProblemReportDao.createTable(db);
    print('✅ Tabla problem_reports creada');

    // Insertar datos de prueba solo en modo debug
    if (kDebugMode) {
      print('🌱 Insertando datos de prueba...');
      await _insertSeedData(db);
      print('✅ Datos de prueba insertados');
    }
  }

  /// Insertar datos de prueba (seed data) solo en modo debug
  Future<void> _insertSeedData(Database db) async {
    final now = DateTime.now().toIso8601String();

    // Helper para hashear contraseñas
    String hashPassword(String password) {
      final bytes = utf8.encode(password);
      final digest = sha256.convert(bytes);
      return digest.toString();
    }

    try {
      // Usuario 1: Demo
      await db.insert('users', {
        'email': 'demo@uanfilms.com',
        'password_hash': hashPassword('demo123'),
        'full_name': 'Usuario Demo',
        'photo_url': null,
        'auth_provider': 'email',
        'google_id': null,
        'created_at': now,
        'updated_at': now,
        'is_deleted': 0,
      });
      print('  ✓ Usuario demo creado: demo@uanfilms.com / demo123');

      // Usuario 2: Admin
      await db.insert('users', {
        'email': 'admin@uanfilms.com',
        'password_hash': hashPassword('admin123'),
        'full_name': 'Administrador',
        'photo_url': null,
        'auth_provider': 'email',
        'google_id': null,
        'created_at': now,
        'updated_at': now,
        'is_deleted': 0,
      });
      print('  ✓ Usuario admin creado: admin@uanfilms.com / admin123');

      // Usuario 3: Test
      await db.insert('users', {
        'email': 'test@test.com',
        'password_hash': hashPassword('test123'),
        'full_name': 'Usuario de Prueba',
        'photo_url': null,
        'auth_provider': 'email',
        'google_id': null,
        'created_at': now,
        'updated_at': now,
        'is_deleted': 0,
      });
      print('  ✓ Usuario test creado: test@test.com / test123');
    } catch (e) {
      print('⚠️ Error al insertar datos de prueba: $e');
    }
  }

  /// Actualizar base de datos
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    print('📦 Actualizando base de datos de versión $oldVersion a $newVersion...');
    
    // Migración a versión 2: Agregar tabla de películas del usuario
    if (oldVersion < 2) {
      print('  📝 Agregando tabla user_movies...');
      await MovieDao.createTable(db);
      print('  ✅ Tabla user_movies creada');
    }

    // Migración a versión 3: Agregar tabla de reseñas
    if (oldVersion < 3) {
      print('  📝 Agregando tabla reviews...');
      await ReviewDao.createTable(db);
      print('  ✅ Tabla reviews creada');
    }

    // Migración a versión 4: Agregar columna poster_path a reviews
    if (oldVersion < 4) {
      print('  📝 Agregando columna poster_path a tabla reviews...');
      await db.execute('ALTER TABLE reviews ADD COLUMN poster_path TEXT');
      print('  ✅ Columna poster_path agregada');
    }

    // Migración a versión 5: Agregar tablas de notificaciones
    if (oldVersion < 5) {
      print('  📝 Agregando tablas de notificaciones...');
      await NotificationDao.createTable(db);
      await NotificationSettingsDao.createTable(db);
      print('  ✅ Tablas de notificaciones creadas');
    }

    // Migración a versión 6: Agregar tablas de likes y comentarios en reseñas
    if (oldVersion < 6) {
      print('  📝 Agregando tablas de likes y comentarios en reseñas...');
      await ReviewLikeDao.createTable(db);
      await ReviewCommentDao.createTable(db);
      print('  ✅ Tablas de likes y comentarios creadas');
    }

    // Migración a versión 7: Agregar tabla de caché de películas
    if (oldVersion < 7) {
      print('  📝 Agregando tabla de caché de películas...');
      await MovieCacheDao.createTable(db);
      print('  ✅ Tabla de caché creada');
    }

    // Migración a versión 8: Agregar tabla de configuraciones de privacidad
    if (oldVersion < 8) {
      print('  📝 Agregando tabla de configuraciones de privacidad...');
      await PrivacySettingsDao.createTable(db);
      print('  ✅ Tabla privacy_settings creada');
    }

    // Migración a versión 9: Agregar tabla de reportes de problemas
    if (oldVersion < 9) {
      print('  📝 Agregando tabla de reportes de problemas...');
      await ProblemReportDao.createTable(db);
      print('  ✅ Tabla problem_reports creada');
    }
  }

  /// Cerrar base de datos
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }

  /// Eliminar base de datos (útil para testing)
  Future<void> deleteDatabase() async {
    final String databasePath = await getDatabasesPath();
    final String path = join(databasePath, _databaseName);
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }

  /// Reset database (eliminar y recrear)
  Future<void> reset() async {
    await deleteDatabase();
    _database = await _initDatabase();
  }
}
