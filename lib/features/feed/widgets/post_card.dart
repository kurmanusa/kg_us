import 'package:flutter/material.dart';
import '../post_model.dart';
import '../post_detail_screen.dart';
import '../post_repository.dart';
import '../feed_state.dart';
import '../edit_post_screen.dart';
import '../../profile/public_profile_screen.dart';
import '../../auth/auth_state.dart';
import '../../../common/repositories/bookmark_repository.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../../core/widgets/cached_image.dart';

class PostCard extends StatefulWidget {
  final Post post;
  final void Function(Post)? onPostUpdated;
  final VoidCallback? onPostDeleted;

  const PostCard({
    super.key,
    required this.post,
    this.onPostUpdated,
    this.onPostDeleted,
  });

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  late Post _currentPost;

  @override
  void initState() {
    super.initState();
    _currentPost = widget.post;
  }

  @override
  void didUpdateWidget(PostCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update from widget.post if it changed (e.g., from FeedState)
    // But preserve optimistic updates if they haven't been synced yet
    if (widget.post.id != _currentPost.id) {
      _currentPost = widget.post;
    } else if (widget.post.likeCount != _currentPost.likeCount ||
               widget.post.isLiked != _currentPost.isLiked) {
      // Only update if FeedState has newer data (e.g., after network sync)
      // This prevents overwriting optimistic updates
      if (widget.post.createdAt.isAfter(_currentPost.createdAt) || 
          widget.post.createdAt == _currentPost.createdAt) {
        _currentPost = widget.post;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 2,
      ),
      child: InkWell(
        onTap: () async {
          final updatedPost = await Navigator.push<Post>(
            context,
            MaterialPageRoute(
              builder: (_) => PostDetailScreen(post: _currentPost),
            ),
          );
          if (updatedPost != null && mounted) {
            setState(() {
              _currentPost = updatedPost;
            });
            // Notify parent to refresh if needed
            widget.onPostUpdated?.call(updatedPost);
          }
        },
        child: Container(
          padding: const EdgeInsets.only(
            left: AppSpacing.large,
            right: AppSpacing.large,
            top: AppSpacing.large,
            bottom: 0,
          ),
          decoration: BoxDecoration(
            color: AppColors.appBackgroundLight,
            border: Border(
              bottom: BorderSide(
                color: AppColors.borderSubtle,
                width: 0.3,
              ),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PublicProfileScreen(userId: _currentPost.userId),
                    ),
                  );
                },
                child: UserAvatar(
                  avatarUrl: _currentPost.authorAvatarUrl,
                  radius: 16,
                ),
              ),
              const SizedBox(width: AppSpacing.medium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PublicProfileScreen(userId: _currentPost.userId),
                              ),
                            );
                          },
                          child: Text(
                            _currentPost.authorName,
                            style: AppTextStyles.title(context),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.small),
                        Text(
                          _formatTime(_currentPost.createdAt),
                          style: AppTextStyles.bodyMuted(context),
                        ),
                        ],
                      ),
                    // Content section - show text and/or images
                    if (_currentPost.content.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        _currentPost.content,
                        style: AppTextStyles.body(context),
                      ),
                    ],
                    if (_currentPost.imageUrls.isNotEmpty) ...[
                      // Add spacing before image
                      const SizedBox(height: 4),
                      AspectRatio(
                        aspectRatio: 4 / 3,
                        child: CachedImage(
                          imageUrl: _currentPost.imageUrls.first,
                          fit: BoxFit.cover,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    _Footer(
                      post: _currentPost,
                      commentCount: _currentPost.commentCount,
                      onLikeToggled: () {
                        // Optimistic update - update UI IMMEDIATELY (synchronous, no delay)
                        final currentIsLiked = _currentPost.isLiked;
                        final newIsLiked = !currentIsLiked;
                        final newLikeCount = newIsLiked ? _currentPost.likeCount + 1 : _currentPost.likeCount - 1;
                        
                        // Store original for rollback
                        final originalPost = _currentPost;
                        
                        // Update local state IMMEDIATELY - this happens synchronously
                        _currentPost = _currentPost.copyWith(
                          isLiked: newIsLiked,
                          likeCount: newLikeCount,
                        );
                        // Force immediate rebuild
                        setState(() {});
                        
                        // Send to backend in background (fire and forget)
                        FeedState.instance.toggleLikeOptimistic(originalPost.id).catchError((e) {
                          // Failed - revert optimistic update
                          if (mounted) {
                            setState(() {
                              _currentPost = originalPost;
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Failed to like post: $e'),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        });
                        
                        // Return immediately - don't wait for network
                        return Future<void>.value();
                      },
                      onPostEdit: AuthState.instance.currentUser?.id == _currentPost.userId
                          ? () async {
                              final updated = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => EditPostScreen(post: _currentPost),
                                ),
                              );
                              if (updated == true) {
                                // Reload post from repository
                                final freshPost = await PostRepository.instance.getPostAsync(_currentPost.id);
                                if (freshPost != null && mounted) {
                                  setState(() {
                                    _currentPost = freshPost;
                                  });
                                  widget.onPostUpdated?.call(freshPost);
                                }
                              }
                            }
                          : null,
                      onPostDelete: AuthState.instance.currentUser?.id == _currentPost.userId
                          ? () async {
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Delete post'),
                                  content: const Text('Are you sure you want to delete this post?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, false),
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, true),
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.red,
                                      ),
                                      child: const Text('Delete'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirmed == true) {
                                try {
                                  await PostRepository.instance.deletePost(_currentPost.id);
                                  if (mounted) {
                                    widget.onPostDeleted?.call();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Post deleted'),
                                        duration: Duration(seconds: 2),
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Failed to delete post: $e'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                }
                              }
                            }
                          : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h';
    } else {
      return '${diff.inDays}d';
    }
  }
}

class _Footer extends StatelessWidget {
  final Post post;
  final int commentCount;
  final Future<void> Function() onLikeToggled;
  final VoidCallback? onPostEdit;
  final VoidCallback? onPostDelete;

  const _Footer({
    required this.post,
    required this.commentCount,
    required this.onLikeToggled,
    this.onPostEdit,
    this.onPostDelete,
  });

  void _handleRepost(BuildContext context) {
    try {
      PostRepository.instance.repostPost(post.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Post reposted'),
          duration: Duration(seconds: 1),
        ),
      );
      onLikeToggled();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _handleShare(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.repeat),
              title: const Text('Repost'),
              onTap: () {
                Navigator.pop(context);
                _handleRepost(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.share),
              title: const Text('Share'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Share – coming soon'),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy),
              title: const Text('Copy link'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Link copied'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () {
              // Optimistic update happens immediately in onLikeToggled
              // Network sync happens in background
              onLikeToggled();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    post.isLiked ? Icons.favorite : Icons.favorite_border,
                    size: 22,
                    color: post.isLiked ? Colors.red : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    post.likeCount.toString(),
                    style: AppTextStyles.body(context).copyWith(
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PostDetailScreen(post: post),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    Icons.mode_comment_outlined,
                    size: 22,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    commentCount.toString(),
                    style: AppTextStyles.body(context).copyWith(
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          GestureDetector(
            onTap: () async {
              BookmarkRepository.instance.togglePostBookmark(post.id);
              await onLikeToggled();
            },
            child: Container(
              padding: const EdgeInsets.all(4),
              child: Icon(
                BookmarkRepository.instance.isPostBookmarked(post.id)
                    ? Icons.bookmark
                    : Icons.bookmark_border,
                size: 22,
                color: BookmarkRepository.instance.isPostBookmarked(post.id)
                    ? AppColors.accent
                    : AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 16),
          GestureDetector(
            onTap: () {
              _handleShare(context);
            },
            child: Container(
              padding: const EdgeInsets.all(4),
              child: Icon(
                Icons.share_outlined,
                size: 22,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          // Edit/Delete menu for own posts (on the right)
          if (onPostEdit != null && onPostDelete != null) ...[
            const Spacer(),
            Builder(
              builder: (context) => GestureDetector(
                onTapDown: (TapDownDetails details) {
                  final RenderBox overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
                  showMenu(
                    context: context,
                    position: RelativeRect.fromRect(
                      details.globalPosition & const Size(0, 0),
                      Offset.zero & overlay.size,
                    ),
                    items: [
                      PopupMenuItem<String>(
                        value: 'edit',
                        child: const Row(
                          children: [
                            Icon(Icons.edit, size: 20),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                        onTap: () {
                          Future.delayed(const Duration(milliseconds: 100), () {
                            if (onPostEdit != null) onPostEdit!();
                          });
                        },
                      ),
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: const Row(
                          children: [
                            Icon(Icons.delete, size: 20, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                        onTap: () {
                          Future.delayed(const Duration(milliseconds: 100), () {
                            if (onPostDelete != null) onPostDelete!();
                          });
                        },
                      ),
                    ],
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(4),
                  child: const Icon(
                    Icons.more_horiz,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
