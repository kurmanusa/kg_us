import '../../domain/entities/notification.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/remote/supabase_notification_data_source.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final SupabaseNotificationDataSource _dataSource;

  NotificationRepositoryImpl(this._dataSource);

  @override
  Future<List<Notification>> getNotifications(String userId) async {
    return _dataSource.getNotifications(userId);
  }

  @override
  Future<int> getUnreadCount(String userId) async {
    return _dataSource.getUnreadCount(userId);
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    return _dataSource.markAsRead(notificationId);
  }

  @override
  Future<void> markAllAsRead(String userId) async {
    return _dataSource.markAllAsRead(userId);
  }

  @override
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
  }) async {
    return _dataSource.createNotification(
      userId: userId,
      type: type,
      actorId: actorId,
      postId: postId,
      commentId: commentId,
      chatId: chatId,
      messageId: messageId,
      title: title,
      body: body,
    );
  }
}
