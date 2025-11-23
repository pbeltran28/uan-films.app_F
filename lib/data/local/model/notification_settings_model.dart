/// Modelo de configuración de notificaciones del usuario
class NotificationSettingsModel {
  final int? id;
  final int userId;
  final bool silenceAll;
  final bool newReviews;
  final bool repliesAndReactions;
  final bool newFollowers;
  final bool recommendedMovies;
  final bool newsAndPopular;
  final bool newsAndUpdates;
  final DateTime createdAt;
  final DateTime updatedAt;

  NotificationSettingsModel({
    this.id,
    required this.userId,
    this.silenceAll = false,
    this.newReviews = true,
    this.repliesAndReactions = true,
    this.newFollowers = true,
    this.recommendedMovies = true,
    this.newsAndPopular = true,
    this.newsAndUpdates = true,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Factory para crear desde Map de base de datos
  factory NotificationSettingsModel.fromMap(Map<String, dynamic> map) {
    return NotificationSettingsModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      silenceAll: (map['silence_all'] as int) == 1,
      newReviews: (map['new_reviews'] as int) == 1,
      repliesAndReactions: (map['replies_and_reactions'] as int) == 1,
      newFollowers: (map['new_followers'] as int) == 1,
      recommendedMovies: (map['recommended_movies'] as int) == 1,
      newsAndPopular: (map['news_and_popular'] as int) == 1,
      newsAndUpdates: (map['news_and_updates'] as int) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  /// Convertir a Map para base de datos
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'silence_all': silenceAll ? 1 : 0,
      'new_reviews': newReviews ? 1 : 0,
      'replies_and_reactions': repliesAndReactions ? 1 : 0,
      'new_followers': newFollowers ? 1 : 0,
      'recommended_movies': recommendedMovies ? 1 : 0,
      'news_and_popular': newsAndPopular ? 1 : 0,
      'news_and_updates': newsAndUpdates ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Crear configuración por defecto
  factory NotificationSettingsModel.defaultSettings(int userId) {
    return NotificationSettingsModel(
      userId: userId,
      silenceAll: false,
      newReviews: true,
      repliesAndReactions: true,
      newFollowers: true,
      recommendedMovies: true,
      newsAndPopular: true,
      newsAndUpdates: true,
    );
  }

  /// Copiar con nuevos valores
  NotificationSettingsModel copyWith({
    int? id,
    int? userId,
    bool? silenceAll,
    bool? newReviews,
    bool? repliesAndReactions,
    bool? newFollowers,
    bool? recommendedMovies,
    bool? newsAndPopular,
    bool? newsAndUpdates,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return NotificationSettingsModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      silenceAll: silenceAll ?? this.silenceAll,
      newReviews: newReviews ?? this.newReviews,
      repliesAndReactions: repliesAndReactions ?? this.repliesAndReactions,
      newFollowers: newFollowers ?? this.newFollowers,
      recommendedMovies: recommendedMovies ?? this.recommendedMovies,
      newsAndPopular: newsAndPopular ?? this.newsAndPopular,
      newsAndUpdates: newsAndUpdates ?? this.newsAndUpdates,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'NotificationSettingsModel(userId: $userId, silenceAll: $silenceAll)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is NotificationSettingsModel && other.userId == userId;
  }

  @override
  int get hashCode => userId.hashCode;
}

