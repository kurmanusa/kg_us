import 'package:flutter/material.dart';
import '../company_model.dart';
import '../../profile/public_profile_screen.dart';
import '../../../common/repositories/user_repository.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/cached_image.dart';

class CompanyCard extends StatelessWidget {
  final Company company;
  final VoidCallback onTap;

  const CompanyCard({
    super.key,
    required this.company,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.symmetric(
          horizontal: AppSpacing.large,
          vertical: AppSpacing.small,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        elevation: 0,
        color: AppColors.appBackgroundLight,
        child: Padding(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.borderSubtle,
                borderRadius: BorderRadius.circular(8),
              ),
              child: company.logoUrl.isNotEmpty
                  ? CachedImage(
                      imageUrl: company.logoUrl,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                      borderRadius: BorderRadius.circular(8),
                      errorWidget: Icon(
                        Icons.business,
                        size: 50,
                        color: AppColors.textSecondary,
                      ),
                    )
                  : Icon(
                      Icons.business,
                      size: 50,
                      color: AppColors.textSecondary,
                    ),
            ),
            const SizedBox(width: AppSpacing.medium),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    company.name,
                    style: AppTextStyles.title(context),
                  ),
                  const SizedBox(height: AppSpacing.small / 2),
                  Text(
                    company.category,
                    style: AppTextStyles.bodyMuted(context),
                  ),
                  const SizedBox(height: AppSpacing.small / 2),
                  Text(
                    '${company.state} · ${company.city}',
                    style: AppTextStyles.bodyMuted(context),
                  ),
                  const SizedBox(height: AppSpacing.small / 2),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PublicProfileScreen(userId: company.userId),
                            ),
                          );
                        },
                        child: Text(
                          'Owner: ${UserRepository.instance.getById(company.userId)?.name ?? 'User'}',
                          style: AppTextStyles.bodyMuted(context).copyWith(
                            color: AppColors.accent,
                          ),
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
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
