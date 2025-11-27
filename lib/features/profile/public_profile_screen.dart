import 'package:flutter/material.dart';
import '../../common/models/user_model.dart';
import '../../common/repositories/user_repository.dart';
import '../../common/repositories/follow_repository.dart';
import '../../common/repositories/block_repository.dart';
import '../../common/repositories/report_repository.dart';
import '../auth/auth_state.dart';
import '../moderation/report_screen.dart';
import 'followers_screen.dart';
import '../feed/post_repository.dart';
import '../feed/post_model.dart';
import '../feed/widgets/post_card.dart';
import 'my_posts_screen.dart';
import '../classifieds/classifieds_repository.dart';
import '../classifieds/widgets/classified_card.dart';
import '../classifieds/classified_detail_screen.dart';
import '../directory/directory_repository.dart';
import '../directory/company_model.dart';
import '../directory/widgets/company_card.dart';
import '../directory/company_detail_screen.dart';
import '../chat/chat_screen.dart';
import '../chat/chat_repository.dart';
import '../../core/widgets/app_app_bar.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/user_avatar.dart';

class PublicProfileScreen extends StatefulWidget {
  final String userId;

  const PublicProfileScreen({
    super.key,
    required this.userId,
  });

  @override
  State<PublicProfileScreen> createState() => _PublicProfileScreenState();
}

class _PublicProfileScreenState extends State<PublicProfileScreen> {
  List<Company> _companies = [];
  bool _companiesLoading = true;
  List<Post> _posts = [];
  bool _postsLoading = true;
  
  // Follow state
  bool _isFollowing = false;
  bool _followLoading = true;
  int _followerCount = 0;
  int _followingCount = 0;
  
