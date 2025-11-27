import '../../features/notifications/notification_model.dart' as legacy;
import '../../domain/entities/notification.dart' as domain;

/// Adapter to convert between legacy Notification model and domain Notification entity
class NotificationLegacyAdapter {
  /// Convert domain Notification to legacy Notification
  static legacy.Notification toLegacy(domain.Notification domainNotification) {
    return legacy.Notification(
      id: domainNotification.id,
      type: _mapNotificationType(domainNotification.type),
      userId: domainNotification.userId,
      relatedUserId: domainNotification.actorId,
      relatedPostId: domainNotification.postId,
      message: domainNotification.body ?? domainNotification.title ?? '',
      createdAt: domainNotification.createdAt,
      isRead: domainNotification.isRead,
    );
  }

  /// Convert legacy Notification to domain Notification
  static domain.Notification toDomain(legacy.Notification legacyNotification) {
    return domain.Notification(
      id: legacyNotification.id,
      userId: legacyNotification.userId,
      type: _mapDomainNotificationType(legacyNotification.type),
      actorId: legacyNotification.relatedUserId,
      postId: legacyNotification.relatedPostId,
      body: legacyNotification.message,
      createdAt: legacyNotification.createdAt,
      isRead: legacyNotification.isRead,
    );
  }

  /// Convert list of domain Notifications to legacy Notifications
  static List<legacy.Notification> toLegacyList(
    List<domain.Notification> domainNotifications,
  ) {
    return domainNotifications.map(toLegacy).toList();
  }

  /// Convert list of legacy Notifications to domain Notifications
  static List<domain.Notification> toDomainList(
    List<legacy.Notification> legacyNotifications,
  ) {
    return legacyNotifications.map(toDomain).toList();
  }

  static legacy.NotificationType _mapNotificationType(domain.NotificationType type) {
    switch (type) {
      case domain.NotificationType.postLike:
        return legacy.NotificationType.like;
      case domain.NotificationType.postComment:
      case domain.NotificationType.commentReply:
        return legacy.NotificationType.comment;
      case domain.NotificationType.newFollower:
        return legacy.NotificationType.follow;
      case domain.NotificationType.chatMessage:
      case domain.NotificationType.system:
        return legacy.NotificationType.follow; // Fallback
    }
  }

  static domain.NotificationType _mapDomainNotificationType(legacy.NotificationType type) {
    switch (type) {
      case legacy.NotificationType.like:
        return domain.NotificationType.postLike;
      case legacy.NotificationType.comment:
        return domain.NotificationType.postComment;
      case legacy.NotificationType.follow:
        return domain.NotificationType.newFollower;
    }
  }
}

