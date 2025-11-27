import '../entities/notification.dart';

abstract class NotificationRepository {
  /// Get all notifications for a user
  Future<List<Notification>> getNotifications(String userId);

  /// Get unread count for a user
  Future<int> getUnreadCount(String userId);

  /// Mark a notification as read
  Future<void> markAsRead(String notificationId);

  /// Mark all notifications as read for a user
  Future<void> markAllAsRead(String userId);

  /// Create a notification (usually called by other repositories)
  Future<void> createNotification({
    required String userId,
    required NotificationType type,
    String? actorId,
    String? postId,
    String? commentId,
    String? chatId,
    String? messageId,
    String? title,
    String? body,
  });
}
