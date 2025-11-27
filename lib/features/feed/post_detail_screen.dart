import 'package:flutter/material.dart';
import 'post_model.dart';
import 'post_repository.dart';
import '../comments/comment_model.dart';
import '../comments/comment_repository.dart';
import '../comments/comment_card.dart';
import '../auth/auth_state.dart';
import '../profile/public_profile_screen.dart';
import '../moderation/report_screen.dart';
import '../../common/repositories/report_repository.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/user_avatar.dart';
import '../../core/widgets/cached_image.dart';

class PostDetailScreen extends StatefulWidget {
  final Post post;

  const PostDetailScreen({
    super.key,
    required this.post,
  });

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final _commentController = TextEditingController();
  final _focusNode = FocusNode();
  late Post _currentPost;
  List<Comment> _comments = [];
  bool _commentsLoading = true;
  bool _isSubmittingComment = false;

  @override
  void initState() {
    super.initState();
    _currentPost = widget.post;
    _loadComments();
  }

  @override
  void dispose() {
    _commentController.dispose();
    _focusNode.dispose();
    // Return updated post when screen is disposed/closed
    super.dispose();
  }

  Future<void> _loadComments() async {
    setState(() {
      _commentsLoading = true;
    });

    try {
      final comments = await CommentRepository.instance.getCommentsAsync(widget.post.id);
      if (mounted) {
        setState(() {
          _comments = comments;
          _commentsLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _commentsLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load comments: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _updatePost() async {
    final updatedPost = await PostRepository.instance.getPostAsync(_currentPost.id);
    if (updatedPost != null && mounted) {
      setState(() {
        _currentPost = updatedPost;
      });
    }
  }

  Future<void> _submitComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    final current = AuthState.instance.currentUser;
    if (current == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please log in to comment'),
          ),
        );
      }
      return;
    }

    setState(() {
      _isSubmittingComment = true;
    });

    try {
      // Create comment in Supabase
      final now = DateTime.now();
      final comment = Comment(
        id: now.millisecondsSinceEpoch.toString(),
        postId: widget.post.id,
        userId: current.id,
        authorName: current.name,
        authorAvatarUrl: current.avatarUrl,
        text: text,
        createdAt: now,
      );

      await CommentRepository.instance.addComment(widget.post.id, comment);
      
      // Clear input
      _commentController.clear();
      FocusScope.of(context).unfocus();
      
      // Reload comments to show the new one
      await _loadComments();
      
      // Update post to refresh comment count
      await _updatePost();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Comment added'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to add comment: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmittingComment = false;
        });
      }
    }
  }

  Future<Post?> _getUpdatedPost() async {
    return await PostRepository.instance.getPostAsync(_currentPost.id);
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = AuthState.instance.currentUser;

    return WillPopScope(
      onWillPop: () async {
        final updatedPost = await _getUpdatedPost();
        if (updatedPost != null && mounted) {
          Navigator.of(context).pop(updatedPost);
          return false;
        }
        return true;
      },
      child: Scaffold(
      appBar: AppBar(
        title: const Text('Post'),
        actions: [
          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(
                child: const Row(
                  children: [
                    Icon(Icons.flag, size: 20),
                    SizedBox(width: 8),
                    Text('Report'),
                  ],
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReportScreen(
                        targetType: ReportTargetType.post,
                        targetId: widget.post.id,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.large,
                    vertical: AppSpacing.large,
                  ),
                  child: _PostDisplay(
                    post: _currentPost,
                    onLikeToggled: () {
                      _updatePost();
                    },
                  ),
                ),
                const Divider(height: 1),
                if (_commentsLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.xxl),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (_comments.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: Center(
                      child: Text(
                        'No comments yet',
                        style: AppTextStyles.body(context).copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  )
                else
                  ..._comments.map((comment) => CommentCard(comment: comment)),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.only(
              left: AppSpacing.large,
              right: AppSpacing.large,
              top: AppSpacing.medium,
              bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.medium,
            ),
            decoration: BoxDecoration(
              color: AppColors.appBackgroundLight,
              border: Border(
                top: BorderSide(
                  color: AppColors.borderSubtle,
                  width: 0.5,
                ),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                UserAvatar(
                  avatarUrl: currentUser?.avatarUrl,
                  radius: 14,
                ),
                const SizedBox(width: AppSpacing.medium),
                Expanded(
                  child: TextField(
                    controller: _commentController,
                    focusNode: _focusNode,
                    maxLines: 4,
                    minLines: 1,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submitComment(),
                    enabled: !_isSubmittingComment,
                    style: AppTextStyles.body(context),
                    decoration: InputDecoration(
                      hintText: _isSubmittingComment ? 'Posting...' : 'Add a comment...',
                      hintStyle: AppTextStyles.body(context).copyWith(
                        color: AppColors.textSecondary,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                if (_isSubmittingComment)
                  const Padding(
                    padding: EdgeInsets.only(left: AppSpacing.small),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                else
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: _submitComment,
                    tooltip: 'Post comment',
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

class _PostDisplay extends StatelessWidget {
  final Post post;
  final VoidCallback onLikeToggled;

  const _PostDisplay({
    required this.post,
    required this.onLikeToggled,
  });

  @override
  Widget build(BuildContext context) {
    String formatTime(DateTime dt) {
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 60) {
        return '${diff.inMinutes}m';
      } else if (diff.inHours < 24) {
        return '${diff.inHours}h';
      } else {
        return '${diff.inDays}d';
      }
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PublicProfileScreen(userId: post.userId),
              ),
            );
          },
          child: UserAvatar(
            avatarUrl: post.authorAvatarUrl,
            radius: 16,
          ),
        ),
        const SizedBox(width: AppSpacing.medium),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PublicProfileScreen(userId: post.userId),
                    ),
                  );
                },
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.small,
                  children: [
                    Text(
                      post.authorName,
                      style: AppTextStyles.title(context),
                    ),
                    Text(
                      formatTime(post.createdAt),
                      style: AppTextStyles.bodyMuted(context),
                    ),
                  ],
                ),
              ),
              if (post.content.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.small),
                Text(
                  post.content,
                  style: AppTextStyles.body(context),
                ),
              ],
              if (post.imageUrls.isNotEmpty) ...[
                SizedBox(height: post.content.isNotEmpty ? AppSpacing.medium : AppSpacing.small),
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: CachedImage(
                    imageUrl: post.imageUrls.first,
                    fit: BoxFit.cover,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.medium),
              Row(
                children: [
                  GestureDetector(
                    onTap: () async {
                      await PostRepository.instance.toggleLike(post.id);
                      onLikeToggled();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            post.isLiked ? Icons.favorite : Icons.favorite_border,
                            size: 22,
                            color: post.isLiked ? Colors.red : AppColors.textSecondary,
                          ),
                          const SizedBox(width: AppSpacing.small),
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
                  const SizedBox(width: AppSpacing.large),
                  Icon(
                    Icons.mode_comment_outlined,
                    size: 22,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.small),
                  Text(
                    post.commentCount.toString(),
                    style: AppTextStyles.body(context).copyWith(
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

