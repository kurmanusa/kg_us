import 'package:flutter/material.dart';
import 'classified_model.dart';
import '../auth/auth_state.dart';
import '../chat/chat_screen.dart';
import '../chat/chat_utils.dart';
import '../profile/public_profile_screen.dart';
import '../../common/repositories/user_repository.dart';
import '../../common/repositories/bookmark_repository.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class ClassifiedDetailScreen extends StatefulWidget {
  final Classified classified;

  const ClassifiedDetailScreen({
    super.key,
    required this.classified,
  });

  @override
  State<ClassifiedDetailScreen> createState() => _ClassifiedDetailScreenState();
}

class _ClassifiedDetailScreenState extends State<ClassifiedDetailScreen> {

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else {
      return '${diff.inDays}d ago';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookmarkRepo = BookmarkRepository.instance;
    final isBookmarked = bookmarkRepo.isClassifiedBookmarked(widget.classified.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.classified.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: Icon(
              isBookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: isBookmarked ? AppColors.accent : null,
            ),
            onPressed: () {
              setState(() {
                bookmarkRepo.toggleClassifiedBookmark(widget.classified.id);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isBookmarked ? 'Removed from saved' : 'Saved',
                  ),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.medium,
                    vertical: AppSpacing.small / 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.borderSubtle,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    widget.classified.category,
                    style: AppTextStyles.caption(context).copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (widget.classified.isPromoted) ...[
                  const SizedBox(width: AppSpacing.small),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.medium,
                      vertical: AppSpacing.small / 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Promoted',
                      style: AppTextStyles.caption(context).copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.large),
            Text(
              widget.classified.title,
              style: AppTextStyles.title(context).copyWith(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.small),
            Text(
              '${widget.classified.state} · ${_formatTime(widget.classified.createdAt)}',
              style: AppTextStyles.bodyMuted(context),
            ),
            const SizedBox(height: AppSpacing.large),
            const Divider(height: AppSpacing.xxl),
            const SizedBox(height: AppSpacing.medium),
            Text(
              'Description',
              style: AppTextStyles.title(context),
            ),
            const SizedBox(height: AppSpacing.medium),
            Text(
              widget.classified.description,
              style: AppTextStyles.body(context),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const Divider(height: AppSpacing.xxl),
            const SizedBox(height: AppSpacing.medium),
            Text(
              'Location',
              style: AppTextStyles.title(context),
            ),
            const SizedBox(height: AppSpacing.medium),
            Text(
              widget.classified.state,
              style: AppTextStyles.body(context),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const Divider(height: AppSpacing.xxl),
            const SizedBox(height: AppSpacing.medium),
            Text(
              'Owner',
              style: AppTextStyles.title(context),
            ),
            const SizedBox(height: AppSpacing.medium),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PublicProfileScreen(userId: widget.classified.userId),
                  ),
                );
              },
              child: Text(
                UserRepository.instance.getById(widget.classified.userId)?.name ?? 'User',
                style: AppTextStyles.body(context).copyWith(
                  color: AppColors.accent,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const Divider(height: AppSpacing.xxl),
            const SizedBox(height: AppSpacing.medium),
            Text(
              'Contact',
              style: AppTextStyles.title(context),
            ),
            const SizedBox(height: AppSpacing.medium),
            FilledButton(
              onPressed: () {
                final currentUser = AuthState.instance.currentUser;
                if (currentUser == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please log in to send messages'),
                    ),
                  );
                  return;
                }

                final owner = UserRepository.instance.getById(widget.classified.userId);
                if (owner == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Owner profile not found'),
                    ),
                  );
                  return;
                }

                final chatId = buildChatId(currentUser.id, owner.id);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatScreen(
                      chatId: chatId,
                      otherUser: owner,
                    ),
                  ),
                );
              },
              child: const Text('Message'),
            ),
          ],
        ),
      ),
    );
  }
}

