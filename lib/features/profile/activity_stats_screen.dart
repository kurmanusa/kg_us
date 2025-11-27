import 'package:flutter/material.dart';
import '../auth/auth_state.dart';
import '../feed/post_repository.dart';
import '../classifieds/classifieds_repository.dart';
import '../directory/directory_repository.dart';
import '../directory/company_model.dart';
import '../comments/comment_repository.dart';
import '../../common/repositories/follow_repository.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_colors.dart';

class ActivityStatsScreen extends StatefulWidget {
  const ActivityStatsScreen({super.key});

  @override
  State<ActivityStatsScreen> createState() => _ActivityStatsScreenState();
}

class _ActivityStatsScreenState extends State<ActivityStatsScreen> {
  List<Company> _companies = [];
  bool _companiesLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCompanies();
  }

  Future<void> _loadCompanies() async {
    final user = AuthState.instance.currentUser;
    if (user == null) return;

    try {
      final companies = await DirectoryRepository.instance.getCompaniesByOwnerAsync(user.id);
      if (mounted) {
        setState(() {
          _companies = companies;
          _companiesLoading = false;
        });
      }
    } catch (e) {
      // Fallback to mock data
      if (mounted) {
        setState(() {
          _companies = DirectoryRepository.instance.getMockCompanies()
              .where((c) => c.userId == user.id)
              .toList();
          _companiesLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthState.instance.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Not authenticated')),
      );
    }

    final posts = PostRepository.instance.getPostsByUser(user.id);
    final ads = ClassifiedsRepository.instance.getByUser(user.id);

    int totalLikes = 0;
    int totalComments = 0;
    for (final post in posts) {
      totalLikes += post.likeCount;
      final comments = CommentRepository.instance.getComments(post.id);
      totalComments += comments.length;
    }

    final followRepo = FollowRepository.instance;
    final followerCount = followRepo.getFollowerCount(user.id);
    final followingCount = followRepo.getFollowingCount(user.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity Statistics'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.large),
        children: [
          _StatCard(
            title: 'Posts',
            value: posts.length.toString(),
            icon: Icons.article,
          ),
          const SizedBox(height: AppSpacing.medium),
          _StatCard(
            title: 'Classifieds',
            value: ads.length.toString(),
            icon: Icons.sell,
          ),
          const SizedBox(height: AppSpacing.medium),
          _StatCard(
            title: 'Companies',
            value: _companiesLoading ? '...' : _companies.length.toString(),
            icon: Icons.storefront,
          ),
          const SizedBox(height: AppSpacing.medium),
          _StatCard(
            title: 'Total Likes',
            value: totalLikes.toString(),
            icon: Icons.favorite,
          ),
          const SizedBox(height: AppSpacing.medium),
          _StatCard(
            title: 'Total Comments',
            value: totalComments.toString(),
            icon: Icons.comment,
          ),
          const SizedBox(height: AppSpacing.medium),
          _StatCard(
            title: 'Followers',
            value: followerCount.toString(),
            icon: Icons.people,
          ),
          const SizedBox(height: AppSpacing.medium),
          _StatCard(
            title: 'Following',
            value: followingCount.toString(),
            icon: Icons.person_add,
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Row(
          children: [
            Icon(
              icon,
              size: 32,
              color: AppColors.accent,
            ),
            const SizedBox(width: AppSpacing.large),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.bodyMuted(context),
                  ),
                  const SizedBox(height: AppSpacing.small),
                  Text(
                    value,
                    style: AppTextStyles.title(context).copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

