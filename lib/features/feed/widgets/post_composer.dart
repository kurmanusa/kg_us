import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../post_model.dart';
import '../post_repository.dart';
import '../../auth/auth_state.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../../common/services/supabase_storage_service.dart';

class PostComposer extends StatefulWidget {
  final VoidCallback? onPostCreated;

  const PostComposer({
    super.key,
    this.onPostCreated,
  });

  @override
  State<PostComposer> createState() => _PostComposerState();
}

class _PostComposerState extends State<PostComposer> {
  void _showPostModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _PostModal(
        onPostCreated: () {
          widget.onPostCreated?.call();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthState.instance.currentUser;

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.only(
            left: 12,
            right: 12,
            top: AppSpacing.medium,
            bottom: AppSpacing.medium,
          ),
          padding: const EdgeInsets.only(
            left: AppSpacing.large,
            right: AppSpacing.large,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              UserAvatar(
                avatarUrl: user?.avatarUrl,
                radius: 16,
              ),
              const SizedBox(width: AppSpacing.medium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      user?.name ?? 'User',
                      style: AppTextStyles.title(context),
                    ),
                    const SizedBox(height: AppSpacing.small),
                    GestureDetector(
                      onTap: _showPostModal,
                      child: Text(
                        'Start a post...',
                        style: AppTextStyles.body(context).copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }
}

class _PostModal extends StatefulWidget {
  final VoidCallback onPostCreated;

  const _PostModal({
    required this.onPostCreated,
  });

  @override
  State<_PostModal> createState() => _PostModalState();
}

class _PostModalState extends State<_PostModal> {
  final _textController = TextEditingController();
  final _imagePicker = ImagePicker();
  File? _selectedImage;
  final _focusNode = FocusNode();
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: $e')),
        );
      }
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
    });
  }

  Future<void> _handlePost() async {
    final user = AuthState.instance.currentUser;
    if (user == null) return;

    final content = _textController.text.trim();
    if (content.isEmpty && _selectedImage == null) return;

    setState(() {
      _isUploading = true;
    });

    try {
      // Upload image to Supabase Storage if selected
      final imageUrls = <String>[];
      if (_selectedImage != null) {
        final uploadUrl = await SupabaseStorageService.instance.uploadImage(
          file: _selectedImage!,
          bucket: 'post-images',
        );
        imageUrls.add(uploadUrl);
      }

      // Create post with uploaded image URLs
      final now = DateTime.now();
      final post = Post(
        id: now.millisecondsSinceEpoch.toString(),
        userId: user.id,
        authorName: user.name,
        authorAvatarUrl: user.avatarUrl,
        content: content.isEmpty && imageUrls.isEmpty ? '' : content,
        createdAt: now,
        imageUrls: imageUrls,
        likeCount: 0,
        commentCount: 0,
        repostCount: 0,
        isLiked: false,
        isReposted: false,
      );
      
      await PostRepository.instance.addPost(post);
      
      if (mounted) {
        Navigator.pop(context);
        
        // Small delay to ensure Supabase has processed the insert
        await Future.delayed(const Duration(milliseconds: 300));
        
        widget.onPostCreated();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Post created'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to create post: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthState.instance.currentUser;
    if (user == null) {
      return const SizedBox.shrink();
    }

    final hasContent = _textController.text.trim().isNotEmpty || _selectedImage != null;
    final canPost = hasContent && !_isUploading;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      height: screenHeight * 0.85,
      decoration: BoxDecoration(
        color: AppColors.appBackgroundLight,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: AppSpacing.medium),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.borderSubtle,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.large,
              vertical: AppSpacing.medium,
            ),
            child: Row(
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: AppTextStyles.body(context).copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  'New post',
                  style: AppTextStyles.title(context),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.more_vert),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                left: AppSpacing.large,
                right: AppSpacing.large,
                bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.large,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      UserAvatar(
                        avatarUrl: user.avatarUrl,
                        radius: 20,
                      ),
                      const SizedBox(width: AppSpacing.medium),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  user.name,
                                  style: AppTextStyles.title(context),
                                ),
                                const SizedBox(width: AppSpacing.small),
                                Text(
                                  '> Add a topic',
                                  style: AppTextStyles.body(context).copyWith(
                                    color: AppColors.textSecondary,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.small),
                            TextField(
                              controller: _textController,
                              focusNode: _focusNode,
                              maxLines: null,
                              minLines: 1,
                              style: AppTextStyles.body(context),
                              decoration: InputDecoration(
                                hintText: 'Start a topic..',
                                hintStyle: AppTextStyles.body(context).copyWith(
                                  color: AppColors.textSecondary,
                                ),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                              enabled: !_isUploading,
                              onChanged: (_) {
                                setState(() {});
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  IconButton(
                    icon: _isUploading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.image_outlined),
                    onPressed: _isUploading ? null : _pickImage,
                    tooltip: 'Add image',
                  ),
                  if (_selectedImage != null) ...[
                    const SizedBox(height: AppSpacing.medium),
                    Expanded(
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              _selectedImage!,
                              width: double.infinity,
                              fit: BoxFit.contain,
                            ),
                          ),
                          Positioned(
                            top: AppSpacing.small,
                            right: AppSpacing.small,
                            child: CircleAvatar(
                              radius: 16,
                              backgroundColor: Colors.black.withOpacity(0.6),
                              child: IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                onPressed: _removeImage,
                                padding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else
                    const Spacer(),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.medium),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        FilledButton(
                          onPressed: canPost ? _handlePost : null,
                          child: _isUploading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : const Text('Post'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
