import 'package:flutter/material.dart';
import '../auth/auth_state.dart';
import '../profile/public_profile_screen.dart';
import '../feed/post_detail_screen.dart';
import '../feed/post_repository.dart';
import 'notification_repository.dart';
import 'notification_model.dart';
import 'notification_settings_screen.dart';
import '../../common/repositories/user_repository.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/user_avatar.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _groupNotifications = true;

  @override
  void initState() {
    super.initState();
    final currentUser = AuthState.instance.currentUser;
    if (currentUser != null) {
      NotificationRepository.instance.markAllAsRead(currentUser.id);
    }
    _loadGroupingPreference();
  }

  Future<void> _loadGroupingPreference() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _groupNotifications = prefs.getBool('notif_group') ?? true;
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

    final notifications = NotificationRepository.instance.getNotifications(currentUser.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotificationSettingsScreen(),
                ),
              ).then((_) {
                _loadGroupingPreference();
                setState(() {});
              });
            },
          ),
          if (notifications.isNotEmpty)
            TextButton(
              onPressed: () {
                NotificationRepository.instance.markAllAsRead(currentUser.id);
                setState(() {});
              },
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? Center(
              child: Text(
                'No notifications yet',
                style: AppTextStyles.bodyMuted(context),
              ),
            )
          : RefreshIndicator(
              onRefresh: () async {
                setState(() {});
                await Future.delayed(const Duration(milliseconds: 300));
              },
              child: _groupNotifications
                  ? _buildGroupedList(currentUser.id)
                  : _buildRegularList(notifications),
            ),
    );
  }

  Widget _buildGroupedList(String userId) {
    final groups = NotificationRepository.instance.getGroupedNotifications(userId);
    
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
      itemCount: groups.length,
      itemBuilder: (context, index) {
        final group = groups[index];
        final firstNotification = group.notifications.first;
        final relatedUser = firstNotification.relatedUserId != null
            ? UserRepository.instance.getById(firstNotification.relatedUserId!)
            : null;

        final count = group.notifications.length;
        final message = count == 1
            ? firstNotification.message
            : '$count ${_getGroupMessage(group.type)}';

        return ListTile(
          leading: UserAvatar(
            avatarUrl: relatedUser?.avatarUrl,
            radius: 20,
          ),
          title: Text(
            message,
            style: AppTextStyles.body(context).copyWith(
              fontWeight: group.notifications.any((n) => !n.isRead) ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          subtitle: Text(
            _formatTime(firstNotification.createdAt),
            style: AppTextStyles.bodyMuted(context),
          ),
          trailing: group.notifications.any((n) => !n.isRead)
              ? Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                  ),
                )
              : null,
          onTap: () {
            for (final notification in group.notifications) {
              NotificationRepository.instance.markAsRead(notification.id);
            }
            setState(() {});

            if (firstNotification.relatedPostId != null) {
              final post = PostRepository.instance.getPost(firstNotification.relatedPostId!);
              if (post != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PostDetailScreen(post: post),
                  ),
                );
              }
            } else if (firstNotification.relatedUserId != null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PublicProfileScreen(userId: firstNotification.relatedUserId!),
                ),
              );
            }
          },
        );
      },
    );
  }

  Widget _buildRegularList(List notifications) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
      itemCount: notifications.length,
      itemBuilder: (context, index) {
        final notification = notifications[index];
        final relatedUser = notification.relatedUserId != null
            ? UserRepository.instance.getById(notification.relatedUserId!)
            : null;

        return ListTile(
          leading: UserAvatar(
            avatarUrl: relatedUser?.avatarUrl,
            radius: 20,
          ),
          title: Text(
            notification.message,
            style: AppTextStyles.body(context).copyWith(
              fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
            ),
          ),
          subtitle: Text(
            _formatTime(notification.createdAt),
            style: AppTextStyles.bodyMuted(context),
          ),
          trailing: notification.isRead
              ? null
              : Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                  ),
                ),
          onTap: () {
            NotificationRepository.instance.markAsRead(notification.id);
            setState(() {});

            if (notification.relatedPostId != null) {
              final post = PostRepository.instance.getPost(notification.relatedPostId!);
              if (post != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PostDetailScreen(post: post),
                  ),
                );
              }
            } else if (notification.relatedUserId != null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PublicProfileScreen(userId: notification.relatedUserId!),
                ),
              );
            }
          },
        );
      },
    );
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else {
      return '${diff.inDays}d ago';
    }
  }

  String _getGroupMessage(NotificationType type) {
    switch (type) {
      case NotificationType.like:
        return 'likes on your post';
      case NotificationType.comment:
        return 'comments on your post';
      case NotificationType.follow:
        return 'new followers';
    }
  }
}

