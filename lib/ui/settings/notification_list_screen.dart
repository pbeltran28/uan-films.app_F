import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/router/app_router.dart';
import '../../data/repository/notification_repository.dart';
import '../../data/local/model/notification_model.dart';
import '../../services/auth_service.dart';
import '../components/custom_app_bar.dart';

/// Pantalla de lista de notificaciones recibidas
class NotificationListScreen extends StatefulWidget {
  const NotificationListScreen({super.key});

  @override
  State<NotificationListScreen> createState() => _NotificationListScreenState();
}

class _NotificationListScreenState extends State<NotificationListScreen> {
  final NotificationRepository _repository = NotificationRepository();
  List<NotificationModel> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Recargar notificaciones cuando la pantalla se vuelve visible
    _loadNotifications();
  }

  /// Cargar notificaciones desde la base de datos
  Future<void> _loadNotifications() async {
    try {
      final user = AuthService.instance.currentUser;
      if (user?.id == null) {
        final loadedUser = await AuthService.instance.loadCurrentUser();
        if (loadedUser?.id == null) {
          setState(() => _isLoading = false);
          return;
        }
      }

      final userId = AuthService.instance.currentUser!.id!;
      final notifications = await _repository.getUserNotifications(userId);

      setState(() {
        _notifications = notifications;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar notificaciones: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  /// Marcar notificación como leída
  Future<void> _markAsRead(NotificationModel notification) async {
    if (notification.isRead || notification.id == null) return;

    try {
      await _repository.markAsRead(notification.id!);
      await _loadNotifications(); // Recargar lista
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al marcar como leída: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  /// Marcar todas como leídas
  Future<void> _markAllAsRead() async {
    try {
      final user = AuthService.instance.currentUser;
      if (user?.id == null) return;

      await _repository.markAllAsRead(user!.id!);
      await _loadNotifications();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Todas las notificaciones marcadas como leídas'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'Notificaciones',
        showBackButton: true,
        actions: [
          // Botón de configuración de notificaciones
          IconButton(
            icon: const Icon(
              Icons.settings_outlined,
              color: AppColors.textPrimary,
            ),
            onPressed: () {
              Navigator.pushNamed(context, AppRouter.notifications);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              )
            : RefreshIndicator(
                onRefresh: _loadNotifications,
                color: AppColors.primary,
                child: _buildNotificationsList(),
              ),
      ),
    );
  }

  Widget _buildNotificationsList() {
    
    if (_notifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.notifications_none,
              size: 80,
              color: AppColors.iconSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'No tienes notificaciones',
              style: AppTypography.h4.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Cuando recibas notificaciones aparecerán aquí',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textTertiary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Botón para marcar todas como leídas
        if (_notifications.any((n) => !n.isRead))
          Padding(
            padding: const EdgeInsets.all(16),
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _markAllAsRead,
                icon: const Icon(
                  Icons.done_all,
                  size: 18,
                  color: AppColors.primary,
                ),
                label: const Text(
                  'Marcar todas como leídas',
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
            ),
          ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: _notifications.length,
            separatorBuilder: (context, index) => const Divider(
              height: 1,
              color: AppColors.divider,
            ),
            itemBuilder: (context, index) {
              final notification = _notifications[index];
              return _buildNotificationItem(notification);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationItem(NotificationModel notification) {
    final bool isUnread = !notification.isRead;
    
    return Container(
      color: isUnread 
          ? AppColors.primary.withValues(alpha: 0.05)
          : Colors.transparent,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: _getNotificationColor(notification.type)
                .withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            _getNotificationIcon(notification.type),
            color: _getNotificationColor(notification.type),
            size: 24,
          ),
        ),
        title: Text(
          notification.title,
          style: AppTypography.bodyLarge.copyWith(
            fontWeight: isUnread ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              notification.message,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              notification.getRelativeTime(),
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textTertiary,
                fontSize: 12,
              ),
            ),
          ],
        ),
        trailing: isUnread
            ? Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              )
            : null,
        onTap: () {
          if (isUnread) {
            _markAsRead(notification);
          }
          // Acción al tocar la notificación (ir al detalle correspondiente)
        },
      ),
    );
  }

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.review:
        // Speech bubble con diagonal (como en la imagen)
        return Icons.rate_review_outlined;
      case NotificationType.like:
        return Icons.favorite;
      case NotificationType.comment:
        return Icons.chat_bubble;
      case NotificationType.follow:
        return Icons.person_add;
      case NotificationType.recommendation:
        return Icons.lightbulb;
      case NotificationType.system:
        return Icons.info;
    }
  }

  Color _getNotificationColor(NotificationType type) {
    switch (type) {
      case NotificationType.review:
        return AppColors.accentYellow;
      case NotificationType.like:
        return AppColors.accentRed;
      case NotificationType.comment:
        return AppColors.accentBlue;
      case NotificationType.follow:
        return AppColors.accentGreen;
      case NotificationType.recommendation:
        return AppColors.primary;
      case NotificationType.system:
        return AppColors.textSecondary;
    }
  }
}


