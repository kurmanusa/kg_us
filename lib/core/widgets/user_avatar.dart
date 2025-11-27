import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_colors.dart';

class UserAvatar extends StatelessWidget {
  final String? avatarUrl;
  final double radius;
  final Color? backgroundColor;

  const UserAvatar({
    super.key,
    this.avatarUrl,
    required this.radius,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? AppColors.borderSubtle;
    
    if (avatarUrl != null && avatarUrl!.isNotEmpty) {
      // Check if it's a local file path
      if (avatarUrl!.startsWith('/') || avatarUrl!.contains('\\')) {
        try {
          final file = File(avatarUrl!);
          if (file.existsSync()) {
            return ClipOval(
              child: Image.file(
                file,
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return CircleAvatar(
                    radius: radius,
                    backgroundColor: bgColor,
                    child: Icon(
                      Icons.person,
                      size: radius,
                      color: AppColors.textSecondary,
                    ),
                  );
                },
              ),
            );
          }
        } catch (e) {
          // If file doesn't exist or error, fall through to network image
        }
      }
      
      // Try as network image with caching
      final imageSize = (radius * 2).round();
      return ClipOval(
        child: CachedNetworkImage(
          imageUrl: avatarUrl!,
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          placeholder: (context, url) => CircleAvatar(
            radius: radius,
            backgroundColor: bgColor,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
            ),
          ),
          errorWidget: (context, url, error) => CircleAvatar(
            radius: radius,
            backgroundColor: bgColor,
            child: Icon(
              Icons.person,
              size: radius,
              color: AppColors.textSecondary,
            ),
          ),
          memCacheWidth: imageSize * 2, // 2x for retina displays
          memCacheHeight: imageSize * 2,
        ),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: bgColor,
      child: Icon(
        Icons.person,
        size: radius,
        color: AppColors.textSecondary,
      ),
    );
  }
}

