/// Modelo de configuraciones de privacidad del usuario
class PrivacySettingsModel {
  final int? id;
  final int userId;
  final bool privateProfile;
  final int activityVisibility; // 0: Todos, 1: Seguidores, 2: Solo yo
  final bool allowRecommendations;
  final bool allowTargetedAds;
  final DateTime createdAt;
  final DateTime updatedAt;

  PrivacySettingsModel({
    this.id,
    required this.userId,
    this.privateProfile = false,
    this.activityVisibility = 1, // Por defecto: Seguidores
    this.allowRecommendations = true,
    this.allowTargetedAds = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Factory para crear desde Map de base de datos
  factory PrivacySettingsModel.fromMap(Map<String, dynamic> map) {
    return PrivacySettingsModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      privateProfile: (map['private_profile'] as int) == 1,
      activityVisibility: map['activity_visibility'] as int,
      allowRecommendations: (map['allow_recommendations'] as int) == 1,
      allowTargetedAds: (map['allow_targeted_ads'] as int) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  /// Convertir a Map para base de datos
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'private_profile': privateProfile ? 1 : 0,
      'activity_visibility': activityVisibility,
      'allow_recommendations': allowRecommendations ? 1 : 0,
      'allow_targeted_ads': allowTargetedAds ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Copiar con nuevos valores
  PrivacySettingsModel copyWith({
    int? id,
    int? userId,
    bool? privateProfile,
    int? activityVisibility,
    bool? allowRecommendations,
    bool? allowTargetedAds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PrivacySettingsModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      privateProfile: privateProfile ?? this.privateProfile,
      activityVisibility: activityVisibility ?? this.activityVisibility,
      allowRecommendations: allowRecommendations ?? this.allowRecommendations,
      allowTargetedAds: allowTargetedAds ?? this.allowTargetedAds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'PrivacySettingsModel(id: $id, userId: $userId, '
        'privateProfile: $privateProfile, activityVisibility: $activityVisibility, '
        'allowRecommendations: $allowRecommendations, allowTargetedAds: $allowTargetedAds)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is PrivacySettingsModel &&
        other.id == id &&
        other.userId == userId;
  }

  @override
  int get hashCode => id.hashCode ^ userId.hashCode;
}

/// Enum para visibilidad de actividad
enum ActivityVisibility {
  everyone, // 0: Todos
  followers, // 1: Seguidores
  onlyMe, // 2: Solo yo
}

