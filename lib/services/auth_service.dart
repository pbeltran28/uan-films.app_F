import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'dart:convert';
import '../data/local/app_database.dart';
import '../data/local/dao/user_dao.dart';
import '../data/local/model/user_model.dart';
import '../core/constants/email_config.dart';
import 'email_service.dart';

/// Servicio de autenticación
class AuthService {
  static final AuthService instance = AuthService._internal();
  
  AuthService._internal();

  final UserDao _userDao = UserDao();
  
  // Keys para SharedPreferences
  static const String _keyUserId = 'user_id';
  static const String _keyIsLoggedIn = 'is_logged_in';

  /// Obtener base de datos
  Future<Database> get _database async => await AppDatabase.instance.database;

  /// Usuario actual almacenado en memoria
  UserModel? _currentUser;

  /// Obtener usuario actual
  UserModel? get currentUser => _currentUser;

  /// Hash de contraseña usando SHA-256
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Guardar sesión en SharedPreferences
  Future<void> _saveSession(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyUserId, userId);
    await prefs.setBool(_keyIsLoggedIn, true);
  }

  /// Limpiar sesión de SharedPreferences
  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUserId);
    await prefs.setBool(_keyIsLoggedIn, false);
  }

  /// Verificar si hay sesión activa
  Future<bool> hasActiveSession() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  /// Cargar usuario actual desde la sesión
  Future<UserModel?> loadCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt(_keyUserId);
    
    if (userId == null) return null;

    final db = await _database;
    _currentUser = await _userDao.findById(db, userId);
    return _currentUser;
  }

  /// Registrar usuario con email y contraseña
  Future<AuthResult> registerWithEmail({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final db = await _database;

      // Verificar si el email ya existe
      final exists = await _userDao.emailExists(db, email);
      if (exists) {
        return AuthResult(
          success: false,
          message: 'El correo electrónico ya está registrado',
        );
      }

      // Hash de la contraseña
      final passwordHash = _hashPassword(password);

      // Crear usuario en la base de datos local
      final user = UserModel(
        email: email,
        passwordHash: passwordHash,
        fullName: fullName,
        authProvider: AuthProvider.email,
      );

      final userId = await _userDao.insert(db, user);
      final createdUser = await _userDao.findById(db, userId);

      if (createdUser != null) {
        _currentUser = createdUser;
        await _saveSession(userId);

        return AuthResult(
          success: true,
          message: 'Usuario registrado exitosamente',
          user: createdUser,
        );
      }

      return AuthResult(
        success: false,
        message: 'Error al crear el usuario',
      );
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Error al registrar: ${e.toString()}',
      );
    }
  }

  /// Iniciar sesión con email y contraseña
  Future<AuthResult> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final db = await _database;

      // Buscar usuario por email
      final user = await _userDao.findByEmail(db, email);

      if (user == null) {
        return AuthResult(
          success: false,
          message: 'Usuario no encontrado',
        );
      }

      // Verificar contraseña
      final passwordHash = _hashPassword(password);
      if (user.passwordHash != passwordHash) {
        return AuthResult(
          success: false,
          message: 'Contraseña incorrecta',
        );
      }

      _currentUser = user;
      await _saveSession(user.id!);

      return AuthResult(
        success: true,
        message: 'Inicio de sesión exitoso',
        user: user,
      );
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Error al iniciar sesión: ${e.toString()}',
      );
    }
  }

  /// Cerrar sesión
  Future<void> signOut() async {
    try {
      await _clearSession();
      _currentUser = null;
    } catch (e) {
      throw Exception('Error al cerrar sesión: ${e.toString()}');
    }
  }

  /// Enviar email de recuperación de contraseña
  Future<AuthResult> sendPasswordResetEmail(String email) async {
    try {
      final db = await _database;

      // Verificar que el usuario existe
      final user = await _userDao.findByEmail(db, email);

      if (user == null) {
        return AuthResult(
          success: false,
          message: 'No existe una cuenta con este correo electrónico',
        );
      }

      // Verificar que el usuario se registró con email/password
      if (user.authProvider != AuthProvider.email) {
        return AuthResult(
          success: false,
          message: 'Esta cuenta fue creada con Google. '
              'Inicia sesión con Google en su lugar.',
        );
      }

      // Verificar que la configuración de email está completa
      if (!EmailConfig.isConfigured()) {
        return AuthResult(
          success: false,
          message: EmailConfig.getConfigurationError(),
        );
      }

      // Generar token de recuperación
      final token = _generateResetToken(email);
      
      // Guardar token en SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('reset_token_$email', token);
      await prefs.setInt(
        'reset_token_${email}_expiry',
        DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch,
      );

      // Enviar correo electrónico con el token
      final emailService = EmailService.instance;
      final emailResult = await emailService.sendPasswordResetEmail(
        recipientEmail: email,
        recipientName: user.fullName,
        resetToken: token,
      );

      if (!emailResult.success) {
        return AuthResult(
          success: false,
          message: 'Error al enviar el correo: ${emailResult.message}',
        );
      }

      return AuthResult(
        success: true,
        message: 'Se ha enviado un correo de recuperación a $email. '
            'Revisa tu bandeja de entrada y sigue las instrucciones.',
      );
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Error al enviar email: ${e.toString()}',
      );
    }
  }

  /// Generar token de recuperación
  String _generateResetToken(String email) {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final data = '$email:$timestamp';
    final bytes = utf8.encode(data);
    final digest = sha256.convert(bytes);
    return digest.toString().substring(0, 32);
  }

  /// Restablecer contraseña
  Future<AuthResult> resetPassword({
    required String email,
    required String newPassword,
    required String token,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedToken = prefs.getString('reset_token_$email');
      final expiry = prefs.getInt('reset_token_${email}_expiry');

      // Verificar token
      if (savedToken == null || savedToken != token) {
        return AuthResult(
          success: false,
          message: 'Token de recuperación inválido',
        );
      }

      // Verificar expiración
      if (expiry == null || DateTime.now().millisecondsSinceEpoch > expiry) {
        return AuthResult(
          success: false,
          message: 'El token de recuperación ha expirado',
        );
      }

      final db = await _database;
      final user = await _userDao.findByEmail(db, email);

      if (user == null) {
        return AuthResult(
          success: false,
          message: 'Usuario no encontrado',
        );
      }

      // Actualizar contraseña
      final passwordHash = _hashPassword(newPassword);
      await _userDao.updatePassword(db, user.id!, passwordHash);

      // Limpiar token
      await prefs.remove('reset_token_$email');
      await prefs.remove('reset_token_${email}_expiry');

      return AuthResult(
        success: true,
        message: 'Contraseña actualizada exitosamente',
      );
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Error al restablecer contraseña: ${e.toString()}',
      );
    }
  }

  /// Cambiar contraseña (usuario autenticado)
  Future<AuthResult> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      if (_currentUser == null) {
        return AuthResult(
          success: false,
          message: 'No hay usuario autenticado',
        );
      }

      // Verificar contraseña actual
      final currentHash = _hashPassword(currentPassword);
      if (_currentUser!.passwordHash != currentHash) {
        return AuthResult(
          success: false,
          message: 'La contraseña actual es incorrecta',
        );
      }

      // Actualizar contraseña
      final db = await _database;
      final newHash = _hashPassword(newPassword);
      await _userDao.updatePassword(db, _currentUser!.id!, newHash);

      // Recargar usuario
      _currentUser = await _userDao.findById(db, _currentUser!.id!);

      return AuthResult(
        success: true,
        message: 'Contraseña actualizada exitosamente',
      );
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Error al cambiar contraseña: ${e.toString()}',
      );
    }
  }
}

/// Resultado de operación de autenticación
class AuthResult {
  final bool success;
  final String message;
  final UserModel? user;

  AuthResult({
    required this.success,
    required this.message,
    this.user,
  });
}

