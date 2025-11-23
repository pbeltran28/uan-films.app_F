/// Modelo de película agregada por el usuario a su lista
class UserMovieModel {
  final int? id;
  final int userId;
  final int? tmdbId; // ID de TMDb API (opcional, si viene de la API)
  final String title;
  final String synopsis;
  final int year;
  final String genres; // Géneros separados por comas
  final String? posterUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;

  UserMovieModel({
    this.id,
    required this.userId,
    this.tmdbId,
    required this.title,
    required this.synopsis,
    required this.year,
    required this.genres,
    this.posterUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.isDeleted = false,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Factory para crear desde Map de base de datos
  factory UserMovieModel.fromMap(Map<String, dynamic> map) {
    return UserMovieModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      tmdbId: map['tmdb_id'] as int?,
      title: map['title'] as String,
      synopsis: map['synopsis'] as String,
      year: map['year'] as int,
      genres: map['genres'] as String,
      posterUrl: map['poster_url'] as String?,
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
      'tmdb_id': tmdbId,
      'title': title,
      'synopsis': synopsis,
      'year': year,
      'genres': genres,
      'poster_url': posterUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted ? 1 : 0,
    };
  }

  /// Copiar con nuevos valores
  UserMovieModel copyWith({
    int? id,
    int? userId,
    int? tmdbId,
    String? title,
    String? synopsis,
    int? year,
    String? genres,
    String? posterUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return UserMovieModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      tmdbId: tmdbId ?? this.tmdbId,
      title: title ?? this.title,
      synopsis: synopsis ?? this.synopsis,
      year: year ?? this.year,
      genres: genres ?? this.genres,
      posterUrl: posterUrl ?? this.posterUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  /// Obtener lista de géneros como array
  List<String> get genresList => genres.split(',').map((e) => e.trim()).toList();

  @override
  String toString() {
    return 'UserMovieModel(id: $id, userId: $userId, title: $title, year: $year)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is UserMovieModel &&
        other.id == id &&
        other.userId == userId &&
        other.title == title;
  }

  @override
  int get hashCode => id.hashCode ^ userId.hashCode ^ title.hashCode;
}







