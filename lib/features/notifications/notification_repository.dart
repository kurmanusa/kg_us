import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_model.dart';
import '../../common/repositories/user_repository.dart';
import '../../domain/entities/notification.dart' as domainEntity;
import '../../data/datasources/remote/supabase_notification_data_source.dart';
import '../../data/repositories/notification_repository_impl.dart';
import '../../data/mappers/notification_legacy_adapter.dart';

class NotificationGroup {
  final NotificationType type;
  final List<Notification> notifications;
  final DateTime createdAt;

  NotificationGroup({
    required this.type,
    required this.notifications,
    required this.createdAt,
  });
}

class NotificationRepository {
  NotificationRepository._internal() {
    try {
      final client = Supabase.instance.client;
      final dataSource = SupabaseNotificationDataSource(client);
      _impl = NotificationRepositoryImpl(dataSource);
    } catch (e) {
      // Fallback to mock if Supabase not initialized
      _impl = null;
    }
  }

  static final NotificationRepository instance = NotificationRepository._internal();

  NotificationRepositoryImpl? _impl;
  final List<Notification> _notifications = [];

  /// Get notifications (synchronous - returns mock data if Supabase not available)
  List<Notification> getNotifications(String userId) {
    if (_impl != null) {
      // Force async usage - return empty list
      return [];
    }
    return _notifications
        .where((n) => n.userId == userId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Get notifications asynchronously (use this when Supabase is available)
  Future<List<Notification>> getNotificationsAsync(String userId) async {
    if (_impl != null) {
      final domainNotifications = await _impl!.getNotifications(userId);
      return NotificationLegacyAdapter.toLegacyList(domainNotifications);
    }
    return getNotifications(userId);
  }

  List<NotificationGroup> getGroupedNotifications(String userId) {
    final notifications = getNotifications(userId);
    final Map<String, List<Notification>> grouped = {};

    for (final notification in notifications) {
      final key = '${notification.type}_${notification.relatedPostId ?? notification.relatedUserId ?? ''}';
      if (!grouped.containsKey(key)) {
        grouped[key] = [];
      }
      grouped[key]!.add(notification);
    }

    return grouped.entries.map((entry) {
      final groupNotifications = entry.value;
      groupNotifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return NotificationGroup(
        type: groupNotifications.first.type,
        notifications: groupNotifications,
        createdAt: groupNotifications.first.createdAt,
      );
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Get unread count (synchronous - returns mock data)
  int getUnreadCount(String userId) {
    if (_impl != null) {
      // Force async usage - return 0
      return 0;
    }
    return _notifications
        .where((n) => n.userId == userId && !n.isRead)
        .length;
  }

  /// Get unread count asynchronously
  Future<int> getUnreadCountAsync(String userId) async {
    if (_impl != null) {
      return _impl!.getUnreadCount(userId);
    }
    return getUnreadCount(userId);
  }

  void addNotification(Notification notification) {
    _notifications.insert(0, notification);
  }

  /// Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    if (_impl != null) {
      await _impl!.markAsRead(notificationId);
      return;
    }
    // Mock implementation
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
    }
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead(String userId) async {
    if (_impl != null) {
      await _impl!.markAllAsRead(userId);
      return;
    }
    // Mock implementation
    for (int i = 0; i < _notifications.length; i++) {
      if (_notifications[i].userId == userId && !_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    }
  }

  Future<void> notifyFollow(String followerId, String followingId) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('notif_follow') == false) return;

    final follower = await UserRepository.instance.getByIdAsync(followerId);
    if (follower == null) return;

    if (_impl != null) {
      await _impl!.createNotification(
        userId: followingId,
        type: domainEntity.NotificationType.newFollower,
        actorId: followerId,
        body: '${follower.name} started following you',
      );
      _playSoundIfEnabled();
      return;
    }

    // Mock implementation
    final notification = Notification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: NotificationType.follow,
      userId: followingId,
      relatedUserId: followerId,
      message: '${follower.name} started following you',
      createdAt: DateTime.now(),
    );

    addNotification(notification);
    _playSoundIfEnabled();
  }

  Future<void> _playSoundIfEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('notif_sound') == true) {
      // Sound notification would be implemented here
    }
  }

  Future<void> notifyLike(String postId, String postAuthorId, String likerId) async {
    if (postAuthorId == likerId) return;

    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('notif_like') == false) return;

    final liker = await UserRepository.instance.getByIdAsync(likerId);
    if (liker == null) return;

    if (_impl != null) {
      await _impl!.createNotification(
        userId: postAuthorId,
        type: domainEntity.NotificationType.postLike,
        actorId: likerId,
        postId: postId,
        body: '${liker.name} liked your post',
      );
      _playSoundIfEnabled();
      return;
    }

    // Mock implementation
    final notification = Notification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: NotificationType.like,
      userId: postAuthorId,
      relatedUserId: likerId,
      relatedPostId: postId,
      message: '${liker.name} liked your post',
      createdAt: DateTime.now(),
    );

    addNotification(notification);
    _playSoundIfEnabled();
  }

  Future<void> notifyComment(String postId, String postAuthorId, String commenterId) async {
    if (postAuthorId == commenterId) return;

    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('notif_comment') == false) return;

    final commenter = await UserRepository.instance.getByIdAsync(commenterId);
    if (commenter == null) return;

    if (_impl != null) {
      await _impl!.createNotification(
        userId: postAuthorId,
        type: domainEntity.NotificationType.postComment,
        actorId: commenterId,
        postId: postId,
        body: '${commenter.name} commented on your post',
      );
      _playSoundIfEnabled();
      return;
    }

    // Mock implementation
    final notification = Notification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: NotificationType.comment,
      userId: postAuthorId,
      relatedUserId: commenterId,
      relatedPostId: postId,
      message: '${commenter.name} commented on your post',
      createdAt: DateTime.now(),
    );

    addNotification(notification);
    _playSoundIfEnabled();
  }
}

