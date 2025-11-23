import 'package:sqflite/sqflite.dart';
import '../model/problem_report_model.dart';

/// DAO (Data Access Object) para la tabla de reportes de problemas
class ProblemReportDao {
  static const String tableName = 'problem_reports';

  /// Crear tabla de reportes de problemas
  static Future<void> createTable(Database db) async {
    await db.execute('''
      CREATE TABLE $tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        description TEXT NOT NULL,
        email TEXT,
        status TEXT NOT NULL DEFAULT 'pending',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
      )
    ''');

    // Índices para búsquedas rápidas
    await db.execute('''
      CREATE INDEX idx_problem_reports_user_id ON $tableName(user_id)
    ''');

    await db.execute('''
      CREATE INDEX idx_problem_reports_status ON $tableName(status)
    ''');

    await db.execute('''
      CREATE INDEX idx_problem_reports_created_at ON $tableName(created_at)
    ''');
  }

  /// Insertar un nuevo reporte
  Future<int> insert(Database db, ProblemReportModel report) async {
    return await db.insert(
      tableName,
      report.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  /// Buscar reportes por ID de usuario
  Future<List<ProblemReportModel>> findByUserId(Database db, int userId) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );

    return maps.map((map) => ProblemReportModel.fromMap(map)).toList();
  }

  /// Buscar reporte por ID
  Future<ProblemReportModel?> findById(Database db, int id) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return ProblemReportModel.fromMap(maps.first);
  }

  /// Obtener todos los reportes
  Future<List<ProblemReportModel>> findAll(Database db, {String? status}) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: status != null ? 'status = ?' : null,
      whereArgs: status != null ? [status] : null,
      orderBy: 'created_at DESC',
    );

    return maps.map((map) => ProblemReportModel.fromMap(map)).toList();
  }

  /// Actualizar estado de un reporte
  Future<int> updateStatus(Database db, int id, String status) async {
    return await db.update(
      tableName,
      {
        'status': status,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Eliminar un reporte
  Future<int> delete(Database db, int id) async {
    return await db.delete(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

