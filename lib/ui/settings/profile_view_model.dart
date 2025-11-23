import 'package:flutter/foundation.dart';
import '../../data/local/model/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/image_service.dart';
import '../../data/local/app_database.dart';
import '../../data/local/dao/user_dao.dart';

/// ViewModel para la pantalla de perfil
class ProfileViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService.instance;
  final ImageService _imageService = ImageService.instance;
  final UserDao _userDao = UserDao();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Cargar datos del usuario actual
  Future<void> loadCurrentUser() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await _authService.loadCurrentUser();
      if (_currentUser == null) {
        _errorMessage = 'No se encontró usuario autenticado';
      }
    } catch (e) {
      _errorMessage = 'Error al cargar el perfil: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Cambiar foto de perfil desde galería
  Future<ProfileUpdateResult> updatePhotoFromGallery() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (_currentUser == null) {
        return ProfileUpdateResult(
          success: false,
          message: 'No hay usuario autenticado',
        );
      }

      // Seleccionar imagen
      final imageResult = await _imageService.pickProfileImage(
        isGallery: true,
      );

      if (!imageResult.success) {
        _isLoading = false;
        notifyListeners();
        return ProfileUpdateResult(
          success: false,
          message: imageResult.message,
        );
      }

      // Actualizar en la base de datos
      final db = await AppDatabase.instance.database;
      final updatedUser = _currentUser!.copyWith(
        photoUrl: imageResult.imagePath,
      );

      await _userDao.update(db, updatedUser);
      _currentUser = updatedUser;

      _isLoading = false;
      notifyListeners();

      return ProfileUpdateResult(
        success: true,
        message: 'Foto de perfil actualizada exitosamente',
      );
    } catch (e) {
      _errorMessage = 'Error al actualizar foto: ${e.toString()}';
      _isLoading = false;
      notifyListeners();

      return ProfileUpdateResult(
        success: false,
        message: _errorMessage!,
      );
    }
  }

  /// Cambiar foto de perfil desde cámara
  Future<ProfileUpdateResult> updatePhotoFromCamera() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (_currentUser == null) {
        return ProfileUpdateResult(
          success: false,
          message: 'No hay usuario autenticado',
        );
      }

      // Tomar foto
      final imageResult = await _imageService.pickProfileImage(
        isGallery: false,
      );

      if (!imageResult.success) {
        _isLoading = false;
        notifyListeners();
        return ProfileUpdateResult(
          success: false,
          message: imageResult.message,
        );
      }

      // Actualizar en la base de datos
      final db = await AppDatabase.instance.database;
      final updatedUser = _currentUser!.copyWith(
        photoUrl: imageResult.imagePath,
      );

      await _userDao.update(db, updatedUser);
      _currentUser = updatedUser;

      _isLoading = false;
      notifyListeners();

      return ProfileUpdateResult(
        success: true,
        message: 'Foto de perfil actualizada exitosamente',
      );
    } catch (e) {
      _errorMessage = 'Error al actualizar foto: ${e.toString()}';
      _isLoading = false;
      notifyListeners();

      return ProfileUpdateResult(
        success: false,
        message: _errorMessage!,
      );
    }
  }

  /// Actualizar nombre del usuario
  Future<ProfileUpdateResult> updateFullName(String newName) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (_currentUser == null) {
        return ProfileUpdateResult(
          success: false,
          message: 'No hay usuario autenticado',
        );
      }

      // Actualizar en la base de datos
      final db = await AppDatabase.instance.database;
      final updatedUser = _currentUser!.copyWith(
        fullName: newName,
      );

      await _userDao.update(db, updatedUser);
      _currentUser = updatedUser;

      _isLoading = false;
      notifyListeners();

      return ProfileUpdateResult(
        success: true,
        message: 'Nombre actualizado exitosamente',
      );
    } catch (e) {
      _errorMessage = 'Error al actualizar nombre: ${e.toString()}';
      _isLoading = false;
      notifyListeners();

      return ProfileUpdateResult(
        success: false,
        message: _errorMessage!,
      );
    }
  }

  /// Cerrar sesión
  Future<void> signOut() async {
    await _authService.signOut();
    _currentUser = null;
    notifyListeners();
  }
}

/// Resultado de actualización de perfil
class ProfileUpdateResult {
  final bool success;
  final String message;

  ProfileUpdateResult({
    required this.success,
    required this.message,
  });
}







