/// Constantes de géneros de películas según TMDb API
/// https://developers.themoviedb.org/3/genres/get-movie-list

class GenreConstants {
  // IDs de géneros de TMDb
  static const int actionId = 28;
  static const int comedyId = 35;
  static const int dramaId = 18;
  static const int horrorId = 27;
  static const int adventureId = 12;
  static const int animationId = 16;
  static const int crimeId = 80;
  static const int documentaryId = 99;
  static const int familyId = 10751;
  static const int fantasyId = 14;
  static const int historyId = 36;
  static const int musicId = 10402;
  static const int mysteryId = 9648;
  static const int romanceId = 10749;
  static const int sciFiId = 878;
  static const int tvMovieId = 10770;
  static const int thrillerId = 53;
  static const int warId = 10752;
  static const int westernId = 37;

  // Mapa de géneros para uso en la UI
  static const Map<String, int> genreMap = {
    'Acción': actionId,
    'Comedia': comedyId,
    'Drama': dramaId,
    'Terror': horrorId,
    'Aventura': adventureId,
    'Animación': animationId,
    'Crimen': crimeId,
    'Documental': documentaryId,
    'Familia': familyId,
    'Fantasía': fantasyId,
    'Historia': historyId,
    'Música': musicId,
    'Misterio': mysteryId,
    'Romance': romanceId,
    'Ciencia Ficción': sciFiId,
    'Suspenso': thrillerId,
  };

  // Géneros principales para la pantalla Home
  static const List<String> mainGenres = [
    'Acción',
    'Comedia',
    'Drama',
    'Terror',
  ];

  // Método helper para obtener el ID de un género por nombre
  static int? getGenreId(String genreName) {
    return genreMap[genreName];
  }
}







