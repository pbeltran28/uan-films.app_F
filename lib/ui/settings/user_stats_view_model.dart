import 'package:flutter/foundation.dart';
import '../../data/local/model/review_model.dart';
import '../../data/local/model/user_model.dart';
import '../../data/local/app_database.dart';
import '../../data/local/dao/review_dao.dart';
import '../../services/auth_service.dart';

/// ViewModel para estadísticas del usuario
class UserStatsViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService.instance;
  final ReviewDao _reviewDao = ReviewDao();

  UserModel? _currentUser;
  int _totalReviews = 0;
  int _moviesWatched = 0;
  double _averageRating = 0.0;
  List<ReviewModel> _recentActivity = [];
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  int get totalReviews => _totalReviews;
  int get moviesWatched => _moviesWatched;
  double get averageRating => _averageRating;
  List<ReviewModel> get recentActivity => _recentActivity;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Cargar estadísticas del usuario
  Future<void> loadUserStats() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Obtener usuario actual
      _currentUser = await _authService.loadCurrentUser();
      
      if (_currentUser == null) {
        _errorMessage = 'No se encontró usuario autenticado';
        _isLoading = false;
        notifyListeners();
        return;
      }

      final db = await AppDatabase.instance.database;
      final userId = _currentUser!.id!;

      // Obtener estadísticas
      _totalReviews = await _reviewDao.countByUserId(db, userId);
      _moviesWatched = await _reviewDao.countUniqueMoviesByUserId(db, userId);
      _averageRating = await _reviewDao.getAverageRatingByUserId(db, userId);
      _recentActivity = await _reviewDao.findRecentByUserId(db, userId, limit: 10);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error al cargar estadísticas: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Formatear fecha de miembro
  String getMemberSince() {
    if (_currentUser == null) return 'Miembro';
    
    final months = [
      'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
      'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
    ];
    
    final date = _currentUser!.createdAt;
    return 'Miembro desde ${months[date.month - 1]} ${date.year}';
  }

  /// Formatear calificación a una decimal
  String getFormattedRating() {
    return _averageRating.toStringAsFixed(1);
  }
}







