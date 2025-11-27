enum NotificationType {
  postLike,
  postComment,
  commentReply,
  newFollower,
  chatMessage,
  system,
}

class Notification {
  final String id;
  final String userId;
  final NotificationType type;
  final String? actorId;
  final String? postId;
  final String? commentId;
  final String? chatId;
  final String? messageId;
  final String? title;
  final String? body;
  final bool isRead;
  final DateTime createdAt;

  const Notification({
    required this.id,
    required this.userId,
    required this.type,
    this.actorId,
    this.postId,
    this.commentId,
    this.chatId,
    this.messageId,
    this.title,
    this.body,
    this.isRead = false,
    required this.createdAt,
  });

  Notification copyWith({
    String? id,
    String? userId,
    NotificationType? type,
    String? actorId,
    String? postId,
    String? commentId,
    String? chatId,
    String? messageId,
    String? title,
    String? body,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return Notification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      actorId: actorId ?? this.actorId,
      postId: postId ?? this.postId,
      commentId: commentId ?? this.commentId,
      chatId: chatId ?? this.chatId,
      messageId: messageId ?? this.messageId,
      title: title ?? this.title,
      body: body ?? this.body,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

