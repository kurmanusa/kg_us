import 'package:flutter/material.dart';
import '../../common/repositories/user_repository.dart';
import '../../common/repositories/follow_repository.dart';
import 'public_profile_screen.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/user_avatar.dart';

class FollowersScreen extends StatelessWidget {
  final String userId;

  const FollowersScreen({
    super.key,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    final followRepo = FollowRepository.instance;
    final followers = followRepo.getFollowers(userId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Followers'),
      ),
      body: followers.isEmpty
          ? Center(
              child: Text(
                'No followers yet',
                style: AppTextStyles.bodyMuted(context),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
              itemCount: followers.length,
              itemBuilder: (context, index) {
                final followerId = followers[index];
                final user = UserRepository.instance.getById(followerId);
                
                if (user == null) {
                  return const SizedBox.shrink();
                }

                return ListTile(
                  leading: UserAvatar(
                    avatarUrl: user.avatarUrl,
                    radius: 20,
                  ),
                  title: Text(
                    user.name,
                    style: AppTextStyles.body(context),
                  ),
                  subtitle: Text(
                    user.state,
                    style: AppTextStyles.bodyMuted(context),
                  ),
                  trailing: Icon(
                    Icons.chevron_right,
                    color: AppColors.textSecondary,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PublicProfileScreen(userId: followerId),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}

