/// Modelo de reseña de película
class ReviewModel {
  final int? id;
  final int userId;
  final int? movieId; // ID de película del usuario (user_movies)
  final int? tmdbId; // ID de TMDb (si es película de la API)
  final String movieTitle;
  final String? posterPath; // Ruta del poster (TMDb o local)
  final int rating; // Calificación de 1-10
  final String review;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;

  ReviewModel({
    this.id,
    required this.userId,
    this.movieId,
    this.tmdbId,
    required this.movieTitle,
    this.posterPath,
    required this.rating,
    required this.review,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.isDeleted = false,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Factory para crear desde Map de base de datos
  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    return ReviewModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      movieId: map['movie_id'] as int?,
      tmdbId: map['tmdb_id'] as int?,
      movieTitle: map['movie_title'] as String,
      posterPath: map['poster_path'] as String?,
      rating: map['rating'] as int,
      review: map['review'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      isDeleted: (map['is_deleted'] as int) == 1,
    );
  }

  /// Convertir a Map para base de datos
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'movie_id': movieId,
      'tmdb_id': tmdbId,
      'movie_title': movieTitle,
      'poster_path': posterPath,
      'rating': rating,
      'review': review,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted ? 1 : 0,
    };
  }

  /// Copiar con nuevos valores
  ReviewModel copyWith({
    int? id,
    int? userId,
    int? movieId,
    int? tmdbId,
    String? movieTitle,
    String? posterPath,
    int? rating,
    String? review,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return ReviewModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      movieId: movieId ?? this.movieId,
      tmdbId: tmdbId ?? this.tmdbId,
      movieTitle: movieTitle ?? this.movieTitle,
      posterPath: posterPath ?? this.posterPath,
      rating: rating ?? this.rating,
      review: review ?? this.review,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  @override
  String toString() {
    return 'ReviewModel(id: $id, movieTitle: $movieTitle, rating: $rating)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ReviewModel &&
        other.id == id &&
        other.userId == userId &&
        other.movieTitle == movieTitle;
  }

  @override
  int get hashCode => id.hashCode ^ userId.hashCode ^ movieTitle.hashCode;
}

