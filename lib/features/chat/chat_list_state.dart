import 'package:flutter/foundation.dart';
import '../../domain/entities/chat_with_unread.dart';
import '../../domain/entities/message.dart' as domain;
import 'chat_repository.dart';
import '../auth/auth_state.dart';
import '../../data/mappers/message_legacy_adapter.dart';
import 'message_model.dart' as legacy;

/// State management for chat list with real-time unread count updates
class ChatListState extends ChangeNotifier {
  static final ChatListState instance = ChatListState._internal();

  ChatListState._internal();

  List<ChatWithUnread> _chats = [];
  int _totalUnreadCount = 0;
  bool _isLoading = false;
  String? _error;

  List<ChatWithUnread> get chats => _chats;
  int get totalUnreadCount => _totalUnreadCount;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load chats with unread counts
  Future<void> loadChats({bool force = false}) async {
    // If we already have chats and not forcing reload, don't reload
    if (!force && _chats.isNotEmpty && !_isLoading) {
      return;
    }
    final currentUser = AuthState.instance.currentUser;
    if (currentUser == null) {
      _error = 'User not authenticated';
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final stopwatch = Stopwatch()..start();
      
      final chats = await ChatRepository.instance.getChatsWithUnreadCounts();
      final totalUnread = await ChatRepository.instance.getTotalUnreadCount();

      stopwatch.stop();
      if (kDebugMode) {
        debugPrint('ChatListState.loadChats took ${stopwatch.elapsedMilliseconds}ms');
      }

      _chats = chats;
      _totalUnreadCount = totalUnread;
      _isLoading = false;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mark a chat as read and update local state
  Future<void> markChatAsRead(String chatId) async {
    try {
      final stopwatch = Stopwatch()..start();
      
      await ChatRepository.instance.markMessagesAsRead(chatId);

      // Update local state optimistically
      final chatIndex = _chats.indexWhere((c) => c.chat.id == chatId);
      if (chatIndex != -1) {
        final chat = _chats[chatIndex];
        final updatedChat = chat.copyWith(unreadCount: 0);
        _chats[chatIndex] = updatedChat;
        
        // Recalculate total unread count
        _totalUnreadCount = _chats.fold(0, (sum, c) => sum + c.unreadCount);
      }

      stopwatch.stop();
      if (kDebugMode) {
        debugPrint('ChatListState.markChatAsRead took ${stopwatch.elapsedMilliseconds}ms');
      }

      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to mark chat as read: $e');
      }
      // Reload to sync with server
      loadChats();
    }
  }

  /// Refresh total unread count without reloading full list
  Future<void> refreshUnreadCount() async {
    try {
      _totalUnreadCount = await ChatRepository.instance.getTotalUnreadCount();
      notifyListeners();
    } catch (e) {
      // Ignore errors
    }
  }

  /// Optimistically update last message for a chat (for new messages sent)
  void updateChatLastMessageOptimistic(String chatId, dynamic message) {
    final chatIndex = _chats.indexWhere((c) => c.chat.id == chatId);
    if (chatIndex != -1) {
      final chat = _chats[chatIndex];
      
      // Convert message to domain Message
      domain.Message? lastMessage;
      if (message is domain.Message) {
        lastMessage = message;
      } else if (message is legacy.Message) {
        lastMessage = MessageLegacyAdapter.toDomain(message);
      } else {
        return; // Unknown message type
      }
      
      final updatedChat = chat.copyWith(
        lastMessage: lastMessage,
        lastMessageAt: lastMessage.createdAt,
      );
      
      _chats[chatIndex] = updatedChat;
      
      // Move updated chat to top (most recent first)
      _chats.sort((a, b) {
        // Prioritize unread chats
        if (a.unreadCount > 0 && b.unreadCount == 0) return -1;
        if (a.unreadCount == 0 && b.unreadCount > 0) return 1;
        final aTime = a.lastMessageAt ?? a.chat.createdAt;
        final bTime = b.lastMessageAt ?? b.chat.createdAt;
        return bTime.compareTo(aTime);
      });
      
      notifyListeners();
    }
  }

  /// Refresh last message for a specific chat from server
  Future<void> refreshChatLastMessage(String chatId) async {
    try {
      final chats = await ChatRepository.instance.getChatsWithUnreadCounts();
      final updatedChat = chats.where((c) => c.chat.id == chatId).firstOrNull;
      if (updatedChat != null) {
        final chatIndex = _chats.indexWhere((c) => c.chat.id == chatId);
        if (chatIndex != -1) {
          _chats[chatIndex] = updatedChat;
          // Re-sort
          _chats.sort((a, b) {
            // Prioritize unread chats
            if (a.unreadCount > 0 && b.unreadCount == 0) return -1;
            if (a.unreadCount == 0 && b.unreadCount > 0) return 1;
            final aTime = a.lastMessageAt ?? a.chat.createdAt;
            final bTime = b.lastMessageAt ?? b.chat.createdAt;
            return bTime.compareTo(aTime);
          });
          notifyListeners();
        }
      }
    } catch (e) {
      // Ignore errors
    }
  }

  /// Load chats only if not already loaded (cache)
  Future<void> loadChatsIfNeeded() async {
    // If we already have chats and they're not stale, don't reload
    if (_chats.isNotEmpty && !_isLoading) {
      return;
    }
    await loadChats();
  }
}

