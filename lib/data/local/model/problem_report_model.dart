/// Modelo de reporte de problemas
class ProblemReportModel {
  final int? id;
  final int? userId; // Null si es usuario no autenticado
  final String description;
  final String? email; // Email del usuario (opcional si no está autenticado)
  final String status; // 'pending', 'in_progress', 'resolved', 'closed'
  final DateTime createdAt;
  final DateTime updatedAt;

  ProblemReportModel({
    this.id,
    this.userId,
    required this.description,
    this.email,
    this.status = 'pending',
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Factory para crear desde Map de base de datos
  factory ProblemReportModel.fromMap(Map<String, dynamic> map) {
    return ProblemReportModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int?,
      description: map['description'] as String,
      email: map['email'] as String?,
      status: map['status'] as String? ?? 'pending',
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  /// Convertir a Map para base de datos
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'description': description,
      'email': email,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Copiar con nuevos valores
  ProblemReportModel copyWith({
    int? id,
    int? userId,
    String? description,
    String? email,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProblemReportModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      description: description ?? this.description,
      email: email ?? this.email,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'ProblemReportModel(id: $id, userId: $userId, status: $status, description: ${description.substring(0, description.length > 50 ? 50 : description.length)}...)';
  }
}

