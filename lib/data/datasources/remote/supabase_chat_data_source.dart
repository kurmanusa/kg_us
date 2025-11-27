import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../domain/entities/chat.dart';
import '../../../domain/entities/message.dart';
import '../../../domain/entities/chat_with_unread.dart';
import '../../mappers/message_mapper.dart';

class SupabaseChatDataSource {
  final SupabaseClient _client;

  SupabaseChatDataSource(this._client);

  /// Get all chats for current user
  Future<List<Chat>> getChats() async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      // Get all chats where user is a member
      final chatMembers = await _client
          .from('chat_members')
          .select('chat_id')
          .eq('user_id', currentUser.id);

      if (chatMembers.isEmpty) {
        return [];
      }

      final chatIds = (chatMembers as List)
          .map((row) => (row as Map<String, dynamic>)['chat_id'] as String)
          .toList();

      // Fetch chats one by one
      final List<Map<String, dynamic>> allChats = [];
      for (final chatId in chatIds) {
        try {
          final chat = await _client
              .from('chats')
              .select()
              .eq('id', chatId)
              .maybeSingle();
          if (chat != null) {
            allChats.add(chat);
          }
        } catch (e) {
          // Continue if one fails
        }
      }
      // Sort by created_at descending
      allChats.sort((a, b) {
        final aTime = DateTime.parse(a['created_at'] as String);
        final bTime = DateTime.parse(b['created_at'] as String);
        return bTime.compareTo(aTime);
      });
      final chats = allChats;

