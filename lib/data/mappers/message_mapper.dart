import '../../domain/entities/message.dart';

class MessageMapper {
  /// Map a Supabase row to Message entity
  static Message fromRow(Map<String, dynamic> row) {
    return Message(
      id: row['id'] as String,
      chatId: row['chat_id'] as String,
      senderId: row['sender_id'] as String,
      content: row['content'] as String?,
      attachmentUrl: row['attachment_url'] as String?,
      createdAt: DateTime.parse(row['created_at'] as String),
      editedAt: row['edited_at'] != null
          ? DateTime.parse(row['edited_at'] as String)
          : null,
      deletedAt: row['deleted_at'] != null
          ? DateTime.parse(row['deleted_at'] as String)
          : null,
    );
  }

  /// Map Message entity to Supabase insert/update format
  static Map<String, dynamic> toRow(Message message) {
    return {
      'id': message.id,
      'chat_id': message.chatId,
      'sender_id': message.senderId,
      'content': message.content,
      'attachment_url': message.attachmentUrl,
      'created_at': message.createdAt.toIso8601String(),
      'edited_at': message.editedAt?.toIso8601String(),
      'deleted_at': message.deletedAt?.toIso8601String(),
    };
  }
}
