import 'package:flutter/material.dart';
import 'edit_profile_screen.dart';
import 'my_posts_screen.dart';
import 'my_ads_screen.dart';
import 'activity_stats_screen.dart';
import 'bookmarks_screen.dart';
import 'settings_screen.dart';
import '../wallet/wallet_screen.dart';
import '../chat/conversations_list_screen.dart';
import '../notifications/notifications_screen.dart';
import '../notifications/notification_repository.dart';
import '../auth/auth_state.dart';
import '../auth/login_screen.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthState.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Not authenticated')),
      );
    }

    final unreadCount = NotificationRepository.instance.getUnreadCount(user.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
        children: [
          _ActionTile(
            icon: Icons.edit,
            title: 'Edit profile',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const EditProfileScreen(),
                ),
              );
            },
          ),
          _ActionTile(
            icon: Icons.article,
            title: 'My posts',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MyPostsScreen(),
                ),
              );
            },
          ),
                 _ActionTile(
                   icon: Icons.sell,
                   title: 'My ads',
                   onTap: () {
                     Navigator.push(
                       context,
                       MaterialPageRoute(
                         builder: (_) => const MyAdsScreen(),
                       ),
                     );
                   },
                 ),
                 _ActionTile(
                   icon: Icons.bar_chart,
                   title: 'Activity Statistics',
                   onTap: () {
                     Navigator.push(
                       context,
                       MaterialPageRoute(
                         builder: (_) => const ActivityStatsScreen(),
                       ),
                     );
                   },
                 ),
                 _ActionTile(
                   icon: Icons.account_balance_wallet,
                   title: 'Wallet',
                   onTap: () {
                     Navigator.push(
                       context,
                       MaterialPageRoute(
                         builder: (context) => const WalletScreen(),
                       ),
                     );
                   },
                 ),
          _ActionTile(
            icon: Icons.message,
            title: 'Messages',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ConversationsListScreen(),
                ),
              );
            },
          ),
          _ActionTile(
            icon: Icons.bookmark,
            title: 'Saved',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const BookmarksScreen(),
                ),
              );
            },
          ),
          _ActionTile(
            icon: Icons.notifications,
            title: 'Notifications',
            badge: unreadCount > 0 ? unreadCount : null,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotificationsScreen(),
                ),
              );
            },
          ),
          const Divider(height: AppSpacing.xxl),
          _ActionTile(
            icon: Icons.settings,
            title: 'Settings',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SettingsScreen(),
                ),
              );
            },
          ),
          _ActionTile(
            icon: Icons.logout,
            title: 'Logout',
            onTap: () {
              // Logout immediately - clears state and notifies listeners
              AuthState.instance.logout();
              
              // Close menu screen first
              Navigator.of(context).pop();
              
              // Clear all navigation and navigate to login screen immediately
              Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => const LoginScreen(),
                ),
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final int? badge;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Stack(
        children: [
          Icon(
            icon,
            color: AppColors.textPrimary,
          ),
          if (badge != null && badge! > 0)
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(
                  minWidth: 12,
                  minHeight: 12,
                ),
              ),
            ),
        ],
      ),
      title: Text(
        title,
        style: AppTextStyles.body(context),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: AppColors.textSecondary,
      ),
      onTap: onTap,
    );
  }
}

