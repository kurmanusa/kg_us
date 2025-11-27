import '../../domain/entities/comment.dart';

class CommentMapper {
  /// Map a Supabase row to Comment entity
  static Comment fromRow(Map<String, dynamic> row) {
    return Comment(
      id: row['id'] as String,
      postId: row['post_id'] as String,
      authorId: row['author_id'] as String,
      parentId: row['parent_id'] as String?,
      content: row['content'] as String,
      createdAt: DateTime.parse(row['created_at'] as String),
      deletedAt: row['deleted_at'] != null
          ? DateTime.parse(row['deleted_at'] as String)
          : null,
      // Joined fields from profiles
      authorName: row['author_name'] as String?,
      authorAvatarUrl: row['author_avatar_url'] as String?,
    );
  }

  /// Map Comment entity to Supabase insert/update format
  static Map<String, dynamic> toRow(Comment comment) {
    return {
      'id': comment.id,
      'post_id': comment.postId,
      'author_id': comment.authorId,
      'parent_id': comment.parentId,
      'content': comment.content,
      'created_at': comment.createdAt.toIso8601String(),
      'deleted_at': comment.deletedAt?.toIso8601String(),
    };
  }
}
