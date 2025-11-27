import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../../common/models/user_model.dart';
import '../auth/auth_state.dart';
import 'message_model.dart';
import 'chat_repository.dart';
import 'chat_list_state.dart';
import 'chat_messages_cache.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/cached_image.dart';

class ChatScreen extends StatefulWidget {
  final String chatId;
  final User otherUser;
  final VoidCallback? onMessagesRead;

  const ChatScreen({
    super.key,
    required this.chatId,
    required this.otherUser,
    this.onMessagesRead,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  List<Message> _messages = [];
  bool _messagesLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }
  
  Future<void> _loadMessages({bool forceRefresh = false}) async {
    final currentUser = AuthState.instance.currentUser;
    if (currentUser == null) return;
    
    // Try to load from cache first (instant display)
    if (!forceRefresh) {
      final cachedMessages = ChatMessagesCache.instance.getCachedMessages(widget.chatId);
      if (cachedMessages != null && cachedMessages.isNotEmpty) {
        if (mounted) {
          setState(() {
            _messages = cachedMessages;
            _messagesLoading = false;
          });
          
          // Scroll to bottom immediately
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_scrollController.hasClients) {
              _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
            }
          });
        }
        
        // Mark messages as read in background
        ChatRepository.instance.markMessagesAsRead(widget.chatId).then((_) {
          ChatListState.instance.markChatAsRead(widget.chatId);
          widget.onMessagesRead?.call();
        }).catchError((e) {
          debugPrint('Failed to mark messages as read: $e');
        });
        
        // Refresh from server in background (update cache)
        _refreshMessagesFromServer(currentUser.id);
        return;
      }
    }
    
    // No cache or force refresh - load from server
    setState(() {
      _messagesLoading = true;
    });
    
    try {
      final stopwatch = Stopwatch()..start();
      final messages = await ChatRepository.instance.getMessagesAsync(
        widget.chatId,
        currentUserId: currentUser.id,
      );
      stopwatch.stop();
      
      if (kDebugMode) {
        debugPrint('Loaded ${messages.length} messages in ${stopwatch.elapsedMilliseconds}ms');
      }
      
      // Cache messages
      ChatMessagesCache.instance.cacheMessages(widget.chatId, messages);
      
      if (mounted) {
        setState(() {
          _messages = messages;
          _messagesLoading = false;
        });
        
        // Scroll to bottom after loading
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      }
      
      // Mark messages as read in background (don't block UI)
      ChatRepository.instance.markMessagesAsRead(widget.chatId).then((_) {
        ChatListState.instance.markChatAsRead(widget.chatId);
        widget.onMessagesRead?.call();
      }).catchError((e) {
        debugPrint('Failed to mark messages as read: $e');
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _messagesLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load messages: $e')),
        );
      }
    }
  }
  
  /// Refresh messages from server in background (for cache updates)
  Future<void> _refreshMessagesFromServer(String currentUserId) async {
    try {
      final messages = await ChatRepository.instance.getMessagesAsync(
        widget.chatId,
        currentUserId: currentUserId,
      );
      
      // Update cache
      ChatMessagesCache.instance.cacheMessages(widget.chatId, messages);
      
      // Update UI if still mounted and no new messages were added optimistically
      if (mounted && _messages.length <= messages.length) {
        setState(() {
          _messages = messages;
        });
      }
    } catch (e) {
      // Silently fail - cached messages are still displayed
      if (kDebugMode) {
        debugPrint('Failed to refresh messages: $e');
      }
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage({String? imageUrl}) async {
    final text = _messageController.text.trim();
    if (text.isEmpty && imageUrl == null) return;

    final currentUser = AuthState.instance.currentUser;
    if (currentUser == null) return;

    final now = DateTime.now();
    final tempId = 'temp_${now.millisecondsSinceEpoch}';
    final optimisticMessage = Message(
      id: tempId,
      chatId: widget.chatId,
      senderId: currentUser.id,
      receiverId: widget.otherUser.id,
      text: text,
      createdAt: now,
      imageUrl: imageUrl,
      status: MessageStatus.sending,
    );

    // Optimistic update - add message immediately to UI and cache
    setState(() {
      _messages.add(optimisticMessage);
      _messageController.clear();
    });
    
    // Update cache optimistically
    ChatMessagesCache.instance.addMessage(widget.chatId, optimisticMessage);
    
    // Scroll to bottom immediately
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });

    // Update chat list state optimistically (add message to last message)
    ChatListState.instance.updateChatLastMessageOptimistic(widget.chatId, optimisticMessage);

    // Send to backend in background (non-blocking)
    ChatRepository.instance.addMessage(widget.chatId, optimisticMessage).then((_) {
      // Update message status to sent (don't reload all messages)
      final sentMessage = optimisticMessage.copyWith(status: MessageStatus.sent);
      if (mounted) {
        final index = _messages.indexWhere((m) => m.id == tempId);
        if (index != -1) {
          setState(() {
            _messages[index] = sentMessage;
          });
        }
      }
      // Update cache
      ChatMessagesCache.instance.updateMessage(widget.chatId, sentMessage);
      
      // Refresh chat list last message from server in background
      ChatListState.instance.refreshChatLastMessage(widget.chatId);
      // Chat list is already updated optimistically, no need to refresh
    }).catchError((e) {
      // Remove optimistic message on error
      if (mounted) {
        setState(() {
          _messages.removeWhere((m) => m.id == tempId);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send message: $e')),
        );
      }
      // Rollback chat list update by refreshing from server
      ChatListState.instance.refreshChatLastMessage(widget.chatId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = AuthState.instance.currentUser;
    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text('Not authenticated')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.otherUser.name),
      ),
      body: Column(
        children: [
          Expanded(
            child: _messagesLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    reverse: false,
                    controller: _scrollController,
                    padding: const EdgeInsets.all(AppSpacing.large),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                final message = _messages[index];
                final isMe = message.senderId == currentUser.id;

                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.medium),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.medium,
                      vertical: AppSpacing.small,
                    ),
                    decoration: BoxDecoration(
                      color: isMe ? AppColors.accent : AppColors.borderSubtle,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.75,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (message.imageUrl != null) ...[
                          CachedImage(
                            imageUrl: message.imageUrl!,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          const SizedBox(height: AppSpacing.small),
                        ],
                        if (message.text.isNotEmpty)
                          Text(
                            message.text,
                            style: AppTextStyles.body(context).copyWith(
                              color: isMe ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                        if (isMe) ...[
                          const SizedBox(height: 4),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _formatTime(message.createdAt),
                                style: AppTextStyles.caption(context).copyWith(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                _getStatusIcon(message.status),
                                size: 12,
                                color: Colors.white70,
                              ),
                            ],
                          ),
                        ] else ...[
                          const SizedBox(height: 4),
                          Text(
                            _formatTime(message.createdAt),
                            style: AppTextStyles.caption(context).copyWith(
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: EdgeInsets.only(
              left: AppSpacing.large,
              right: AppSpacing.large,
              top: AppSpacing.medium,
              bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.medium,
            ),
            decoration: BoxDecoration(
              color: AppColors.appBackgroundLight,
              border: Border(
                top: BorderSide(
                  color: AppColors.borderSubtle,
                  width: 0.5,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _sendMessage(),
                    style: AppTextStyles.body(context),
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      hintStyle: AppTextStyles.body(context).copyWith(
                        color: AppColors.textSecondary,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.medium),
                IconButton(
                  onPressed: _sendMessage,
                  icon: const Icon(Icons.send),
                  color: AppColors.accent,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getStatusIcon(MessageStatus status) {
    switch (status) {
      case MessageStatus.sending:
        return Icons.access_time;
      case MessageStatus.sent:
        return Icons.check;
      case MessageStatus.delivered:
        return Icons.done_all;
      case MessageStatus.read:
        return Icons.done_all;
    }
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h';
    } else {
      return '${diff.inDays}d';
    }
  }
}

