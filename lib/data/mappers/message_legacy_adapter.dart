import '../../features/chat/message_model.dart' as legacy;
import '../../domain/entities/message.dart' as domain;

/// Adapter to convert between legacy Message model and domain Message entity
class MessageLegacyAdapter {
  /// Convert domain Message to legacy Message
  static legacy.Message toLegacy(domain.Message domainMessage, String receiverId) {
    return legacy.Message(
      id: domainMessage.id,
      chatId: domainMessage.chatId,
      senderId: domainMessage.senderId,
      receiverId: receiverId,
      text: domainMessage.content ?? '',
      createdAt: domainMessage.createdAt,
      imageUrl: domainMessage.attachmentUrl,
      status: legacy.MessageStatus.sent, // Default status
    );
  }

  /// Convert legacy Message to domain Message
  static domain.Message toDomain(legacy.Message legacyMessage) {
    return domain.Message(
      id: legacyMessage.id,
      chatId: legacyMessage.chatId,
      senderId: legacyMessage.senderId,
      content: legacyMessage.text,
      attachmentUrl: legacyMessage.imageUrl,
      createdAt: legacyMessage.createdAt,
    );
  }

  /// Convert list of domain Messages to legacy Messages
  static List<legacy.Message> toLegacyList(
    List<domain.Message> domainMessages,
    String receiverId,
  ) {
    return domainMessages.map((m) => toLegacy(m, receiverId)).toList();
  }

  /// Convert list of legacy Messages to domain Messages
  static List<domain.Message> toDomainList(List<legacy.Message> legacyMessages) {
    return legacyMessages.map(toDomain).toList();
  }
}

