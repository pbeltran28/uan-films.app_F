import 'cast_model.dart';

class MovieDetailModel {
  final int id;
  final String title;
  final String overview;
  final String releaseDate;
  final String posterPath;
  final String backdropPath;
  final double voteAverage;
  final int runtime; 
  final List<String> genres; 
  final List<CastModel> cast;

  MovieDetailModel({
    required this.id,
    required this.title,
    required this.overview,
    required this.releaseDate,
    required this.posterPath,
    required this.backdropPath,
    required this.voteAverage,
    required this.runtime,
    required this.genres,
    required this.cast,
  });

  // Método de fábrica para crear la instancia desde el JSON de la API
  factory MovieDetailModel.fromJson(Map<String, dynamic> json) {
    return MovieDetailModel(
      id: json['id'] as int,
      title: json['title'] as String,
      overview: json['overview'] as String,
      releaseDate: json['release_date'] as String? ?? 'N/A',
      posterPath: json['poster_path'] as String? ?? '',
      backdropPath: json['backdrop_path'] as String? ?? '',
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      runtime: json['runtime'] as int? ?? 0,
      // Mapea la lista de géneros a una lista de nombres (Strings)
      genres: (json['genres'] as List<dynamic>?)
              ?.map((g) => g['name'] as String)
              .toList() ??
          [],
          cast: [],
    );
  }

  // Helper para obtener el año
  String get releaseYear => releaseDate.split('-').isNotEmpty ? releaseDate.split('-')[0] : 'N/A';

  // Helper para convertir runtime (minutos) a formato h m
  String get runtimeString {
    if (runtime == 0) return 'N/A';
    final int hours = runtime ~/ 60;
    final int minutes = runtime % 60;
    String result = '';
    if (hours > 0) {
      result += '${hours}h ';
    }
    result += '${minutes}m';
    return result.trim();
  }
}