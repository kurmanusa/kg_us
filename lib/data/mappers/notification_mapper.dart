import '../../domain/entities/notification.dart';

class NotificationMapper {
  /// Map a Supabase row to Notification entity
  static Notification fromRow(Map<String, dynamic> row) {
    return Notification(
      id: row['id'] as String,
      userId: row['user_id'] as String,
      type: _parseNotificationType(row['type'] as String),
      actorId: row['actor_id'] as String?,
      postId: row['post_id'] as String?,
      commentId: row['comment_id'] as String?,
      chatId: row['chat_id'] as String?,
      messageId: row['message_id'] as String?,
      title: row['title'] as String?,
      body: row['body'] as String?,
      isRead: row['is_read'] as bool? ?? false,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }

  /// Map Notification entity to Supabase insert format
  static Map<String, dynamic> toRow(Notification notification) {
    return {
      'id': notification.id,
      'user_id': notification.userId,
      'type': notification.type.name,
      'actor_id': notification.actorId,
      'post_id': notification.postId,
      'comment_id': notification.commentId,
      'chat_id': notification.chatId,
      'message_id': notification.messageId,
      'title': notification.title,
      'body': notification.body,
      'is_read': notification.isRead,
      'created_at': notification.createdAt.toIso8601String(),
    };
  }

  static NotificationType _parseNotificationType(String type) {
    switch (type) {
      case 'post_like':
        return NotificationType.postLike;
      case 'post_comment':
        return NotificationType.postComment;
      case 'comment_reply':
        return NotificationType.commentReply;
      case 'new_follower':
        return NotificationType.newFollower;
      case 'chat_message':
        return NotificationType.chatMessage;
      case 'system':
        return NotificationType.system;
      default:
        return NotificationType.system;
    }
  }
}
