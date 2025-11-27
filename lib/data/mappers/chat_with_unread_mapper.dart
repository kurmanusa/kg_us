import '../../domain/entities/chat_with_unread.dart';
import '../../domain/entities/chat.dart';
import '../../domain/entities/message.dart';

class ChatWithUnreadMapper {
  /// Map a Supabase row (from a joined query) to ChatWithUnread entity
  static ChatWithUnread fromRow(Map<String, dynamic> row, String currentUserId) {
    final chat = Chat(
      id: row['chat_id'] as String,
      isGroup: row['chat_is_group'] as bool? ?? false,
      title: row['chat_title'] as String?,
      createdAt: DateTime.parse(row['chat_created_at'] as String),
      createdBy: row['chat_created_by'] as String?,
    );

    // Parse unread count
    final unreadCount = (row['unread_count'] as num?)?.toInt() ?? 0;

    // Parse last message if available
    Message? lastMessage;
    DateTime? lastMessageAt;
    if (row['last_message_id'] != null) {
      lastMessageAt = DateTime.parse(row['last_message_created_at'] as String);
      lastMessage = Message(
        id: row['last_message_id'] as String,
        chatId: chat.id,
        senderId: row['last_message_sender_id'] as String,
        content: row['last_message_content'] as String?,
        attachmentUrl: row['last_message_attachment_url'] as String?,
        createdAt: lastMessageAt,
      );
    }

    return ChatWithUnread(
      chat: chat,
      unreadCount: unreadCount,
      lastMessage: lastMessage,
      lastMessageAt: lastMessageAt,
      otherUserId: row['other_user_id'] as String?,
      otherUserName: row['other_user_name'] as String?,
      otherUserAvatarUrl: row['other_user_avatar_url'] as String?,
    );
  }
}

