import '../entities/chat.dart';
import '../entities/message.dart';
import '../entities/chat_with_unread.dart';

abstract class ChatRepository {
  /// Get all chats for current user
  Future<List<Chat>> getChats();

  /// Get all chats for current user with unread counts and last message info
  Future<List<ChatWithUnread>> getChatsWithUnreadCounts();

  /// Get or create a direct chat between two users
  Future<Chat> getOrCreateDirectChat(String otherUserId);

  /// Get messages for a chat
  Future<List<Message>> getMessages(String chatId, {int limit = 50, int offset = 0});

  /// Send a message
  Future<Message> sendMessage({
    required String chatId,
    String? content,
    String? attachmentUrl,
  });

  /// Mark messages as read (also known as markChatAsRead)
  Future<void> markMessagesAsRead(String chatId);

  /// Get unread message count for a user (legacy method)
  Future<int> getUnreadMessageCount(String userId);

  /// Get total unread message count across all chats for current user
  Future<int> getTotalUnreadCount();
}
