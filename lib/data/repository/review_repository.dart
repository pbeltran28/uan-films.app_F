import 'package:sqflite/sqflite.dart';
import '../local/app_database.dart';
import '../local/dao/review_dao.dart';
import '../local/model/review_model.dart';

/// Repositorio para gestionar reseñas de películas
class ReviewRepository {
  final ReviewDao _reviewDao = ReviewDao();

  /// Obtener instancia de la base de datos
  Future<Database> get _database async => await AppDatabase.instance.database;

  /// Agregar reseña
  Future<ReviewResult> addReview(ReviewModel review) async {
    try {
      final db = await _database;

      // Verificar si ya existe reseña para esta película (TMDb)
      if (review.tmdbId != null) {
        final existing = await _reviewDao.findByUserAndTmdbId(
          db,
          review.userId,
          review.tmdbId!,
        );

        if (existing != null) {
          return ReviewResult(
            success: false,
            message: 'Ya has escrito una reseña para esta película',
          );
        }
      }

      final reviewId = await _reviewDao.insert(db, review);
      final createdReview = await _reviewDao.findById(db, reviewId);

      return ReviewResult(
        success: true,
        message: '¡Reseña publicada exitosamente!',
        review: createdReview,
      );
    } catch (e) {
      return ReviewResult(
        success: false,
        message: 'Error al publicar reseña: ${e.toString()}',
      );
    }
  }

  /// Obtener todas las reseñas de un usuario
  Future<List<ReviewModel>> getUserReviews(int userId) async {
    try {
      final db = await _database;
      return await _reviewDao.findByUserId(db, userId);
    } catch (e) {
      throw Exception('Error al obtener reseñas: ${e.toString()}');
    }
  }

  /// Obtener reseñas de una película (TMDb)
  Future<List<ReviewModel>> getMovieReviews(int tmdbId) async {
    try {
      final db = await _database;
      return await _reviewDao.findByTmdbId(db, tmdbId);
    } catch (e) {
      throw Exception('Error al obtener reseñas: ${e.toString()}');
    }
  }

  /// Obtener reseña de un usuario para una película
  Future<ReviewModel?> getUserReviewForMovie(int userId, int tmdbId) async {
    try {
      final db = await _database;
      return await _reviewDao.findByUserAndTmdbId(db, userId, tmdbId);
    } catch (e) {
      throw Exception('Error al obtener reseña: ${e.toString()}');
    }
  }

  /// Actualizar reseña
  Future<ReviewResult> updateReview(ReviewModel review) async {
    try {
      final db = await _database;
      await _reviewDao.update(db, review);

      return ReviewResult(
        success: true,
        message: 'Reseña actualizada exitosamente',
      );
    } catch (e) {
      return ReviewResult(
        success: false,
        message: 'Error al actualizar reseña: ${e.toString()}',
      );
    }
  }

  /// Eliminar reseña
  Future<ReviewResult> removeReview(int id) async {
    try {
      final db = await _database;
      await _reviewDao.delete(db, id);

      return ReviewResult(
        success: true,
        message: 'Reseña eliminada',
      );
    } catch (e) {
      return ReviewResult(
        success: false,
        message: 'Error al eliminar reseña: ${e.toString()}',
      );
    }
  }

  /// Obtener conteo de reseñas del usuario
  Future<int> getUserReviewCount(int userId) async {
    try {
      final db = await _database;
      return await _reviewDao.countByUserId(db, userId);
    } catch (e) {
      throw Exception('Error al contar reseñas: ${e.toString()}');
    }
  }

  /// Obtener calificación promedio de una película
  Future<double> getMovieAverageRating(int tmdbId) async {
    try {
      final db = await _database;
      return await _reviewDao.getAverageRatingByTmdbId(db, tmdbId);
    } catch (e) {
      throw Exception('Error al obtener promedio: ${e.toString()}');
    }
  }
}

/// Resultado de operación de reseña
class ReviewResult {
  final bool success;
  final String message;
  final ReviewModel? review;

  ReviewResult({
    required this.success,
    required this.message,
    this.review,
  });
}







