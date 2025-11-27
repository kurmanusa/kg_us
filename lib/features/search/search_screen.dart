import 'package:flutter/material.dart';
import '../../common/models/user_model.dart';
import '../../common/repositories/user_repository.dart';
import '../../common/repositories/follow_repository.dart';
import '../../common/repositories/block_repository.dart';
import '../auth/auth_state.dart';
import '../profile/public_profile_screen.dart';
import '../feed/post_repository.dart';
import '../feed/post_model.dart';
import '../feed/widgets/post_card.dart';
import '../classifieds/classifieds_repository.dart';
import '../classifieds/classified_model.dart';
import '../classifieds/widgets/classified_card.dart';
import '../classifieds/classified_detail_screen.dart';
import '../../core/widgets/app_app_bar.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/user_avatar.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  late TabController _tabController;
  
  List<User> _userResults = [];
  List<Post> _postResults = [];
  List<Classified> _classifiedResults = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _performSearch(String query) {
    if (query.trim().isEmpty) {
      setState(() {
        _userResults = [];
        _postResults = [];
        _classifiedResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    final queryLower = query.toLowerCase().trim();

    // Search users
    final allUsers = UserRepository.instance.getAll();
    final userResults = allUsers.where((user) {
      return user.name.toLowerCase().contains(queryLower) ||
          user.email.toLowerCase().contains(queryLower);
    }).toList();

    // Search posts
    final allPosts = PostRepository.instance.posts;
    final currentUser = AuthState.instance.currentUser;
    final postResults = allPosts.where((post) {
      if (currentUser != null && BlockRepository.instance.isBlocked(post.userId)) {
        return false;
      }
      return post.content.toLowerCase().contains(queryLower) ||
          post.authorName.toLowerCase().contains(queryLower);
    }).toList();

    // Search classifieds
    final allClassifieds = ClassifiedsRepository.instance.items;
    final classifiedResults = allClassifieds.where((classified) {
      return classified.title.toLowerCase().contains(queryLower) ||
          classified.description.toLowerCase().contains(queryLower) ||
          classified.category.toLowerCase().contains(queryLower);
    }).toList();

    setState(() {
      _userResults = userResults;
      _postResults = postResults;
      _classifiedResults = classifiedResults;
      _isSearching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Search...',
            hintStyle: AppTextStyles.body(context).copyWith(
              color: AppColors.textSecondary,
            ),
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
          style: AppTextStyles.body(context),
          onChanged: _performSearch,
        ),
        actions: [
          TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: const [
              Tab(text: 'Users'),
              Tab(text: 'Posts'),
              Tab(text: 'Ads'),
            ],
          ),
        ],
      ),
      body: _searchController.text.trim().isEmpty
          ? Center(
              child: Text(
                'Search for users, posts, or ads',
                style: AppTextStyles.bodyMuted(context),
              ),
            )
          : _isSearching
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildUsersList(),
                    _buildPostsList(),
                    _buildClassifiedsList(),
                  ],
                    ),
    );
  }

  Widget _buildUsersList() {
    if (_userResults.isEmpty) {
      return Center(
        child: Text(
          'No users found',
          style: AppTextStyles.bodyMuted(context),
        ),
      );
    }

    final currentUser = AuthState.instance.currentUser;
    final followRepo = FollowRepository.instance;

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
      itemCount: _userResults.length,
      itemBuilder: (context, index) {
        final user = _userResults[index];
        final isFollowing = currentUser != null
            ? followRepo.isFollowing(currentUser.id, user.id)
            : false;
        final isOwnProfile = currentUser?.id == user.id;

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
          trailing: isOwnProfile
              ? null
              : currentUser != null
                  ? isFollowing
                      ? OutlinedButton(
                          onPressed: () async {
                            await followRepo.unfollow(currentUser.id, user.id);
                            setState(() {});
                          },
                          child: const Text('Following'),
                        )
                      : FilledButton(
                          onPressed: () async {
                            await followRepo.follow(currentUser.id, user.id);
                            setState(() {});
                          },
                          child: const Text('Follow'),
                        )
                  : null,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PublicProfileScreen(userId: user.id),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPostsList() {
    if (_postResults.isEmpty) {
      return Center(
        child: Text(
          'No posts found',
          style: AppTextStyles.bodyMuted(context),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
      itemCount: _postResults.length,
      itemBuilder: (context, index) {
        final post = _postResults[index];
        return PostCard(post: post);
      },
    );
  }

  Widget _buildClassifiedsList() {
    if (_classifiedResults.isEmpty) {
      return Center(
        child: Text(
          'No ads found',
          style: AppTextStyles.bodyMuted(context),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
      itemCount: _classifiedResults.length,
      itemBuilder: (context, index) {
        final classified = _classifiedResults[index];
        return ClassifiedCard(
          classified: classified,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ClassifiedDetailScreen(classified: classified),
              ),
            );
          },
        );
      },
    );
  }
}

