class Message {
  final String id;
  final String chatId;
  final String senderId;
  final String? content;
  final String? attachmentUrl;
  final DateTime createdAt;
  final DateTime? editedAt;
  final DateTime? deletedAt;

  const Message({
    required this.id,
    required this.chatId,
    required this.senderId,
    this.content,
    this.attachmentUrl,
    required this.createdAt,
    this.editedAt,
    this.deletedAt,
  });

  Message copyWith({
    String? id,
    String? chatId,
    String? senderId,
    String? content,
    String? attachmentUrl,
    DateTime? createdAt,
    DateTime? editedAt,
    DateTime? deletedAt,
  }) {
    return Message(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      senderId: senderId ?? this.senderId,
      content: content ?? this.content,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
      createdAt: createdAt ?? this.createdAt,
      editedAt: editedAt ?? this.editedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}
