import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

/// Modelo de usuario para la aplicación
@JsonSerializable(fieldRename: FieldRename.snake)
class UserModel {
  final int? id;
  final String email;
  final String? passwordHash;
  final String fullName;
  final String? photoUrl;
  final AuthProvider authProvider;
  final String? googleId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;

  UserModel({
    this.id,
    required this.email,
    this.passwordHash,
    required this.fullName,
    this.photoUrl,
    required this.authProvider,
    this.googleId,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.isDeleted = false,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Factory para crear desde JSON
  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  /// Convertir a JSON
  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  /// Factory para crear desde Map de base de datos
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      email: map['email'] as String,
      passwordHash: map['password_hash'] as String?,
      fullName: map['full_name'] as String,
      photoUrl: map['photo_url'] as String?,
      authProvider: AuthProvider.values.firstWhere(
        (e) => e.toString().split('.').last == map['auth_provider'],
        orElse: () => AuthProvider.email,
      ),
      googleId: map['google_id'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      isDeleted: (map['is_deleted'] as int) == 1,
    );
  }

  /// Convertir a Map para base de datos
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'email': email,
      'password_hash': passwordHash,
      'full_name': fullName,
      'photo_url': photoUrl,
      'auth_provider': authProvider.toString().split('.').last,
      'google_id': googleId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted ? 1 : 0,
    };
  }

  /// Copiar con nuevos valores
  UserModel copyWith({
    int? id,
    String? email,
    String? passwordHash,
    String? fullName,
    String? photoUrl,
    AuthProvider? authProvider,
    String? googleId,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      fullName: fullName ?? this.fullName,
      photoUrl: photoUrl ?? this.photoUrl,
      authProvider: authProvider ?? this.authProvider,
      googleId: googleId ?? this.googleId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  @override
  String toString() {
    return 'UserModel(id: $id, email: $email, fullName: $fullName, authProvider: $authProvider)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is UserModel &&
        other.id == id &&
        other.email == email &&
        other.fullName == fullName;
  }

  @override
  int get hashCode => id.hashCode ^ email.hashCode ^ fullName.hashCode;
}

/// Proveedores de autenticación soportados
enum AuthProvider {
  email,
  google,
}