      return (chats as List)
          .map((row) => Chat(
                id: row['id'] as String,
                isGroup: row['is_group'] as bool? ?? false,
                title: row['title'] as String?,
                createdAt: DateTime.parse(row['created_at'] as String),
                createdBy: row['created_by'] as String?,
              ))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch chats: $e');
    }
  }

  /// Get or create a direct chat between two users
  Future<Chat> getOrCreateDirectChat(String otherUserId) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      // Check if chat already exists
      final existingChats = await _client
          .from('chat_members')
          .select('chat_id')
          .eq('user_id', currentUser.id);

      for (final row in existingChats) {
        final chatId = (row)['chat_id'] as String;
        final chat = await _client
            .from('chats')
            .select()
            .eq('id', chatId)
            .eq('is_group', false)
            .maybeSingle();

        if (chat != null) {
          final members = await _client
              .from('chat_members')
              .select('user_id')
              .eq('chat_id', chatId);

          final memberIds = (members as List)
              .map((m) => (m as Map<String, dynamic>)['user_id'] as String)
              .toList();

          if (memberIds.contains(otherUserId) && memberIds.length == 2) {
            return Chat(
              id: chat['id'] as String,
              isGroup: false,
              createdAt: DateTime.parse(chat['created_at'] as String),
              createdBy: chat['created_by'] as String?,
            );
          }
        }
      }

      // Create new chat
      final now = DateTime.now().toUtc();
      final chatResponse = await _client.from('chats').insert({
        'is_group': false,
        'created_at': now.toIso8601String(),
        'created_by': currentUser.id,
      }).select().single();

      final chatId = chatResponse['id'] as String;

      // Add both users as members
      await _client.from('chat_members').insert([
        {
          'chat_id': chatId,
          'user_id': currentUser.id,
          'joined_at': now.toIso8601String(),
        },
        {
          'chat_id': chatId,
          'user_id': otherUserId,
          'joined_at': now.toIso8601String(),
        },
      ]);

      return Chat(
        id: chatId,
        isGroup: false,
        createdAt: now,
        createdBy: currentUser.id,
      );
    } catch (e) {
      throw Exception('Failed to get or create chat: $e');
    }
  }

  /// Get messages for a chat
  Future<List<Message>> getMessages(
    String chatId, {
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final response = await _client
          .from('messages')
          .select()
          .eq('chat_id', chatId)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      final List<Message> messages = [];

      for (final row in response) {
        // Filter out deleted messages
        if (row['deleted_at'] != null) {
          continue;
        }

        messages.add(MessageMapper.fromRow(row));
      }

      // Reverse to get chronological order
      return messages.reversed.toList();
    } catch (e) {
      throw Exception('Failed to fetch messages: $e');
    }
  }

  /// Send a message
  Future<Message> sendMessage({
    required String chatId,
    String? content,
    String? attachmentUrl,
  }) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final now = DateTime.now().toUtc();

      final response = await _client.from('messages').insert({
        'chat_id': chatId,
        'sender_id': currentUser.id,
        'content': content,
        'attachment_url': attachmentUrl,
        'created_at': now.toIso8601String(),
      }).select().single();

      return MessageMapper.fromRow(response);
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  /// Mark messages as read
  Future<void> markMessagesAsRead(String chatId) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final now = DateTime.now().toUtc();

      await _client
          .from('chat_members')
          .update({
            'last_read_at': now.toIso8601String(),
          })
          .eq('chat_id', chatId)
          .eq('user_id', currentUser.id);
    } catch (e) {
      throw Exception('Failed to mark messages as read: $e');
    }
  }

  /// Get unread message count for a user
  Future<int> getUnreadMessageCount(String userId) async {
    try {
      // Get all chats for user
      final chatMembers = await _client
          .from('chat_members')
          .select('chat_id, last_read_at')
          .eq('user_id', userId);

      int unreadCount = 0;

      for (final member in chatMembers) {
        final chatId = (member)['chat_id'] as String;
        final lastReadAt = member['last_read_at'] as String?;

        var query = _client
            .from('messages')
            .select('id, deleted_at, created_at')
            .eq('chat_id', chatId)
            .neq('sender_id', userId); // Only messages from others

        if (lastReadAt != null) {
          query = query.gt('created_at', lastReadAt);
        }

        final unreadMessages = await query;
        // Filter out deleted messages
        final validUnread = (unreadMessages as List)
            .where((msg) => msg['deleted_at'] == null)
            .toList();
        unreadCount += validUnread.length;
      }

      return unreadCount;
    } catch (e) {
      return 0;
    }
  }

  /// Get all chats for current user with unread counts and last message info
  /// This method efficiently fetches all data in a single query using RPC or multiple optimized queries
  Future<List<ChatWithUnread>> getChatsWithUnreadCounts(String userId) async {
    try {
      final stopwatch = Stopwatch()..start();
      
      // Get all chat memberships with last_read_at
      final chatMemberships = await _client
          .from('chat_members')
          .select('chat_id, last_read_at')
          .eq('user_id', userId);

      if (chatMemberships.isEmpty) {
        return [];
      }

      final chatIds = (chatMemberships as List)
          .map((row) => (row as Map<String, dynamic>)['chat_id'] as String)
          .toList();

      // Create a map of chat_id -> last_read_at for quick lookup
      final lastReadAtMap = <String, DateTime?>{};
      for (final member in chatMemberships) {
        final chatId = member['chat_id'] as String;
        final lastReadAt = member['last_read_at'] as String?;
        lastReadAtMap[chatId] = lastReadAt != null ? DateTime.parse(lastReadAt) : null;
      }

      // Fetch all chats
      // Since Supabase doesn't have a simple 'in' filter, fetch chats individually
      final List<Map<String, dynamic>> chatsList = [];
      for (final chatId in chatIds) {
        try {
          final chat = await _client
              .from('chats')
              .select()
              .eq('id', chatId)
              .maybeSingle();
          if (chat != null) {
            chatsList.add(Map<String, dynamic>.from(chat));
          }
        } catch (e) {
          // Continue if one fails
        }
      }

      // For each chat, fetch:
      // 1. Last message
      // 2. Unread count
      // 3. Other user info (for direct chats)
      
      final List<ChatWithUnread> result = [];
      
      for (final chatRow in chatsList) {
        final chatId = chatRow['id'] as String;
        final isGroup = chatRow['is_group'] as bool? ?? false;
        final lastReadAt = lastReadAtMap[chatId];

        // Get last message
        final lastMessageQuery = _client
            .from('messages')
            .select()
            .eq('chat_id', chatId)
            .order('created_at', ascending: false)
            .limit(50); // Get more and filter deleted ones

        final lastMessageResponse = await lastMessageQuery;
        Map<String, dynamic>? lastMessageRow;
        // Find first non-deleted message
        for (final msg in lastMessageResponse) {
          final msgMap = Map<String, dynamic>.from(msg);
          if (msgMap['deleted_at'] == null) {
            lastMessageRow = msgMap;
            break;
          }
        }

        // Calculate unread count
        var unreadQuery = _client
            .from('messages')
            .select('id, deleted_at, created_at')
            .eq('chat_id', chatId)
            .neq('sender_id', userId);

        if (lastReadAt != null) {
          unreadQuery = unreadQuery.gt('created_at', lastReadAt.toIso8601String());
        }

        final unreadResponse = await unreadQuery;
        // Filter out deleted messages
        final validUnread = (unreadResponse as List)
            .where((msg) => msg['deleted_at'] == null)
            .toList();
        final unreadCount = validUnread.length;

        // For direct chats, get other user info
        String? otherUserId;
        String? otherUserName;
        String? otherUserAvatarUrl;

        if (!isGroup) {
          final membersResponse = await _client
              .from('chat_members')
              .select('user_id')
              .eq('chat_id', chatId)
              .neq('user_id', userId);

          final memberIds = (membersResponse as List)
              .map((row) => (row as Map<String, dynamic>)['user_id'] as String)
              .toList();

          if (memberIds.isNotEmpty) {
            otherUserId = memberIds.first;
            // Fetch other user profile
            try {
              final profileResponse = await _client
                  .from('profiles')
                  .select('id, full_name, avatar_url')
                  .eq('id', otherUserId)
                  .maybeSingle();

              if (profileResponse != null) {
                otherUserName = profileResponse['full_name'] as String?;
                otherUserAvatarUrl = profileResponse['avatar_url'] as String?;
              }
            } catch (e) {
              // Ignore profile fetch errors
            }
          }
        }

        // Build ChatWithUnread
        final chat = Chat(
          id: chatId,
          isGroup: isGroup,
          title: chatRow['title'] as String?,
          createdAt: DateTime.parse(chatRow['created_at'] as String),
          createdBy: chatRow['created_by'] as String?,
        );

        Message? lastMessage;
        DateTime? lastMessageAt;
        if (lastMessageRow != null) {
          lastMessageAt = DateTime.parse(lastMessageRow['created_at'] as String);
          lastMessage = MessageMapper.fromRow(lastMessageRow);
        }

        result.add(ChatWithUnread(
          chat: chat,
          unreadCount: unreadCount,
          lastMessage: lastMessage,
          lastMessageAt: lastMessageAt,
          otherUserId: otherUserId,
          otherUserName: otherUserName,
          otherUserAvatarUrl: otherUserAvatarUrl,
        ));
      }

      // Sort by last message time (most recent first), then by unread count
      result.sort((a, b) {
        // First, prioritize unread chats
        if (a.unreadCount > 0 && b.unreadCount == 0) return -1;
        if (a.unreadCount == 0 && b.unreadCount > 0) return 1;
        
        // Then sort by last message time
        final aTime = a.lastMessageAt ?? a.chat.createdAt;
        final bTime = b.lastMessageAt ?? b.chat.createdAt;
        return bTime.compareTo(aTime);
      });

      stopwatch.stop();
      if (kDebugMode) {
        print('getChatsWithUnreadCounts took ${stopwatch.elapsedMilliseconds}ms');
      }

      return result;
    } catch (e) {
      throw Exception('Failed to fetch chats with unread counts: $e');
    }
  }

  /// Get total unread message count across all chats for a user
  Future<int> getTotalUnreadCount(String userId) async {
    try {
      final chatsWithUnread = await getChatsWithUnreadCounts(userId);
      int total = 0;
      for (final chat in chatsWithUnread) {
        total += chat.unreadCount;
      }
      return total;
    } catch (e) {
      return 0;
    }
  }
}
