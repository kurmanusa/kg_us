import '../entities/comment.dart';

abstract class CommentRepository {
  /// Get all comments for a post
  Future<List<Comment>> getComments(String postId);

  /// Get a single comment by ID
  Future<Comment?> getComment(String commentId);

  /// Add a new comment to a post
  Future<Comment> addComment({
    required String postId,
    required String content,
    String? parentId,
  });

  /// Update a comment (only by author)
  Future<Comment> updateComment({
    required String commentId,
    required String content,
  });

  /// Delete a comment (soft delete)
  Future<void> deleteComment(String commentId);
}
