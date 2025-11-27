import '../../domain/entities/chat.dart';
import '../../domain/entities/message.dart';
import '../../domain/entities/chat_with_unread.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/remote/supabase_chat_data_source.dart';
import '../../../features/auth/auth_state.dart';

class ChatRepositoryImpl implements ChatRepository {
  final SupabaseChatDataSource _dataSource;

  ChatRepositoryImpl(this._dataSource);

  @override
  Future<List<Chat>> getChats() async {
    return _dataSource.getChats();
  }

  @override
  Future<Chat> getOrCreateDirectChat(String otherUserId) async {
    return _dataSource.getOrCreateDirectChat(otherUserId);
  }

  @override
  Future<List<Message>> getMessages(
    String chatId, {
    int limit = 50,
    int offset = 0,
  }) async {
    return _dataSource.getMessages(chatId, limit: limit, offset: offset);
  }

  @override
  Future<Message> sendMessage({
    required String chatId,
    String? content,
    String? attachmentUrl,
  }) async {
    return _dataSource.sendMessage(
      chatId: chatId,
      content: content,
      attachmentUrl: attachmentUrl,
    );
  }

  @override
  Future<void> markMessagesAsRead(String chatId) async {
    return _dataSource.markMessagesAsRead(chatId);
  }

  @override
  Future<int> getUnreadMessageCount(String userId) async {
    return _dataSource.getUnreadMessageCount(userId);
  }

  @override
  Future<List<ChatWithUnread>> getChatsWithUnreadCounts() async {
    final currentUser = AuthState.instance.currentUser;
    if (currentUser == null) {
      throw Exception('User not authenticated');
    }
    return _dataSource.getChatsWithUnreadCounts(currentUser.id);
  }

  @override
  Future<int> getTotalUnreadCount() async {
    final currentUser = AuthState.instance.currentUser;
    if (currentUser == null) {
      return 0;
    }
    return _dataSource.getTotalUnreadCount(currentUser.id);
  }
}
