import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../auth/auth_state.dart';
import 'post_repository.dart';
import 'post_model.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/user_avatar.dart';
import '../../common/services/supabase_storage_service.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _textController = TextEditingController();
  final _imagePicker = ImagePicker();
  File? _selectedImage;
  bool _isUploading = false;

  @override
  void dispose() {
    _textController.dispose();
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
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to create post: $e'),
            backgroundColor: Colors.red,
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
      return const Scaffold(
        body: Center(child: Text('Not authenticated')),
      );
    }

    final hasContent = _textController.text.trim().isNotEmpty || _selectedImage != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Post'),
        actions: [
          if (_isUploading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            TextButton(
              onPressed: hasContent && !_isUploading ? _handlePost : null,
              child: Text(
                'Post',
                style: AppTextStyles.body(context).copyWith(
                  color: hasContent ? AppColors.accent : AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.large),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UserAvatar(
                    avatarUrl: user.avatarUrl,
                    radius: 16,
                  ),
                  const SizedBox(width: AppSpacing.medium),
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      maxLines: 7,
                      minLines: 1,
                      style: AppTextStyles.body(context),
                      decoration: InputDecoration(
                        hintText: 'What\'s on your mind?',
                        hintStyle: AppTextStyles.body(context).copyWith(
                          color: AppColors.textSecondary,
                        ),
                        border: InputBorder.none,
                        enabled: !_isUploading,
                      ),
                      onChanged: (_) {
                        setState(() {});
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              if (_selectedImage == null)
                GestureDetector(
                  onTap: _isUploading ? null : _pickImage,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.large,
                      vertical: AppSpacing.large,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.borderSubtle.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.borderSubtle,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_photo_alternate_outlined,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: AppSpacing.small),
                        Text(
                          'Add image',
                          style: AppTextStyles.body(context).copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.file(
                        _selectedImage!,
                        width: double.infinity,
                        height: 300,
                        fit: BoxFit.cover,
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
            ],
          ),
        ),
      ),
    );
  }
}

