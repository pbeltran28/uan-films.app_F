import 'package:sqflite/sqflite.dart';
import '../local/app_database.dart';
import '../local/dao/notification_dao.dart';
import '../local/dao/notification_settings_dao.dart';
import '../local/model/notification_model.dart';
import '../local/model/notification_settings_model.dart';

/// Repositorio para gestionar notificaciones
class NotificationRepository {
  final NotificationDao _notificationDao = NotificationDao();
  final NotificationSettingsDao _settingsDao = NotificationSettingsDao();

  /// Obtener instancia de la base de datos
  Future<Database> get _database async => await AppDatabase.instance.database;

  // ============================================
  // NOTIFICACIONES
  // ============================================

  /// Crear una nueva notificación
  Future<NotificationResult> createNotification(
    NotificationModel notification,
  ) async {
    try {
      final db = await _database;

      // Verificar si el usuario tiene las notificaciones silenciadas
      final settings = await _settingsDao.getOrCreate(db, notification.userId);
      if (settings.silenceAll) {
        return NotificationResult(
          success: false,
          message: 'Notificaciones silenciadas',
        );
      }

      // Verificar si el tipo de notificación está habilitado
      final isEnabled = _isNotificationTypeEnabled(settings, notification.type);
      if (!isEnabled) {
        return NotificationResult(
          success: false,
          message: 'Tipo de notificación deshabilitado',
        );
      }

      final notificationId = await _notificationDao.insert(db, notification);
      final createdNotification = await _notificationDao.findById(
        db,
        notificationId,
      );

      return NotificationResult(
        success: true,
        message: 'Notificación creada',
        notification: createdNotification,
      );
    } catch (e) {
      return NotificationResult(
        success: false,
        message: 'Error al crear notificación: ${e.toString()}',
      );
    }
  }

  /// Obtener todas las notificaciones de un usuario
  Future<List<NotificationModel>> getUserNotifications(
    int userId, {
    bool? isRead,
    int? limit,
  }) async {
    try {
      final db = await _database;
      return await _notificationDao.findByUserId(
        db,
        userId,
        isRead: isRead,
        limit: limit,
      );
    } catch (e) {
      throw Exception('Error al obtener notificaciones: ${e.toString()}');
    }
  }

  /// Obtener notificación por ID
  Future<NotificationModel?> getNotificationById(int id) async {
    try {
      final db = await _database;
      return await _notificationDao.findById(db, id);
    } catch (e) {
      throw Exception('Error al obtener notificación: ${e.toString()}');
    }
  }

  /// Marcar notificación como leída
  Future<NotificationResult> markAsRead(int id) async {
    try {
      final db = await _database;
      await _notificationDao.markAsRead(db, id);

      return NotificationResult(
        success: true,
        message: 'Notificación marcada como leída',
      );
    } catch (e) {
      return NotificationResult(
        success: false,
        message: 'Error al marcar como leída: ${e.toString()}',
      );
    }
  }

  /// Marcar todas las notificaciones como leídas
  Future<NotificationResult> markAllAsRead(int userId) async {
    try {
      final db = await _database;
      await _notificationDao.markAllAsRead(db, userId);

      return NotificationResult(
        success: true,
        message: 'Todas las notificaciones marcadas como leídas',
      );
    } catch (e) {
      return NotificationResult(
        success: false,
        message: 'Error al marcar todas como leídas: ${e.toString()}',
      );
    }
  }

  /// Contar notificaciones no leídas
  Future<int> getUnreadCount(int userId) async {
    try {
      final db = await _database;
      return await _notificationDao.countUnread(db, userId);
    } catch (e) {
      throw Exception('Error al contar notificaciones: ${e.toString()}');
    }
  }

  /// Eliminar notificación
  Future<NotificationResult> deleteNotification(int id) async {
    try {
      final db = await _database;
      await _notificationDao.delete(db, id);

      return NotificationResult(
        success: true,
        message: 'Notificación eliminada',
      );
    } catch (e) {
      return NotificationResult(
        success: false,
        message: 'Error al eliminar notificación: ${e.toString()}',
      );
    }
  }

  /// Eliminar todas las notificaciones leídas
  Future<NotificationResult> deleteAllRead(int userId) async {
    try {
      final db = await _database;
      await _notificationDao.deleteAllRead(db, userId);

      return NotificationResult(
        success: true,
        message: 'Notificaciones leídas eliminadas',
      );
    } catch (e) {
      return NotificationResult(
        success: false,
        message: 'Error al eliminar notificaciones: ${e.toString()}',
      );
    }
  }

  // ============================================
  // CONFIGURACIÓN DE NOTIFICACIONES
  // ============================================

  /// Obtener configuración de notificaciones del usuario
  Future<NotificationSettingsModel> getSettings(int userId) async {
    try {
      final db = await _database;
      return await _settingsDao.getOrCreate(db, userId);
    } catch (e) {
      throw Exception('Error al obtener configuración: ${e.toString()}');
    }
  }

  /// Actualizar configuración de notificaciones
  Future<NotificationResult> updateSettings(
    NotificationSettingsModel settings,
  ) async {
    try {
      final db = await _database;
      await _settingsDao.upsert(db, settings);

      return NotificationResult(
        success: true,
        message: 'Configuración actualizada',
      );
    } catch (e) {
      return NotificationResult(
        success: false,
        message: 'Error al actualizar configuración: ${e.toString()}',
      );
    }
  }

  // ============================================
  // HELPERS
  // ============================================

  /// Verificar si un tipo de notificación está habilitado
  bool _isNotificationTypeEnabled(
    NotificationSettingsModel settings,
    NotificationType type,
  ) {
    switch (type) {
      case NotificationType.review:
        return settings.newReviews;
      case NotificationType.like:
      case NotificationType.comment:
        return settings.repliesAndReactions;
      case NotificationType.follow:
        return settings.newFollowers;
      case NotificationType.recommendation:
        return settings.recommendedMovies;
      case NotificationType.system:
        return settings.newsAndUpdates;
    }
  }
}

/// Resultado de operación de notificación
class NotificationResult {
  final bool success;
  final String message;
  final NotificationModel? notification;

  NotificationResult({
    required this.success,
    required this.message,
    this.notification,
  });
}

