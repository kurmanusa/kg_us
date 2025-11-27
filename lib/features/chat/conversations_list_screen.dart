import 'package:flutter/material.dart';
import '../../common/models/user_model.dart';
import '../../common/repositories/user_repository.dart';
import '../auth/auth_state.dart';
import '../../domain/entities/chat_with_unread.dart';
import 'chat_list_state.dart';
import 'chat_screen.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/user_avatar.dart';

class ConversationsListScreen extends StatefulWidget {
  final VoidCallback? onMessagesUpdated;
  final GlobalKey? refreshKey;
  final VoidCallback? onMessagesRead;
  
  const ConversationsListScreen({
    super.key, 
    this.onMessagesUpdated,
    this.refreshKey,
    this.onMessagesRead,
  });

  @override
  State<ConversationsListScreen> createState() => _ConversationsListScreenState();
  
  static void refresh(GlobalKey? key) {
    final state = key?.currentState;
    if (state is _ConversationsListScreenState) {
      state.refresh();
    }
  }
}

class _ConversationsListScreenState extends State<ConversationsListScreen> {
  late ChatListState _chatListState;

  @override
  void initState() {
    super.initState();
    _chatListState = ChatListState.instance;
    _chatListState.addListener(_onChatListStateChanged);
    // Load only if not already cached (optimization)
    _chatListState.loadChatsIfNeeded();
  }

  @override
  void dispose() {
    _chatListState.removeListener(_onChatListStateChanged);
    super.dispose();
  }

  void _onChatListStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  // Public method to refresh conversations (called from outside)
  void refresh() {
    // Only refresh if needed (use cache)
    _chatListState.loadChatsIfNeeded();
  }



  Future<void> _handleChatTap(ChatWithUnread chatWithUnread) async {
    final currentUser = AuthState.instance.currentUser;
    if (currentUser == null) return;

    // Get other user info
    User? otherUser;
    if (chatWithUnread.otherUserId != null) {
      otherUser = await UserRepository.instance.getByIdAsync(chatWithUnread.otherUserId!);
    }
    
    if (otherUser == null && !chatWithUnread.chat.isGroup) {
      // Try to load other user from repository
      if (chatWithUnread.otherUserId != null) {
        otherUser = await UserRepository.instance.getByIdAsync(chatWithUnread.otherUserId!);
      }
      
      if (otherUser == null) {
        // Create a placeholder user for group chats or fallback
        if (chatWithUnread.chat.isGroup) {
          otherUser = User(
            id: chatWithUnread.chat.id,
            name: chatWithUnread.chat.title ?? 'Group Chat',
            email: '',
            state: '',
            avatarUrl: '',
          );
        } else {
          return; // Can't open direct chat without other user
        }
      }
    }

    final finalOtherUser = otherUser!;

    // Navigate to chat screen
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          chatId: chatWithUnread.chat.id,
          otherUser: finalOtherUser,
          onMessagesRead: () {
            // Mark chat as read and refresh
            _chatListState.markChatAsRead(chatWithUnread.chat.id);
            widget.onMessagesRead?.call();
          },
        ),
      ),
    );

    // Only refresh unread count on return (list is already updated optimistically)
    _chatListState.refreshUnreadCount();
    widget.onMessagesUpdated?.call();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = AuthState.instance.currentUser;

    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text('Not authenticated')),
      );
    }

    final chats = _chatListState.chats;
    final isLoading = _chatListState.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : chats.isEmpty
              ? Center(
                  child: Text(
                    'No conversations yet',
                    style: AppTextStyles.body(context).copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    // Force refresh on pull-to-refresh
                    await _chatListState.loadChats(force: true);
                    widget.onMessagesUpdated?.call();
                  },
                  child: ListView.builder(
                    itemCount: chats.length,
                    itemBuilder: (context, index) {
                      final chatWithUnread = chats[index];
                      final hasUnread = chatWithUnread.unreadCount > 0;
                      final displayName = chatWithUnread.chat.isGroup
                          ? (chatWithUnread.chat.title ?? 'Group Chat')
                          : (chatWithUnread.otherUserName ?? 'Unknown');
                      final displayAvatar = chatWithUnread.chat.isGroup
                          ? null
                          : chatWithUnread.otherUserAvatarUrl;
                      final lastMessageText = chatWithUnread.lastMessage?.content;

                      return ListTile(
                        leading: UserAvatar(
                          avatarUrl: displayAvatar,
                          radius: 20,
                        ),
                        title: Text(
                          displayName,
                          style: AppTextStyles.body(context).copyWith(
                            fontWeight: hasUnread ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        subtitle: lastMessageText != null
                            ? Text(
                                lastMessageText,
                                style: AppTextStyles.bodyMuted(context).copyWith(
                                  color: hasUnread 
                                      ? AppColors.textPrimary 
                                      : AppColors.textSecondary,
                                  fontWeight: hasUnread ? FontWeight.w500 : FontWeight.normal,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              )
                            : null,
                        trailing: hasUnread
                            ? Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  chatWithUnread.unreadCount > 99
                                      ? '99+'
                                      : chatWithUnread.unreadCount.toString(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              )
                            : null,
                        onTap: () => _handleChatTap(chatWithUnread),
                      );
                    },
                  ),
                ),
    );
  }
}
