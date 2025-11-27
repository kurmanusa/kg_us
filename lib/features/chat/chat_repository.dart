import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import 'message_model.dart';
import '../../domain/entities/chat_with_unread.dart';
import '../../data/datasources/remote/supabase_chat_data_source.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../auth/auth_state.dart';
import 'chat_utils.dart';

class ChatRepository {
  ChatRepository._internal() {
    try {
      final client = Supabase.instance.client;
      final dataSource = SupabaseChatDataSource(client);
      _impl = ChatRepositoryImpl(dataSource);
    } catch (e) {
      // Fallback to mock if Supabase not initialized
      _impl = null;
    }
  }

  static final ChatRepository instance = ChatRepository._internal();

  ChatRepositoryImpl? _impl;
  final Map<String, List<Message>> _messages = {};

  /// Get messages (synchronous - returns mock data if Supabase not available)
  List<Message> getMessages(String chatId) {
    if (_impl != null) {
      // Force async usage - return empty list
      return [];
    }
    return _messages[chatId] ?? [];
  }

  /// Get messages asynchronously (use this when Supabase is available)
  Future<List<Message>> getMessagesAsync(String chatId, {String? currentUserId}) async {
    if (_impl != null) {
      final domainMessages = await _impl!.getMessages(chatId);
      final userId = currentUserId ?? AuthState.instance.currentUser?.id;
      
      // Get chat members to determine receiver ID
      String? receiverId;
      if (userId != null) {
        try {
          final client = Supabase.instance.client;
          final members = await client
              .from('chat_members')
              .select('user_id')
              .eq('chat_id', chatId);
          
          final memberIds = (members as List)
              .map((m) => (m as Map<String, dynamic>)['user_id'] as String)
              .where((id) => id != userId)
              .toList();
          
          if (memberIds.isNotEmpty) {
            receiverId = memberIds.first; // For direct chat, there should be only one other member
          }
        } catch (e) {
          // If we can't get members, receiverId will be null
        }
      }
      
      return domainMessages.map((m) {
        return Message(
          id: m.id,
          chatId: m.chatId,
          senderId: m.senderId,
          receiverId: receiverId ?? '', // Use determined receiverId or empty
          text: m.content ?? '',
          createdAt: m.createdAt,
          imageUrl: m.attachmentUrl,
          status: MessageStatus.sent,
        );
      }).toList();
    }
    return getMessages(chatId);
  }

  /// Add a message
  Future<void> addMessage(String chatId, Message message) async {
    if (_impl != null) {
      await _impl!.sendMessage(
        chatId: chatId,
        content: message.text,
        attachmentUrl: message.imageUrl,
      );
      return;
    }
    // Mock implementation
    final list = _messages[chatId] ?? [];
    list.add(message);
    _messages[chatId] = list;
  }

  /// Get all chat IDs for user (synchronous - returns mock data)
  List<String> getAllChatIdsForUser(String userId) {
    if (_impl != null) {
      // Force async usage - return empty list
      return [];
    }
    return _messages.entries
        .where((e) => e.value.any((m) => m.senderId == userId || m.receiverId == userId))
        .map((e) => e.key)
        .toList();
  }

  /// Get all chat IDs for user asynchronously
  Future<List<String>> getAllChatIdsForUserAsync(String userId) async {
    if (_impl != null) {
      final chats = await _impl!.getChats();
      return chats.map((c) => c.id).toList();
    }
    return getAllChatIdsForUser(userId);
  }

  /// Get unread message count (synchronous - returns mock data)
  int getUnreadMessageCount(String userId) {
    if (_impl != null) {
      // Force async usage - return 0
      return 0;
    }
    int count = 0;
    for (final entry in _messages.entries) {
      final messages = entry.value;
      for (final message in messages) {
        if (message.receiverId == userId && message.status != MessageStatus.read) {
          count++;
          break;
        }
      }
    }
    return count;
  }

  /// Get unread message count asynchronously
  Future<int> getUnreadMessageCountAsync(String userId) async {
    if (_impl != null) {
      return _impl!.getUnreadMessageCount(userId);
    }
    return getUnreadMessageCount(userId);
  }

  bool hasUnreadMessages(String userId) {
    return getUnreadMessageCount(userId) > 0;
  }

  /// Mark messages as read
  Future<void> markMessagesAsRead(String chatId) async {
    if (_impl != null) {
      await _impl!.markMessagesAsRead(chatId);
    }
    // Mock implementation - update message statuses
    final messages = _messages[chatId] ?? [];
    for (int i = 0; i < messages.length; i++) {
      if (messages[i].status != MessageStatus.read) {
        _messages[chatId]![i] = messages[i].copyWith(status: MessageStatus.read);
      }
    }
  }

  /// Get or create a direct chat between current user and another user
  Future<String> getOrCreateDirectChat(String otherUserId) async {
    if (_impl != null) {
      final chat = await _impl!.getOrCreateDirectChat(otherUserId);
      return chat.id;
    }
    // Mock implementation - return chatId
    final currentUser = AuthState.instance.currentUser;
    if (currentUser == null) {
      throw Exception('User not authenticated');
    }
    return buildChatId(currentUser.id, otherUserId);
  }

  /// Get all chats with unread counts and last message info
  Future<List<ChatWithUnread>> getChatsWithUnreadCounts() async {
    if (_impl != null) {
      return _impl!.getChatsWithUnreadCounts();
    }
    // Mock implementation - return empty list
    return [];
  }

  /// Get total unread message count across all chats
  Future<int> getTotalUnreadCount() async {
    if (_impl != null) {
      return _impl!.getTotalUnreadCount();
    }
    final currentUser = AuthState.instance.currentUser;
    if (currentUser == null) {
      return 0;
    }
    return getUnreadMessageCountAsync(currentUser.id);
  }
}
