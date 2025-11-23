import 'package:sqflite/sqflite.dart';
import '../data/local/app_database.dart';
import '../data/local/dao/privacy_settings_dao.dart';
import '../data/local/model/privacy_settings_model.dart';
import 'auth_service.dart';

/// Servicio para manejar las configuraciones de privacidad
class PrivacyService {
  static final PrivacyService instance = PrivacyService._internal();
  
  PrivacyService._internal();

  final PrivacySettingsDao _privacyDao = PrivacySettingsDao();

  /// Obtener base de datos
  Future<Database> get _database async => await AppDatabase.instance.database;

  /// Obtener configuraciones de privacidad del usuario actual
  Future<PrivacySettingsModel?> getCurrentUserSettings() async {
    try {
      var currentUser = AuthService.instance.currentUser;
      
      // Si no hay usuario en memoria, intentar cargarlo desde la sesión
      if (currentUser == null) {
        currentUser = await AuthService.instance.loadCurrentUser();
      }
      
      if (currentUser == null || currentUser.id == null) {
        return null;
      }

      final db = await _database;
      final settings = await _privacyDao.findByUserId(db, currentUser.id!);
      
      // Si no existen configuraciones, crear unas por defecto
      if (settings == null) {
        return PrivacySettingsModel(
          userId: currentUser.id!,
          privateProfile: false,
          activityVisibility: 1, // Seguidores por defecto
          allowRecommendations: true,
          allowTargetedAds: false,
        );
      }

      return settings;
    } catch (e) {
      print('Error al obtener configuraciones de privacidad: $e');
      return null;
    }
  }

  /// Guardar configuraciones de privacidad
  Future<bool> saveSettings({
    required bool privateProfile,
    required int activityVisibility,
    required bool allowRecommendations,
    required bool allowTargetedAds,
  }) async {
    try {
      var currentUser = AuthService.instance.currentUser;
      
      // Si no hay usuario en memoria, intentar cargarlo desde la sesión
      if (currentUser == null) {
        currentUser = await AuthService.instance.loadCurrentUser();
      }
      
      if (currentUser == null || currentUser.id == null) {
        return false;
      }

      final db = await _database;
      
      final settings = PrivacySettingsModel(
        userId: currentUser.id!,
        privateProfile: privateProfile,
        activityVisibility: activityVisibility,
        allowRecommendations: allowRecommendations,
        allowTargetedAds: allowTargetedAds,
      );

      await _privacyDao.upsert(db, settings);
      return true;
    } catch (e) {
      print('Error al guardar configuraciones de privacidad: $e');
      return false;
    }
  }

  /// Actualizar perfil privado
  Future<bool> updatePrivateProfile(bool value) async {
    try {
      final currentSettings = await getCurrentUserSettings();
      if (currentSettings == null) {
        return false;
      }

      return await saveSettings(
        privateProfile: value,
        activityVisibility: currentSettings.activityVisibility,
        allowRecommendations: currentSettings.allowRecommendations,
        allowTargetedAds: currentSettings.allowTargetedAds,
      );
    } catch (e) {
      print('Error al actualizar perfil privado: $e');
      return false;
    }
  }

  /// Actualizar visibilidad de actividad
  Future<bool> updateActivityVisibility(int value) async {
    try {
      final currentSettings = await getCurrentUserSettings();
      if (currentSettings == null) {
        return false;
      }

      return await saveSettings(
        privateProfile: currentSettings.privateProfile,
        activityVisibility: value,
        allowRecommendations: currentSettings.allowRecommendations,
        allowTargetedAds: currentSettings.allowTargetedAds,
      );
    } catch (e) {
      print('Error al actualizar visibilidad de actividad: $e');
      return false;
    }
  }

  /// Actualizar recomendaciones
  Future<bool> updateAllowRecommendations(bool value) async {
    try {
      final currentSettings = await getCurrentUserSettings();
      if (currentSettings == null) {
        return false;
      }

      return await saveSettings(
        privateProfile: currentSettings.privateProfile,
        activityVisibility: currentSettings.activityVisibility,
        allowRecommendations: value,
        allowTargetedAds: currentSettings.allowTargetedAds,
      );
    } catch (e) {
      print('Error al actualizar recomendaciones: $e');
      return false;
    }
  }

  /// Actualizar publicidad dirigida
  Future<bool> updateAllowTargetedAds(bool value) async {
    try {
      final currentSettings = await getCurrentUserSettings();
      if (currentSettings == null) {
        return false;
      }

      return await saveSettings(
        privateProfile: currentSettings.privateProfile,
        activityVisibility: currentSettings.activityVisibility,
        allowRecommendations: currentSettings.allowRecommendations,
        allowTargetedAds: value,
      );
    } catch (e) {
      print('Error al actualizar publicidad dirigida: $e');
      return false;
    }
  }
}

