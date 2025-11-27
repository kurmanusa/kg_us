import '../../features/feed/post_model.dart' as legacy;
import '../../domain/entities/post.dart' as domain;

/// Adapter to convert between legacy Post model and domain Post entity
class PostLegacyAdapter {
  /// Convert domain Post to legacy Post
  static legacy.Post toLegacy(domain.Post domainPost) {
    return legacy.Post(
      id: domainPost.id,
      userId: domainPost.authorId,
      authorName: domainPost.authorName ?? 'Unknown',
      authorAvatarUrl: domainPost.authorAvatarUrl ?? '',
      content: domainPost.content ?? '',
      createdAt: domainPost.createdAt,
      imageUrls: domainPost.imageUrls,
      likeCount: domainPost.likeCount,
      commentCount: domainPost.commentCount,
      repostCount: 0, // Not in schema yet
      isLiked: domainPost.isLiked,
      isReposted: domainPost.isReposted,
      originalPostId: domainPost.originalPostId,
      repostedByUserId: domainPost.repostedByUserId,
    );
  }

  /// Convert legacy Post to domain Post
  static domain.Post toDomain(legacy.Post legacyPost) {
    return domain.Post(
      id: legacyPost.id,
      authorId: legacyPost.userId,
      content: legacyPost.content,
      imageUrls: legacyPost.imageUrls,
      createdAt: legacyPost.createdAt,
      authorName: legacyPost.authorName,
      authorAvatarUrl: legacyPost.authorAvatarUrl,
      likeCount: legacyPost.likeCount,
      commentCount: legacyPost.commentCount,
      isLiked: legacyPost.isLiked,
      isReposted: legacyPost.isReposted,
      originalPostId: legacyPost.originalPostId,
      repostedByUserId: legacyPost.repostedByUserId,
    );
  }

  /// Convert list of domain Posts to legacy Posts
  static List<legacy.Post> toLegacyList(List<domain.Post> domainPosts) {
    return domainPosts.map(toLegacy).toList();
  }

  /// Convert list of legacy Posts to domain Posts
  static List<domain.Post> toDomainList(List<legacy.Post> legacyPosts) {
    return legacyPosts.map(toDomain).toList();
  }
}

