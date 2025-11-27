import '../../domain/entities/post.dart';

class PostMapper {
  /// Map a Supabase row to Post entity
  /// Expects joined data from posts + profiles + post_likes + comments count
  static Post fromRow(
    Map<String, dynamic> row, {
    String? currentUserId,
  }) {
    final imageUrls = row['image_urls'] as List<dynamic>?;
    final imageUrlsList = imageUrls != null
        ? List<String>.from(imageUrls.map((e) => e.toString()))
        : <String>[];

    // Check if current user liked this post
    final isLiked = currentUserId != null &&
        row['is_liked'] != null &&
        (row['is_liked'] as bool? ?? false);

    return Post(
      id: row['id'] as String,
      authorId: row['author_id'] as String,
      communityId: row['community_id'] as String?,
      content: row['content'] as String?,
      imageUrls: imageUrlsList,
      locationCountry: row['location_country'] as String?,
      locationCity: row['location_city'] as String?,
      isPinned: row['is_pinned'] as bool? ?? false,
      createdAt: DateTime.parse(row['created_at'] as String),
      updatedAt: row['updated_at'] != null
          ? DateTime.parse(row['updated_at'] as String)
          : null,
      deletedAt: row['deleted_at'] != null
          ? DateTime.parse(row['deleted_at'] as String)
          : null,
      // Joined fields from profiles
      authorName: row['author_name'] as String?,
      authorAvatarUrl: row['author_avatar_url'] as String?,
      // Aggregated counts
      likeCount: (row['like_count'] as int?) ?? 0,
      commentCount: (row['comment_count'] as int?) ?? 0,
      isLiked: isLiked,
      // Repost fields
      isReposted: (row['is_reposted'] as bool?) ?? false,
      originalPostId: null, // Original post ID would be in a separate repost post record
      repostedByUserId: null, // Would be set if this is a repost
    );
  }

  /// Map Post entity to Supabase insert/update format
  static Map<String, dynamic> toRow(Post post) {
    return {
      'id': post.id,
      'author_id': post.authorId,
      'community_id': post.communityId,
      'content': post.content,
      'image_urls': post.imageUrls,
      'location_country': post.locationCountry,
      'location_city': post.locationCity,
      'is_pinned': post.isPinned,
      'created_at': post.createdAt.toIso8601String(),
      'updated_at': post.updatedAt?.toIso8601String(),
      'deleted_at': post.deletedAt?.toIso8601String(),
    };
  }
}

