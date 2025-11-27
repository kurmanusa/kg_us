import 'package:flutter/material.dart';
import '../../common/repositories/user_repository.dart';
import '../../common/repositories/follow_repository.dart';
import 'public_profile_screen.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/user_avatar.dart';

class FollowingScreen extends StatelessWidget {
  final String userId;

  const FollowingScreen({
    super.key,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    final followRepo = FollowRepository.instance;
    final following = followRepo.getFollowing(userId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Following'),
      ),
      body: following.isEmpty
          ? Center(
              child: Text(
                'Not following anyone yet',
                style: AppTextStyles.bodyMuted(context),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
              itemCount: following.length,
              itemBuilder: (context, index) {
                final followingId = following[index];
                final user = UserRepository.instance.getById(followingId);
                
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
                        builder: (_) => PublicProfileScreen(userId: followingId),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}

