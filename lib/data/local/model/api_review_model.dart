/// Modelo de reseña de la API de TMDb
class ApiReviewModel {
  final String id;
  final String author;
  final String content;
  final DateTime createdAt;
  final String? avatarPath;
  final double? rating;

  ApiReviewModel({
    required this.id,
    required this.author,
    required this.content,
    required this.createdAt,
    this.avatarPath,
    this.rating,
  });

  /// Factory para crear desde JSON de la API
  factory ApiReviewModel.fromJson(Map<String, dynamic> json) {
    return ApiReviewModel(
      id: json['id'] as String,
      author: json['author'] as String,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      avatarPath: json['author_details']?['avatar_path'] as String?,
      rating: json['author_details']?['rating']?.toDouble(),
    );
  }

  /// Convertir calificación de API (0-10) a nuestro formato
  int get ratingAsInt {
    if (rating == null) return 5; // Calificación por defecto
    return rating!.round();
  }
}







