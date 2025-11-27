import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../domain/entities/notification.dart';
import '../../mappers/notification_mapper.dart';

class SupabaseNotificationDataSource {
  final SupabaseClient _client;

  SupabaseNotificationDataSource(this._client);

  /// Get all notifications for a user
  Future<List<Notification>> getNotifications(String userId) async {
    try {
      final response = await _client
          .from('notifications')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((row) => NotificationMapper.fromRow(row as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch notifications: $e');
    }
  }

  /// Get unread count for a user
  Future<int> getUnreadCount(String userId) async {
    try {
      final response = await _client
          .from('notifications')
          .select('id')
          .eq('user_id', userId)
          .eq('is_read', false);

      return (response as List).length;
    } catch (e) {
      return 0;
    }
  }

  /// Mark a notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _client
          .from('notifications')
          .update({'is_read': true})
          .eq('id', notificationId);
    } catch (e) {
      throw Exception('Failed to mark notification as read: $e');
    }
  }

  /// Mark all notifications as read for a user
  Future<void> markAllAsRead(String userId) async {
    try {
      await _client
          .from('notifications')
          .update({'is_read': true})
          .eq('user_id', userId)
          .eq('is_read', false);
    } catch (e) {
      throw Exception('Failed to mark all notifications as read: $e');
    }
  }

  /// Create a notification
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
    try {
      final now = DateTime.now().toUtc();

      await _client.from('notifications').insert({
        'user_id': userId,
        'type': type.name,
        'actor_id': actorId,
        'post_id': postId,
        'comment_id': commentId,
        'chat_id': chatId,
        'message_id': messageId,
        'title': title,
        'body': body,
        'is_read': false,
        'created_at': now.toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to create notification: $e');
    }
  }
}
