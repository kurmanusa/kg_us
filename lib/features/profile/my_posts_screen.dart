import 'package:flutter/material.dart';
import '../auth/auth_state.dart';
import '../feed/post_repository.dart';
import '../feed/post_model.dart';
import '../feed/widgets/post_card.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

class MyPostsScreen extends StatefulWidget {
  const MyPostsScreen({super.key});

  @override
  State<MyPostsScreen> createState() => _MyPostsScreenState();
}

class _MyPostsScreenState extends State<MyPostsScreen> {
  List<Post> _posts = [];
  String _userId = '';
  bool _isLoading = true;
  bool _hasMore = true;
  int _currentPage = 0;
  static const int _postsPerPage = 10;

  Future<void> _loadPosts({bool loadMore = false}) async {
    if (_userId.isEmpty) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    if (!loadMore) {
      setState(() {
        _isLoading = true;
        _currentPage = 0;
        _posts = [];
      });
    }

    try {
      final offset = _currentPage * _postsPerPage;
      final posts = await PostRepository.instance.getPostsByUserAsync(
        _userId,
        limit: _postsPerPage,
        offset: offset,
      );
      
      if (mounted) {
        setState(() {
          if (loadMore) {
            _posts.addAll(posts);
          } else {
            _posts = posts;
          }
          _hasMore = posts.length == _postsPerPage;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load posts: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadMorePosts() async {
    if (!_hasMore || _isLoading) return;
    
    setState(() {
      _currentPage++;
    });
    
    await _loadPosts(loadMore: true);
  }


  @override
  void initState() {
    super.initState();
    final user = AuthState.instance.currentUser;
    _userId = user?.id ?? '';
    _loadPosts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My posts'),
      ),
      body: _userId.isEmpty
          ? Center(
              child: Text(
                'Not authenticated',
                style: AppTextStyles.body(context).copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            )
          : _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _posts.isEmpty
                  ? Center(
                      child: Text(
                        'No posts yet',
                        style: AppTextStyles.body(context).copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () => _loadPosts(loadMore: false),
                      child: NotificationListener<ScrollNotification>(
                        onNotification: (ScrollNotification scrollInfo) {
                          // Auto-load more when scrolling near bottom
                          if (!_isLoading &&
                              _hasMore &&
                              scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent - 200) {
                            _loadMorePosts();
                          }
                          return false;
                        },
                        child: ListView.builder(
                          padding: const EdgeInsets.only(top: 6, bottom: AppSpacing.large),
                          itemCount: _posts.length + (_hasMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            // Show loading indicator at the end when loading more
                            if (index == _posts.length) {
                              if (_isLoading) {
                                return const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(AppSpacing.large),
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              } else {
                                return Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(AppSpacing.large),
                                    child: ElevatedButton(
                                      onPressed: _loadMorePosts,
                                      child: const Text('Load more'),
                                    ),
                                  ),
                                );
                              }
                            }
                            
                            final post = _posts[index];
                            // PostCard already has edit/delete menu, no need for duplicate
                            return PostCard(
                              post: post,
                              onPostUpdated: (_) {
                                _loadPosts(loadMore: false);
                              },
                              onPostDeleted: () {
                                _loadPosts(loadMore: false);
                              },
                            );
                          },
                        ),
                      ),
                    ),
    );
  }
}

