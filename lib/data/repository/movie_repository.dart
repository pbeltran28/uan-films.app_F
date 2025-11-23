import 'package:sqflite/sqflite.dart';
import '../local/app_database.dart';
import '../local/dao/movie_dao.dart';
import '../local/model/user_movie_model.dart';

/// Repositorio para gestionar películas del usuario
class MovieRepository {
  final MovieDao _movieDao = MovieDao();

  /// Obtener instancia de la base de datos
  Future<Database> get _database async => await AppDatabase.instance.database;

  /// Agregar película a la lista del usuario
  Future<MovieResult> addMovie(UserMovieModel movie) async {
    try {
      final db = await _database;

      // Verificar si ya existe la película de TMDb en la lista del usuario
      if (movie.tmdbId != null) {
        final exists = await _movieDao.userHasTmdbMovie(
          db,
          movie.userId,
          movie.tmdbId!,
        );

        if (exists) {
          return MovieResult(
            success: false,
            message: 'Esta película ya está en tu lista',
          );
        }
      }

      final movieId = await _movieDao.insert(db, movie);
      final createdMovie = await _movieDao.findById(db, movieId);

      return MovieResult(
        success: true,
        message: 'Película agregada exitosamente',
        movie: createdMovie,
      );
    } catch (e) {
      return MovieResult(
        success: false,
        message: 'Error al agregar película: ${e.toString()}',
      );
    }
  }

  /// Obtener todas las películas de un usuario
  Future<List<UserMovieModel>> getUserMovies(int userId) async {
    try {
      final db = await _database;
      return await _movieDao.findByUserId(db, userId);
    } catch (e) {
      throw Exception('Error al obtener películas: ${e.toString()}');
    }
  }

  /// Obtener película por ID
  Future<UserMovieModel?> getMovieById(int id) async {
    try {
      final db = await _database;
      return await _movieDao.findById(db, id);
    } catch (e) {
      throw Exception('Error al obtener película: ${e.toString()}');
    }
  }

  /// Actualizar película
  Future<MovieResult> updateMovie(UserMovieModel movie) async {
    try {
      final db = await _database;
      await _movieDao.update(db, movie);

      return MovieResult(
        success: true,
        message: 'Película actualizada exitosamente',
      );
    } catch (e) {
      return MovieResult(
        success: false,
        message: 'Error al actualizar película: ${e.toString()}',
      );
    }
  }

  /// Eliminar película de la lista
  Future<MovieResult> removeMovie(int id) async {
    try {
      final db = await _database;
      await _movieDao.delete(db, id);

      return MovieResult(
        success: true,
        message: 'Película eliminada de tu lista',
      );
    } catch (e) {
      return MovieResult(
        success: false,
        message: 'Error al eliminar película: ${e.toString()}',
      );
    }
  }

  /// Obtener conteo de películas del usuario
  Future<int> getUserMovieCount(int userId) async {
    try {
      final db = await _database;
      return await _movieDao.countByUserId(db, userId);
    } catch (e) {
      throw Exception('Error al contar películas: ${e.toString()}');
    }
  }

  /// Eliminar todas las películas de un usuario
  Future<MovieResult> removeAllUserMovies(int userId) async {
    try {
      final db = await _database;
      await _movieDao.deleteAllByUserId(db, userId);

      return MovieResult(
        success: true,
        message: 'Todas las películas han sido eliminadas',
      );
    } catch (e) {
      return MovieResult(
        success: false,
        message: 'Error al eliminar películas: ${e.toString()}',
      );
    }
  }
}

/// Resultado de operación de película
class MovieResult {
  final bool success;
  final String message;
  final UserMovieModel? movie;

  MovieResult({
    required this.success,
    required this.message,
    this.movie,
  });
}







