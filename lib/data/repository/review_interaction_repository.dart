import 'package:sqflite/sqflite.dart';
import '../local/app_database.dart';
import '../local/dao/review_like_dao.dart';
import '../local/dao/review_comment_dao.dart';
import '../local/dao/user_dao.dart';
import '../local/model/review_like_model.dart';
import '../local/model/review_comment_model.dart';
import '../local/model/user_model.dart';

/// Repositorio para gestionar interacciones con reseñas (likes y comentarios)
class ReviewInteractionRepository {
  final ReviewLikeDao _likeDao = ReviewLikeDao();
  final ReviewCommentDao _commentDao = ReviewCommentDao();
  final UserDao _userDao = UserDao();

  /// Obtener instancia de la base de datos
  Future<Database> get _database async => await AppDatabase.instance.database;

  // ============================================
  // LIKES
  // ============================================

  /// Toggle like en una reseña
  Future<ReviewInteractionResult> toggleLike(int userId, int reviewId) async {
    try {
      final db = await _database;
      final liked = await _likeDao.toggleLike(db, userId, reviewId);

      return ReviewInteractionResult(
        success: true,
        message: liked ? 'Like agregado' : 'Like eliminado',
        data: liked,
      );
    } catch (e) {
      return ReviewInteractionResult(
        success: false,
        message: 'Error al actualizar like: ${e.toString()}',
      );
    }
  }

  /// Verificar si un usuario dio like a una reseña
  Future<bool> userLikedReview(int userId, int reviewId) async {
    try {
      final db = await _database;
      return await _likeDao.userLikedReview(db, userId, reviewId);
    } catch (e) {
      return false;
    }
  }

  /// Contar likes de una reseña
  Future<int> getLikeCount(int reviewId) async {
    try {
      final db = await _database;
      return await _likeDao.countByReviewId(db, reviewId);
    } catch (e) {
      return 0;
    }
  }

  // ============================================
  // COMENTARIOS
  // ============================================

  /// Agregar comentario a una reseña
  Future<ReviewInteractionResult> addComment(
    int userId,
    int reviewId,
    String comment,
  ) async {
    try {
      if (comment.trim().isEmpty) {
        return ReviewInteractionResult(
          success: false,
          message: 'El comentario no puede estar vacío',
        );
      }

      final db = await _database;
      final commentModel = ReviewCommentModel(
        reviewId: reviewId,
        userId: userId,
        comment: comment.trim(),
      );

      final commentId = await _commentDao.insert(db, commentModel);
      final createdComment = await _commentDao.findById(db, commentId);

      return ReviewInteractionResult(
        success: true,
        message: 'Comentario agregado',
        comment: createdComment,
      );
    } catch (e) {
      return ReviewInteractionResult(
        success: false,
        message: 'Error al agregar comentario: ${e.toString()}',
      );
    }
  }

  /// Obtener comentarios de una reseña con información del usuario
  Future<List<CommentWithUser>> getCommentsWithUsers(int reviewId) async {
    try {
      final db = await _database;
      final comments = await _commentDao.findByReviewId(db, reviewId);

      final List<CommentWithUser> commentsWithUsers = [];

      for (final comment in comments) {
        final user = await _userDao.findById(db, comment.userId);
        commentsWithUsers.add(
          CommentWithUser(
            comment: comment,
            user: user,
          ),
        );
      }

      return commentsWithUsers;
    } catch (e) {
      return [];
    }
  }

  /// Contar comentarios de una reseña
  Future<int> getCommentCount(int reviewId) async {
    try {
      final db = await _database;
      return await _commentDao.countByReviewId(db, reviewId);
    } catch (e) {
      return 0;
    }
  }
}

/// Resultado de operación de interacción
class ReviewInteractionResult {
  final bool success;
  final String message;
  final dynamic data;
  final ReviewCommentModel? comment;

  ReviewInteractionResult({
    required this.success,
    required this.message,
    this.data,
    this.comment,
  });
}

/// Comentario con información del usuario
class CommentWithUser {
  final ReviewCommentModel comment;
  final UserModel? user;

  CommentWithUser({
    required this.comment,
    this.user,
  });
}

