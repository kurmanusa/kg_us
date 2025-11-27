import '../../features/comments/comment_model.dart' as legacy;
import '../../domain/entities/comment.dart' as domain;

/// Adapter to convert between legacy Comment model and domain Comment entity
class CommentLegacyAdapter {
  /// Convert domain Comment to legacy Comment
  static legacy.Comment toLegacy(domain.Comment domainComment) {
    return legacy.Comment(
      id: domainComment.id,
      postId: domainComment.postId,
      userId: domainComment.authorId,
      authorName: domainComment.authorName ?? 'Unknown',
      authorAvatarUrl: domainComment.authorAvatarUrl ?? '',
      text: domainComment.content,
      createdAt: domainComment.createdAt,
    );
  }

  /// Convert legacy Comment to domain Comment
  static domain.Comment toDomain(legacy.Comment legacyComment) {
    return domain.Comment(
      id: legacyComment.id,
      postId: legacyComment.postId,
      authorId: legacyComment.userId,
      content: legacyComment.text,
      createdAt: legacyComment.createdAt,
      authorName: legacyComment.authorName,
      authorAvatarUrl: legacyComment.authorAvatarUrl,
    );
  }

  /// Convert list of domain Comments to legacy Comments
  static List<legacy.Comment> toLegacyList(List<domain.Comment> domainComments) {
    return domainComments.map(toLegacy).toList();
  }

  /// Convert list of legacy Comments to domain Comments
  static List<domain.Comment> toDomainList(List<legacy.Comment> legacyComments) {
    return legacyComments.map(toDomain).toList();
  }
}