  // User state
  User? _user;
  bool _userLoading = true;
  String? _userError;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }
  
  Future<void> _loadUser() async {
    setState(() {
      _userLoading = true;
      _userError = null;
    });
    
    try {
      // Try async first (for Supabase)
      User? user = await UserRepository.instance.getByIdAsync(widget.userId);
      
      // Fallback to current user if it's the same ID
      if (user == null) {
        final current = AuthState.instance.currentUser;
        if (current != null && current.id == widget.userId) {
          user = current;
        }
      }
      
      if (mounted) {
        setState(() {
          _user = user;
          _userLoading = false;
        });
        
        // Load other data after user is loaded
        if (user != null) {
          _loadCompanies();
          _loadPosts();
          _loadFollowState();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _userError = e.toString();
          _userLoading = false;
        });
      }
    }
  }
  
  Future<void> _loadFollowState() async {
    final followRepo = FollowRepository.instance;
    final current = AuthState.instance.currentUser;
    
    if (current == null || current.id == widget.userId) {
      setState(() {
        _followLoading = false;
      });
      return;
    }
    
    try {
      final results = await Future.wait([
        followRepo.isFollowingAsync(current.id, widget.userId),
        followRepo.getFollowerCountAsync(widget.userId),
        followRepo.getFollowingCountAsync(widget.userId),
      ]);
      
      if (mounted) {
        setState(() {
          _isFollowing = results[0] as bool;
          _followerCount = results[1] as int;
          _followingCount = results[2] as int;
          _followLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _followLoading = false;
        });
      }
    }
  }

  Future<void> _loadPosts() async {
    if (_user == null) {
      setState(() {
        _postsLoading = false;
      });
      return;
    }

    setState(() {
      _postsLoading = true;
    });

    try {
      // Load only last 3 posts for profile preview
      final posts = await PostRepository.instance.getPostsByUserAsync(
        _user!.id,
        limit: 3,
      );
      if (mounted) {
        setState(() {
          _posts = posts;
          _postsLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _postsLoading = false;
        });
      }
    }
  }

  Future<void> _loadCompanies() async {
    if (_user == null) return;
    final userId = _user!.id;

    try {
      final companies = await DirectoryRepository.instance.getCompaniesByOwnerAsync(userId);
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
              .where((c) => c.userId == userId)
              .toList();
          _companiesLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show loading state
    if (_userLoading) {
      return Scaffold(
        appBar: const AppAppBar(
          title: Text('Profile'),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    
    // Show error state
    if (_userError != null || _user == null) {
      return Scaffold(
        appBar: const AppAppBar(
          title: Text('Profile'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'User not found',
                style: AppTextStyles.body(context).copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              if (_userError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _userError!,
                  style: AppTextStyles.bodyMuted(context),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadUser,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final finalUser = _user!;
    final current = AuthState.instance.currentUser;
    final followRepo = FollowRepository.instance;

    final isOwnProfile = current != null && current.id == finalUser.id;
    // Use async loaded state for follow info
    final isFollowing = isOwnProfile ? false : _isFollowing;
    final followerCount = isOwnProfile ? 0 : _followerCount;
    final followingCount = isOwnProfile ? 0 : _followingCount;

    final ads = ClassifiedsRepository.instance.getByUser(finalUser.id);

    return Scaffold(
      appBar: AppAppBar(
        title: Text(finalUser.name),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl, horizontal: AppSpacing.large),
              width: double.infinity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Center(
                    child: UserAvatar(
                      avatarUrl: finalUser.avatarUrl,
                      radius: 50,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.large),
                  Center(
                    child: Text(
                      finalUser.name,
                      style: AppTextStyles.title(context).copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.small),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FollowersScreen(userId: finalUser.id),
                        ),
                      );
                    },
                    child: _followLoading
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            '$followerCount followers $followingCount following',
                            style: AppTextStyles.bodyMuted(context),
                            textAlign: TextAlign.center,
                          ),
                  ),
                  if (!isOwnProfile && current != null) ...[
                    const SizedBox(height: AppSpacing.xl),
                    if (BlockRepository.instance.isBlocked(finalUser.id))
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await BlockRepository.instance.unblockUser(finalUser.id);
                            setState(() {});
                          },
                          icon: const Icon(Icons.block),
                          label: const Text('Unblock'),
                        ),
                      )
                    else
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 140,
                            child: isFollowing
                                ? OutlinedButton(
                                    onPressed: () async {
                                      try {
                                        await followRepo.unfollow(current.id, finalUser.id);
                                        await _loadFollowState();
                                      } catch (e) {
                                        if (mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('Failed to unfollow: $e')),
                                          );
                                        }
                                      }
                                    },
                                    child: const Text('Following'),
                                  )
                                : FilledButton(
                                    onPressed: () async {
                                      try {
                                        await followRepo.follow(current.id, finalUser.id);
                                        await _loadFollowState();
                                      } catch (e) {
                                        if (mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('Failed to follow: $e')),
                                          );
                                        }
                                      }
                                    },
                                    child: const Text('Follow'),
                                  ),
                          ),
                          const SizedBox(width: AppSpacing.medium),
                          SizedBox(
                            width: 140,
                            child: OutlinedButton(
                              onPressed: () async {
                                try {
                                  // Get or create chat with the user
                                  final chatId = await ChatRepository.instance.getOrCreateDirectChat(finalUser.id);
                                  if (mounted) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ChatScreen(
                                          chatId: chatId,
                                          otherUser: finalUser,
                                          onMessagesRead: () {
                                            // Messages were read - unread count will be updated by periodic refresh
                                          },
                                        ),
                                      ),
                                    ).then((_) {
                                      // When returning from chat, wait a bit then the periodic refresh will pick it up
                                      // Alternatively, we could use a global callback, but periodic refresh is simpler
                                    });
                                  }
                                } catch (e) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Failed to open chat: $e')),
                                    );
                                  }
                                }
                              },
                              child: const Text('Message'),
                            ),
                          ),
                        ],
                      ),
                  ],
                ],
              ),
            ),
            const Divider(height: AppSpacing.xxl),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.large),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Posts',
                        style: AppTextStyles.title(context),
                      ),
                      // Show "View all" button only for own profile
                      if (isOwnProfile)
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const MyPostsScreen(),
                              ),
                            );
                          },
                          child: const Text('View all'),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  if (_postsLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (_posts.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                        child: Text(
                          'No posts yet',
                          style: AppTextStyles.bodyMuted(context),
                        ),
                      ),
                    )
                    else
                      Column(
                        children: [
                          ..._posts.map((post) => PostCard(
                                post: post,
                                onPostDeleted: () {
                                  _loadPosts();
                                },
                                onPostUpdated: (_) {
                                  _loadPosts();
                                },
                              )),
                          // Show "View all" link if there are exactly 3 posts (might be more)
                          if (isOwnProfile && _posts.length == 3)
                            Padding(
                              padding: const EdgeInsets.only(top: AppSpacing.medium),
                              child: TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const MyPostsScreen(),
                                    ),
                                  );
                                },
                                child: const Text('View all posts'),
                              ),
                            ),
                        ],
                      ),
                  const SizedBox(height: AppSpacing.xxl),
                  Text(
                    'Ads',
                    style: AppTextStyles.title(context),
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  if (ads.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                        child: Text(
                          'No ads yet',
                          style: AppTextStyles.bodyMuted(context),
                        ),
                      ),
                    )
                  else
                    ...ads.map((ad) => ClassifiedCard(
                          classified: ad,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ClassifiedDetailScreen(classified: ad),
                              ),
                            );
                          },
                        )),
                  const SizedBox(height: AppSpacing.xxl),
                  Text(
                    'Companies',
                    style: AppTextStyles.title(context),
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  if (_companiesLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (_companies.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                        child: Text(
                          'No companies yet',
                          style: AppTextStyles.bodyMuted(context),
                        ),
                      ),
                    )
                  else
                    ..._companies.map((company) => CompanyCard(
                          company: company,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CompanyDetailScreen(company: company),
                              ),
                            );
                          },
                        )),
                ],
              ),
            ),
            if (!isOwnProfile && current != null) ...[
              const Divider(height: AppSpacing.xxl),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.large),
                child: Column(
                  children: [
                    if (BlockRepository.instance.isBlocked(finalUser.id))
                      OutlinedButton.icon(
                        onPressed: () async {
                          await BlockRepository.instance.unblockUser(finalUser.id);
                          setState(() {});
                        },
                        icon: const Icon(Icons.block),
                        label: const Text('Unblock'),
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: TextButton.icon(
                              onPressed: () async {
                                final confirmed = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Block user'),
                                    content: Text('Are you sure you want to block ${finalUser.name}?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context, false),
                                        child: const Text('Cancel'),
                                      ),
                                      FilledButton(
                                        onPressed: () => Navigator.pop(context, true),
                                        child: const Text('Block'),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirmed == true) {
                                  await BlockRepository.instance.blockUser(finalUser.id);
                                  setState(() {});
                                }
                              },
                              icon: const Icon(Icons.block),
                              label: const Text('Block'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.medium),
                          Expanded(
                            child: TextButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ReportScreen(
                                      targetType: ReportTargetType.user,
                                      targetId: finalUser.id,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.flag),
                              label: const Text('Report'),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

