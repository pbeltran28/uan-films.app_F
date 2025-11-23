/// Modelo de "me gusta" en una reseña
class ReviewLikeModel {
  final int? id;
  final int reviewId;
  final int userId; // Usuario que dio el like
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;

  ReviewLikeModel({
    this.id,
    required this.reviewId,
    required this.userId,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.isDeleted = false,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Factory para crear desde Map de base de datos
  factory ReviewLikeModel.fromMap(Map<String, dynamic> map) {
    return ReviewLikeModel(
      id: map['id'] as int?,
      reviewId: map['review_id'] as int,
      userId: map['user_id'] as int,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      isDeleted: (map['is_deleted'] as int) == 1,
    );
  }

  /// Convertir a Map para base de datos
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'review_id': reviewId,
      'user_id': userId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted ? 1 : 0,
    };
  }

  /// Copiar con nuevos valores
  ReviewLikeModel copyWith({
    int? id,
    int? reviewId,
    int? userId,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return ReviewLikeModel(
      id: id ?? this.id,
      reviewId: reviewId ?? this.reviewId,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  @override
  String toString() {
    return 'ReviewLikeModel(id: $id, reviewId: $reviewId, userId: $userId)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ReviewLikeModel &&
        other.id == id &&
        other.reviewId == reviewId &&
        other.userId == userId;
  }

  @override
  int get hashCode => id.hashCode ^ reviewId.hashCode ^ userId.hashCode;
}

