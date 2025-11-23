/// Modelo de comentario en una reseña
class ReviewCommentModel {
  final int? id;
  final int reviewId;
  final int userId; // Usuario que hizo el comentario
  final String comment;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;

  ReviewCommentModel({
    this.id,
    required this.reviewId,
    required this.userId,
    required this.comment,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.isDeleted = false,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Factory para crear desde Map de base de datos
  factory ReviewCommentModel.fromMap(Map<String, dynamic> map) {
    return ReviewCommentModel(
      id: map['id'] as int?,
      reviewId: map['review_id'] as int,
      userId: map['user_id'] as int,
      comment: map['comment'] as String,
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
      'comment': comment,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted ? 1 : 0,
    };
  }

  /// Copiar con nuevos valores
  ReviewCommentModel copyWith({
    int? id,
    int? reviewId,
    int? userId,
    String? comment,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return ReviewCommentModel(
      id: id ?? this.id,
      reviewId: reviewId ?? this.reviewId,
      userId: userId ?? this.userId,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  /// Obtener tiempo relativo
  String getRelativeTime() {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Ahora';
        }
        return 'Hace ${difference.inMinutes} min';
      }
      if (difference.inHours == 1) {
        return 'Hace 1 hora';
      }
      return 'Hace ${difference.inHours} horas';
    } else if (difference.inDays == 1) {
      return 'Ayer';
    } else if (difference.inDays < 7) {
      return 'Hace ${difference.inDays} días';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return weeks == 1 ? 'Hace 1 semana' : 'Hace $weeks semanas';
    } else {
      final months = (difference.inDays / 30).floor();
      return months == 1 ? 'Hace 1 mes' : 'Hace $months meses';
    }
  }

  @override
  String toString() {
    return 'ReviewCommentModel(id: $id, reviewId: $reviewId, userId: $userId)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ReviewCommentModel &&
        other.id == id &&
        other.reviewId == reviewId &&
        other.userId == userId;
  }

  @override
  int get hashCode => id.hashCode ^ reviewId.hashCode ^ userId.hashCode;
}

