class MovieListItemModel {
  final int id; 
  final String title;
  final String releaseDate; 
  final double voteAverage; 
  final String? posterPath; 

  MovieListItemModel({
    required this.id,
    required this.title,
    required this.releaseDate,
    required this.voteAverage,
    this.posterPath,
  });

  // Este factory solo necesita los campos que vienen en la lista de /movie/popular
  factory MovieListItemModel.fromJson(Map<String, dynamic> json) {
    return MovieListItemModel(
      id: json['id'] as int,
      title: json['title'] as String,
      releaseDate: json['release_date'] as String? ?? 'N/A',
      voteAverage: json['vote_average']?.toDouble() ?? 0.0, 
      posterPath: json['poster_path'] as String?, 
    );
  }

  /// Convertir a JSON para caché
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'release_date': releaseDate,
      'vote_average': voteAverage,
      'poster_path': posterPath,
    };
  }
}