import 'chat.dart';
import 'message.dart';

/// Extended Chat entity for chat list, includes unread count and last message info
class ChatWithUnread {
  final Chat chat;
  final int unreadCount;
  final Message? lastMessage;
  final DateTime? lastMessageAt;
  final String? otherUserId; // For direct chats, the ID of the other user
  final String? otherUserName; // For direct chats, the name of the other user
  final String? otherUserAvatarUrl; // For direct chats, the avatar of the other user

  const ChatWithUnread({
    required this.chat,
    required this.unreadCount,
    this.lastMessage,
    this.lastMessageAt,
    this.otherUserId,
    this.otherUserName,
    this.otherUserAvatarUrl,
  });

  ChatWithUnread copyWith({
    Chat? chat,
    int? unreadCount,
    Message? lastMessage,
    DateTime? lastMessageAt,
    String? otherUserId,
    String? otherUserName,
    String? otherUserAvatarUrl,
    bool clearLastMessage = false,
  }) {
    return ChatWithUnread(
      chat: chat ?? this.chat,
      unreadCount: unreadCount ?? this.unreadCount,
      lastMessage: clearLastMessage ? null : (lastMessage ?? this.lastMessage),
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      otherUserId: otherUserId ?? this.otherUserId,
      otherUserName: otherUserName ?? this.otherUserName,
      otherUserAvatarUrl: otherUserAvatarUrl ?? this.otherUserAvatarUrl,
    );
  }
}

