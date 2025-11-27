import 'package:flutter/material.dart';
import 'company_model.dart';
import '../auth/auth_state.dart';
import '../chat/chat_screen.dart';
import '../chat/chat_utils.dart';
import '../profile/public_profile_screen.dart';
import '../../common/repositories/user_repository.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/cached_image.dart';

class CompanyDetailScreen extends StatelessWidget {
  final Company company;

  const CompanyDetailScreen({
    super.key,
    required this.company,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initials = company.name.isNotEmpty
        ? company.name.split(' ').map((n) => n[0]).take(2).join().toUpperCase()
        : '?';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          company.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: company.logoUrl.isNotEmpty
                  ? ClipOval(
                      child: CachedImage(
                        imageUrl: company.logoUrl,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorWidget: Text(
                          initials,
                          style: TextStyle(
                            fontSize: 32,
                            color: theme.colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    )
                  : Text(
                      initials,
                      style: TextStyle(
                        fontSize: 32,
                        color: theme.colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
            const SizedBox(height: AppSpacing.large),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  company.name,
                  style: AppTextStyles.title(context).copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (company.isPremium) ...[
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
                      'Premium',
                      style: AppTextStyles.caption(context).copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.small),
            Text(
              company.category,
              style: AppTextStyles.bodyMuted(context),
            ),
            const SizedBox(height: AppSpacing.small),
            Text(
              '${company.state} · ${company.city}',
              style: AppTextStyles.bodyMuted(context),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const Divider(height: AppSpacing.xxl),
            const SizedBox(height: AppSpacing.medium),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Description',
                style: AppTextStyles.title(context),
              ),
            ),
            const SizedBox(height: AppSpacing.medium),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                company.description,
                style: AppTextStyles.body(context),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const Divider(height: AppSpacing.xxl),
            const SizedBox(height: AppSpacing.medium),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Owner',
                style: AppTextStyles.title(context),
              ),
            ),
            const SizedBox(height: AppSpacing.medium),
            Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PublicProfileScreen(userId: company.userId),
                    ),
                  );
                },
                child: Text(
                  UserRepository.instance.getById(company.userId)?.name ?? 'User',
                  style: AppTextStyles.body(context).copyWith(
                    color: AppColors.accent,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const Divider(height: AppSpacing.xxl),
            const SizedBox(height: AppSpacing.medium),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Contact',
                style: AppTextStyles.title(context),
              ),
            ),
            const SizedBox(height: AppSpacing.medium),
            if (company.phone.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.phone),
                title: Text(
                  company.phone,
                  style: AppTextStyles.body(context),
                ),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Open phone – coming soon'),
                    ),
                  );
                },
              ),
            if (company.whatsapp.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.chat),
                title: Text(
                  company.whatsapp,
                  style: AppTextStyles.body(context),
                ),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Open WhatsApp – coming soon'),
                    ),
                  );
                },
              ),
            if (company.telegram.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.send),
                title: Text(
                  company.telegram,
                  style: AppTextStyles.body(context),
                ),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Open Telegram – coming soon'),
                    ),
                  );
                },
              ),
            if (company.phone.isEmpty &&
                company.whatsapp.isEmpty &&
                company.telegram.isEmpty)
              Text(
                'No contact information available',
                style: AppTextStyles.bodyMuted(context),
              ),
            const SizedBox(height: AppSpacing.large),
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

                final owner = UserRepository.instance.getById(company.userId);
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

